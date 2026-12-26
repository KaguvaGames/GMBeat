#include "bt_analysis.h"
#include "bt_fft.h"
#include "bt_fpenv.h"
#include "bt_math.h"
#include "bt_pitch.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#ifdef GMBEAT_DEBUG
#include <cstdio>
#endif

namespace beat
{

namespace
{

constexpr double kFps = static_cast<double>(kRate) / kHop; // 86.13 frames a second
constexpr int kBlock = 64;                                 // energy blocks for placing onsets (2.9 ms)

double clamp01(double v) { return v < 0 ? 0 : v > 1 ? 1 : v; }

// RBJ biquad, direct form I in double
struct Biquad
{
    double b0 = 1, b1 = 0, b2 = 0, a1 = 0, a2 = 0, x1 = 0, x2 = 0, y1 = 0, y2 = 0;
    static Biquad make(bool high, double hz, double q)
    {
        double s, c;
        dm::sincos(2 * dm::kPi * hz / kRate, s, c);
        const double alpha = s / (2 * q), a0 = 1 + alpha;
        Biquad f;
        if (high)
        {
            f.b0 = (1 + c) / 2 / a0;
            f.b1 = -(1 + c) / a0;
        }
        else
        {
            f.b0 = (1 - c) / 2 / a0;
            f.b1 = (1 - c) / a0;
        }
        f.b2 = f.b0;
        f.a1 = -2 * c / a0;
        f.a2 = (1 - alpha) / a0;
        return f;
    }
    double run(double x)
    {
        const double y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
        x2 = x1;
        x1 = x;
        y2 = y1;
        y1 = y;
        return y;
    }
};

double percentile(const std::vector<float>& v, double q)
{
    if (v.empty())
        return 0;
    std::vector<float> c(v);
    const std::size_t k = static_cast<std::size_t>(q * static_cast<double>(c.size() - 1));
    std::nth_element(c.begin(), c.begin() + static_cast<std::ptrdiff_t>(k), c.end());
    return c[k];
}

} // namespace

void Lanes::bins(int lane, int& k0, int& k1)
{
    // bins of 21.5 Hz (1024 points at 22050 Hz)
    switch (lane)
    {
    case kLow: k0 = 2; k1 = 6; break;      // 43 - 130 Hz: kick drums, bass
    case kMid: k0 = 8; k1 = 120; break;    // 170 Hz - 2.6 kHz: snares, voices, chords
    case kHigh: k0 = 186; k1 = 511; break; // 4 - 11 kHz: hi-hats, cymbals
    default: k0 = 1; k1 = 511; break;
    }
}

struct Analyzer::Work
{
    RealFft fft{kFrame};
    std::vector<float> win = hann(kFrame), buf = std::vector<float>(kFrame), mag = std::vector<float>(kFrame / 2 + 1);
    std::vector<float> logPrev = std::vector<float>(kFrame / 2 + 1, 0.0f), logNow = std::vector<float>(kFrame / 2 + 1, 0.0f);
    std::vector<float> softPrev = std::vector<float>(kFrame / 2 + 1, 0.0f), softNow = std::vector<float>(kFrame / 2 + 1, 0.0f);
    std::vector<int> bandLo, bandHi;
    std::vector<float> bandDb, loudDb;
    std::vector<double> env[3]; // above 1 kHz (attacks of most sounds), below 150 Hz, above 4 kHz: energy per block
    std::vector<double> onsetSec[kLanes];
    std::size_t pitchFrame = 0;
};

Analyzer::Analyzer(std::unique_ptr<Decoder> decoder, const Options& o) : dec_(std::move(decoder)), opt_(o), w_(std::make_unique<Work>())
{
    map_ = std::make_unique<Map>();
    opt_.bands = std::max(1, std::min(64, opt_.bands));
    opt_.sensitivity = std::max(0.1, std::min(10.0, opt_.sensitivity));
    // visualiser bands: equal steps of pitch from 40 Hz to 11 kHz
    const double lo = 40, hi = 11000, binHz = static_cast<double>(kRate) / kFrame;
    for (int b = 0; b < opt_.bands; ++b)
    {
        const double e0 = lo * dm::exp(dm::log(hi / lo) * b / opt_.bands), e1 = lo * dm::exp(dm::log(hi / lo) * (b + 1) / opt_.bands);
        int k0 = static_cast<int>(std::ceil(e0 / binHz)), k1 = static_cast<int>(std::ceil(e1 / binHz)) - 1;
        if (k1 < k0)
            k0 = k1 = static_cast<int>(dm::round(std::sqrt(e0 * e1) / binHz));
        w_->bandLo.push_back(std::max(1, k0));
        w_->bandHi.push_back(std::min(kFrame / 2, std::max(1, k1)));
    }
}

Analyzer::~Analyzer() = default;

bool Analyzer::step(double ms)
{
    const FpDefault fp;
    const auto t0 = std::chrono::steady_clock::now();
    auto elapsed = [&] { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count(); };
    do
    {
        switch (stage_)
        {
        case 0: // decode
            if (!dec_->step(16384, pcm_))
            {
                if (!dec_->error().empty())
                {
                    error_ = dec_->error();
                    return false;
                }
                stage_ = 1;
                framesTotal_ = pcm_.size() / kHop + 1;
                for (int l = 0; l < kLanes; ++l)
                    flux_[l].assign(framesTotal_, 0.0f);
                w_->bandDb.assign(framesTotal_ * static_cast<std::size_t>(opt_.bands), -200.0f);
                w_->loudDb.assign(framesTotal_, -200.0f);
            }
            progress_ = dec_->progress() * 0.6;
            break;
        case 1: // spectra
            frames(256);
            progress_ = 0.6 + 0.3 * static_cast<double>(frame_) / static_cast<double>(framesTotal_);
            if (frame_ >= framesTotal_)
                stage_ = 2;
            break;
        case 2:
            finish();
            progress_ = 0.95;
            stage_ = opt_.pitch ? 3 : 4;
            break;
        case 3:
            pitchTrack();
            if (w_->pitchFrame * 1024 >= pcm_.size())
                stage_ = 4;
            break;
        default:
            map_->pcmHash = fnv32(pcm_.data(), pcm_.size());
            if (opt_.keepAudio)
                map_->pcm = std::move(pcm_);
            progress_ = 1;
            return false;
        }
    } while (ms > 0 && elapsed() < ms);
    return true;
}

void Analyzer::frames(int count)
{
    Work& w = *w_;
    const std::size_t n = pcm_.size();
    for (int c = 0; c < count && frame_ < framesTotal_; ++c, ++frame_)
    {
        const std::int64_t s0 = static_cast<std::int64_t>(frame_) * kHop - kFrame / 2;
        double e = 0, ew = 0;
        for (int i = 0; i < kFrame; ++i)
        {
            const std::int64_t j = s0 + i;
            const float v = j >= 0 && j < static_cast<std::int64_t>(n) ? pcm_[static_cast<std::size_t>(j)] * (1.0f / 32768.0f) : 0.0f;
            const float x = v * w.win[static_cast<std::size_t>(i)];
            w.buf[static_cast<std::size_t>(i)] = x;
            e += static_cast<double>(x) * x;
            ew += static_cast<double>(w.win[static_cast<std::size_t>(i)]) * w.win[static_cast<std::size_t>(i)];
        }
        w.fft.magnitudes(w.buf.data(), w.mag.data());
        // "all" hears every attack (strong compression); the three lanes weigh by loudness, so a hi-hat's bit of bass is no kick
        for (int k = 0; k <= kFrame / 2; ++k)
        {
            w.logNow[static_cast<std::size_t>(k)] = dm::logf(1.0f + 10.0f * w.mag[static_cast<std::size_t>(k)]);
            w.softNow[static_cast<std::size_t>(k)] = dm::logf(1.0f + 0.1f * w.mag[static_cast<std::size_t>(k)]);
        }
        for (int l = 0; l < kLanes; ++l)
        {
            int k0, k1;
            Lanes::bins(l, k0, k1);
            float s = 0;
            if (frame_ > 0)
                for (int k = k0; k <= k1; ++k)
                {
                    const float d = l == kAll ? w.logNow[static_cast<std::size_t>(k)] - w.logPrev[static_cast<std::size_t>(k)]
                                              : w.softNow[static_cast<std::size_t>(k)] - w.softPrev[static_cast<std::size_t>(k)];
                    if (d > 0)
                        s += d;
                }
            flux_[l][frame_] = s;
        }
        std::swap(w.logNow, w.logPrev);
        std::swap(w.softNow, w.softPrev);
        // visualiser bands: mean power of their bins, dB
        for (int b = 0; b < opt_.bands; ++b)
        {
            double p = 0;
            const int k0 = w.bandLo[static_cast<std::size_t>(b)], k1 = w.bandHi[static_cast<std::size_t>(b)];
            for (int k = k0; k <= k1; ++k)
                p += static_cast<double>(w.mag[static_cast<std::size_t>(k)]) * w.mag[static_cast<std::size_t>(k)];
            p /= (k1 - k0 + 1);
            w.bandDb[frame_ * static_cast<std::size_t>(opt_.bands) + static_cast<std::size_t>(b)] = static_cast<float>(10 * dm::log10(p + 1e-12));
        }
        w.loudDb[frame_] = static_cast<float>(10 * dm::log10(e / ew + 1e-12));
    }
}

void Analyzer::finish()
{
    Work& w = *w_;
    const std::size_t n = pcm_.size();
    map_->durationMs = static_cast<std::int32_t>(dm::round(static_cast<double>(n) * 1000 / kRate));
    map_->kind = dec_->kind();
    map_->sourceRate = dec_->sourceRate();
    map_->sourceChannels = dec_->sourceChannels();
    // energy blocks for placing onsets: above 1 kHz (where attacks are sharp, not swamped by bass), below 150 Hz, above 4 kHz
    Biquad lo1 = Biquad::make(false, 150, 0.7071), lo2 = lo1, hi1 = Biquad::make(true, 4000, 0.7071), hi2 = hi1, mid1 = Biquad::make(true, 1000, 0.7071);
    const std::size_t blocks = n / kBlock + 1;
    for (auto& e : w.env)
        e.assign(blocks, 0.0);
    for (std::size_t i = 0; i < n; ++i)
    {
        const double x = pcm_[i] * (1.0 / 32768.0);
        const double l = lo2.run(lo1.run(x)), h = hi2.run(hi1.run(x)), a = mid1.run(x);
        const std::size_t b = i / kBlock;
        w.env[0][b] += a * a;
        w.env[1][b] += l * l;
        w.env[2][b] += h * h;
    }
    for (int l = 0; l < kLanes; ++l)
        pickOnsets(l);
    tempoAndBeats();
    levelsDone();
}

void Analyzer::pickOnsets(int lane)
{
    Work& w = *w_;
    const std::vector<float>& f = flux_[lane];
    const int F = static_cast<int>(f.size());
    const double p = percentile(f, 0.99);
    if (!(p > 1e-6) || F < 8)
        return;
    const double maxLoud = *std::max_element(w.loudDb.begin(), w.loudDb.end());
    const double delta = 0.10 / opt_.sensitivity;
    // a lane keeps the hits that are loud in it (a snare's bit of bass is no kick); "all" keeps every attack
    const double floor = (lane == kLow ? 0.35 : lane == kMid ? 0.15 : 0.08) / opt_.sensitivity;
    std::vector<double> x(static_cast<std::size_t>(F));
    for (int i = 0; i < F; ++i)
        x[static_cast<std::size_t>(i)] = f[static_cast<std::size_t>(i)] / p;
    std::vector<std::pair<int, double>> picks; // frame, strength
    for (int i = 1; i < F - 1; ++i)
    {
        const double v = x[static_cast<std::size_t>(i)];
        if (v < floor || !(v > x[static_cast<std::size_t>(i - 1)]) || v < x[static_cast<std::size_t>(i + 1)])
            continue;
        bool top = true;
        for (int j = std::max(0, i - 3); j <= std::min(F - 1, i + 3) && top; ++j)
            if (x[static_cast<std::size_t>(j)] > v)
                top = false;
        if (!top)
            continue;
        double mean = 0;
        int cnt = 0;
        for (int j = std::max(0, i - 10); j <= std::min(F - 1, i + 7); ++j, ++cnt)
            mean += x[static_cast<std::size_t>(j)];
        mean /= cnt;
        if (v < mean + delta)
            continue;
        const double loud = std::max(w.loudDb[static_cast<std::size_t>(i)], w.loudDb[static_cast<std::size_t>(std::min(F - 1, i + 1))]);
        if (loud < maxLoud - 50 || loud < -75)
            continue;
        if (!picks.empty() && i - picks.back().first < 4)
        {
            if (v > picks.back().second)
                picks.back() = {i, v};
            continue;
        }
        picks.emplace_back(i, v);
    }
    // place each one on the energy of its band: in the frames that saw it come, the first 3 ms block that rises by at least
    // half as much as the biggest rise there (the attack, not a later swell)
    const std::vector<double>& env = lane == kLow ? w.env[1] : lane == kHigh ? w.env[2] : w.env[0];
    const std::int64_t blocks = static_cast<std::int64_t>(env.size());
    std::vector<Onset>& out = map_->onsets[lane];
    std::vector<double>& secs = w.onsetSec[lane];
    for (const auto& pk : picks)
    {
        const std::int64_t c = static_cast<std::int64_t>(pk.first) * kHop;
        // a step detector: energy of the next 3 blocks against the 4 before (a steady tone's wobble averages out)
        std::int64_t b0 = std::max<std::int64_t>(4, (c - 640) / kBlock), b1 = std::min<std::int64_t>(blocks - 3, (c + 128) / kBlock);
        std::int64_t best = -1, top = -1;
        double rise = 0;
        for (std::int64_t b = b0; b <= b1; ++b)
        {
            const std::size_t u = static_cast<std::size_t>(b);
            const double after = (env[u] + env[u + 1] + env[u + 2]) / 3, before = (env[u - 1] + env[u - 2] + env[u - 3] + env[u - 4]) / 4;
            const double r = after - before;
            if (r > rise)
            {
                rise = r;
                top = b;
            }
        }
        best = top;
#ifdef GMBEAT_DEBUG
        if (lane == kAll && out.size() < 6 && pk.second > 0.4)
        {
            std::fprintf(stderr, "debug: all onset frame %d c=%.4f s top=%.4f best=%.4f rise=%.3g |", pk.first, c / 22050.0, top * 64 / 22050.0, best * 64 / 22050.0, rise);
            for (std::int64_t b = b0; b <= b1; ++b)
                std::fprintf(stderr, " %.2g", env[static_cast<std::size_t>(b)]);
            std::fprintf(stderr, "\n");
        }
#endif
        const double sample = best >= 0 ? static_cast<double>(best * kBlock) + kBlock / 2.0 : static_cast<double>(c);
        const double sec = sample / kRate;
        Onset o;
        o.ms = static_cast<std::int32_t>(dm::round(sec * 1000));
        o.strength = static_cast<std::int32_t>(dm::round(std::min(1.0, pk.second) * 1000));
        if (!out.empty() && o.ms - out.back().ms < 25)
        {
            if (o.strength > out.back().strength)
            {
                out.back() = o;
                secs.back() = sec;
            }
            continue;
        }
        out.push_back(o);
        secs.push_back(sec);
    }
}

void Analyzer::tempoAndBeats()
{
    Map& m = *map_;
    Work& w = *w_;
    const int F = static_cast<int>(flux_[kAll].size());
    const double pa = percentile(flux_[kAll], 0.99), pl = percentile(flux_[kLow], 0.99);
    if (!(pa > 1e-6) || F < static_cast<int>(kFps * 2))
        return;
    std::vector<double> o0(static_cast<std::size_t>(F)), o(static_cast<std::size_t>(F));
    for (int i = 0; i < F; ++i)
        o0[static_cast<std::size_t>(i)] = flux_[kAll][static_cast<std::size_t>(i)] / pa;
    // minus the local mean (0.37 s each side), only what sticks out
    std::vector<double> pre(static_cast<std::size_t>(F) + 1, 0.0);
    for (int i = 0; i < F; ++i)
        pre[static_cast<std::size_t>(i) + 1] = pre[static_cast<std::size_t>(i)] + o0[static_cast<std::size_t>(i)];
    for (int i = 0; i < F; ++i)
    {
        const int a = std::max(0, i - 32), b = std::min(F, i + 33);
        const double mean = (pre[static_cast<std::size_t>(b)] - pre[static_cast<std::size_t>(a)]) / (b - a);
        o[static_cast<std::size_t>(i)] = std::max(0.0, o0[static_cast<std::size_t>(i)] - mean);
    }
    // ---- tempo
    const int lmin = std::max(2, static_cast<int>(std::floor(kFps * 60 / opt_.maxBpm)));
    const int lmax = std::max(lmin + 1, static_cast<int>(std::ceil(kFps * 60 / opt_.minBpm)));
    const int lagTop = std::min(F - 1, 2 * lmax + 2);
    std::vector<double> ac(static_cast<std::size_t>(lagTop) + 1, 0.0);
    for (int L = 0; L <= lagTop; ++L)
    {
        double s = 0;
        for (int i = 0; i + L < F; ++i)
            s += o[static_cast<std::size_t>(i)] * o[static_cast<std::size_t>(i + L)];
        ac[static_cast<std::size_t>(L)] = s / (F - L);
    }
    if (!(ac[0] > 0))
        return;
    auto acAt = [&](int L) { return L <= lagTop ? ac[static_cast<std::size_t>(L)] : 0.0; };
    auto score = [&](int L) { return acAt(L) + 0.5 * acAt(2 * L); };
    int best = -1;
    double bestScore = -1;
    for (int L = lmin; L <= std::min(lmax, lagTop); ++L)
    {
        const double bpm = kFps * 60 / L;
        if (bpm < opt_.minBpm * 0.98 || bpm > opt_.maxBpm * 1.02)
            continue;
        const double z = dm::log2(bpm / 120);
        const double s = score(L) * dm::exp(-0.5 * z * z);
        if (s > bestScore)
        {
            bestScore = s;
            best = L;
        }
    }
    if (best < 0)
        return;
    // Twice as fast? A slow pulse with a strong hit halfway between its beats (a backbeat) is half the real tempo. Judged on the
    // low and mid lanes, which weigh by loudness: quiet hi-hats between the beats are subdivisions, not beats
    const double pm = percentile(flux_[kMid], 0.99);
    std::vector<double> body(static_cast<std::size_t>(F), 0.0);
    for (int i = 0; i < F; ++i)
        body[static_cast<std::size_t>(i)] = (pl > 1e-6 ? flux_[kLow][static_cast<std::size_t>(i)] / pl : 0.0) + (pm > 1e-6 ? flux_[kMid][static_cast<std::size_t>(i)] / pm : 0.0);
    auto folded = [&](int L, double& peak, double& mid) {
        int bestPhase = 0;
        std::vector<double> e(static_cast<std::size_t>(L), 0.0);
        for (int ph = 0; ph < L; ++ph)
        {
            double s = 0;
            int cnt = 0;
            for (int i = ph; i < F; i += L, ++cnt)
                s += body[static_cast<std::size_t>(i)];
            e[static_cast<std::size_t>(ph)] = cnt ? s / cnt : 0;
            if (e[static_cast<std::size_t>(ph)] > e[static_cast<std::size_t>(bestPhase)])
                bestPhase = ph;
        }
        auto around = [&](int ph) {
            double v = 0;
            for (int d = -1; d <= 1; ++d)
                v = std::max(v, e[static_cast<std::size_t>(((ph + d) % L + L) % L)]);
            return v;
        };
        peak = around(bestPhase);
        mid = around(bestPhase + L / 2);
    };
    if (best % 2 == 0 || best >= 2 * lmin)
    {
        const int half = static_cast<int>(dm::round(best / 2.0));
        const double fast = kFps * 60 / half;
        if (half >= lmin && fast <= opt_.maxBpm * 1.02)
        {
            double peak, mid;
            folded(best, peak, mid);
            if (peak > 0 && mid / peak > 0.5)
                best = half;
        }
    }
    double period = best;
    {
        const double a = score(best - 1), b = score(best), c = score(best + 1), den = a - 2 * b + c;
        if (den < 0)
            period += std::max(-0.5, std::min(0.5, 0.5 * (a - c) / den));
    }
    const double cAc = ac[static_cast<std::size_t>(best)] / ac[0];
    // ---- beats: dynamic programming
    double mean = 0, var = 0;
    for (double v : o)
        mean += v;
    mean /= F;
    for (double v : o)
        var += (v - mean) * (v - mean);
    const double sd = std::sqrt(var / F);
    if (!(sd > 0))
        return;
    const int dmin = std::max(1, static_cast<int>(dm::round(period / 2))), dmax = static_cast<int>(dm::round(period * 2));
    std::vector<double> tx(static_cast<std::size_t>(dmax) + 1, 0.0);
    for (int d = dmin; d <= dmax; ++d)
    {
        const double lg = dm::log(d / period);
        tx[static_cast<std::size_t>(d)] = -100 * lg * lg;
    }
    std::vector<double> C(static_cast<std::size_t>(F));
    std::vector<int> P(static_cast<std::size_t>(F), -1);
    for (int i = 0; i < F; ++i)
    {
        double bestV = -1e300;
        int arg = -1;
        for (int d = dmin; d <= dmax && i - d >= 0; ++d)
        {
            const double v = C[static_cast<std::size_t>(i - d)] + tx[static_cast<std::size_t>(d)];
            if (v > bestV)
            {
                bestV = v;
                arg = i - d;
            }
        }
        C[static_cast<std::size_t>(i)] = o[static_cast<std::size_t>(i)] / sd + (arg >= 0 ? bestV : 0.0);
        P[static_cast<std::size_t>(i)] = arg;
    }
    int last = F - 1;
    for (int i = std::max(0, F - static_cast<int>(dm::round(period))); i < F; ++i)
        if (C[static_cast<std::size_t>(i)] > C[static_cast<std::size_t>(last)])
            last = i;
    std::vector<int> frames;
    for (int i = last; i >= 0; i = P[static_cast<std::size_t>(i)])
        frames.push_back(i);
    std::reverse(frames.begin(), frames.end());
    // leave out beats at the start and end where nothing plays
    {
        const int half = std::max(1, static_cast<int>(period / 2));
        std::vector<double> sm(static_cast<std::size_t>(F));
        for (int i = 0; i < F; ++i)
        {
            const int a = std::max(0, i - half), b = std::min(F, i + half + 1);
            double s = 0;
            for (int j = a; j < b; ++j)
                s += o[static_cast<std::size_t>(j)];
            sm[static_cast<std::size_t>(i)] = s / (b - a);
        }
        double rms = 0;
        for (double v : sm)
            rms += v * v;
        const double thr = 0.5 * std::sqrt(rms / F);
        std::size_t a = 0, b = frames.size();
        while (a < b && sm[static_cast<std::size_t>(frames[a])] < thr)
            ++a;
        while (b > a && sm[static_cast<std::size_t>(frames[b - 1])] < thr)
            --b;
        frames = std::vector<int>(frames.begin() + static_cast<std::ptrdiff_t>(a), frames.begin() + static_cast<std::ptrdiff_t>(b));
    }
    if (frames.size() < 2)
        return;
    std::vector<double> t(frames.size());
    for (std::size_t k = 0; k < frames.size(); ++k)
    {
        const int i = frames[k];
        double fr = 0;
        if (i > 0 && i < F - 1)
        {
            const double a = o0[static_cast<std::size_t>(i - 1)], b = o0[static_cast<std::size_t>(i)], c = o0[static_cast<std::size_t>(i + 1)];
            const double den = a - 2 * b + c;
            if (b >= a && b >= c && den < 0)
                fr = std::max(-0.5, std::min(0.5, 0.5 * (a - c) / den));
        }
        t[k] = (i + fr) * kHop / static_cast<double>(kRate);
    }
    // the onset curve peaks a little before or after the sound: move the beats onto the placed onsets (their median distance)
    const std::vector<double>& ons = w.onsetSec[kAll];
    std::vector<double> strong; // the clear ones: weak onsets in a busy mix are often not where a hit starts
    for (std::size_t i = 0; i < ons.size(); ++i)
        if (m.onsets[kAll][i].strength >= 400)
            strong.push_back(ons[i]);
    auto nearestIn = [](const std::vector<double>& list, double x, double& d) {
        auto it = std::lower_bound(list.begin(), list.end(), x);
        d = 1e9;
        if (it != list.end())
            d = *it - x;
        if (it != list.begin() && std::fabs(*(it - 1) - x) < std::fabs(d))
            d = *(it - 1) - x;
        return std::fabs(d);
    };
    auto nearest = [&](double x, double& d) {
        auto it = std::lower_bound(ons.begin(), ons.end(), x);
        d = 1e9;
        if (it != ons.end())
            d = *it - x;
        if (it != ons.begin() && std::fabs(*(it - 1) - x) < std::fabs(d))
            d = *(it - 1) - x;
        return std::fabs(d);
    };
    {
        std::vector<double> diffs;
        for (double x : t)
        {
            double d;
            if (nearestIn(strong, x, d) < 0.05)
                diffs.push_back(d);
        }
        if (diffs.size() >= 8)
        {
            std::nth_element(diffs.begin(), diffs.begin() + static_cast<std::ptrdiff_t>(diffs.size() / 2), diffs.end());
            const double shift = diffs[diffs.size() / 2];
#ifdef GMBEAT_DEBUG
            std::fprintf(stderr, "debug: beat shift %.1f ms from %zu, first beat %.3f period %.2f frames\n", shift * 1000, diffs.size(), t[0], period);
#endif
            for (double& x : t)
                x += shift;
        }
    }
    int supported = 0;
    for (double x : t)
    {
        double d;
        if (nearest(x, d) < 0.05)
            ++supported;
    }
    const double support = static_cast<double>(supported) / static_cast<double>(t.size());
    // what support random onsets would give: the chance of one within 50 ms
    const double duration = static_cast<double>(F) * kHop / kRate;
    const double chance = 1 - dm::exp(-static_cast<double>(ons.size()) / std::max(1.0, duration) * 0.1);
    const double supportGain = chance < 1 ? clamp01((support - chance) / (1 - chance)) : 0;
    // how much the onset curve stands out on the beats
    double onBeats = 0;
    for (int i : frames)
    {
        double v = 0;
        for (int j = std::max(0, i - 1); j <= std::min(F - 1, i + 1); ++j)
            v = std::max(v, o0[static_cast<std::size_t>(j)]);
        onBeats += v;
    }
    double all = 0;
    for (double v : o0)
        all += v;
    const double contrast = all > 0 ? (onBeats / static_cast<double>(frames.size())) / (all / F) : 0;
    // ---- grid: least squares, then a fine search against the onsets
    // each beat's grid number from its time (a beat the tracker dropped in a break must not shift the rest)
    double a = t[0], b = period * kHop / kRate;
    {
        // start from the median distance between beats: closer than the tempo estimate, and blind to a few odd ones
        std::vector<double> gaps;
        for (std::size_t k = 1; k < t.size(); ++k)
            gaps.push_back(t[k] - t[k - 1]);
        std::nth_element(gaps.begin(), gaps.begin() + static_cast<std::ptrdiff_t>(gaps.size() / 2), gaps.end());
        if (std::fabs(gaps[gaps.size() / 2] / b - 1) < 0.1)
            b = gaps[gaps.size() / 2];
    }
    {
        // the phase most beats agree on (a tracker can follow the off-beat for a while in syncopated music)
        int hist[24] = {0};
        for (double x : t)
        {
            const double q = (x - t[0]) / b;
            hist[static_cast<int>((q - std::floor(q)) * 24) % 24]++;
        }
        int bestBin = 0, bestCount = -1;
        for (int i = 0; i < 24; ++i)
        {
            const int c = hist[(i + 23) % 24] + hist[i] + hist[(i + 1) % 24];
            if (c > bestCount)
            {
                bestCount = c;
                bestBin = i;
            }
        }
        double s = 0;
        int cnt = 0;
        for (double x : t)
        {
            const double q = (x - t[0]) / b, ph = q - std::floor(q);
            double d = ph - (bestBin + 0.5) / 24;
            d -= std::floor(d + 0.5);
            if (std::fabs(d) < 1.5 / 24)
            {
                s += d;
                ++cnt;
            }
        }
        a = t[0] + ((bestBin + 0.5) / 24 + (cnt ? s / cnt : 0)) * b;
    }
    std::vector<char> use(t.size(), 1);
    for (std::size_t k = 0; k < t.size(); ++k)
    {
        const double q = (t[k] - a) / b;
        use[k] = std::fabs((q - std::floor(q + 0.5)) * b) < 0.15 * b;
    }
    std::vector<double> idx(t.size());
    for (int it = 0; it < 4; ++it)
    {
        for (std::size_t k = 0; k < t.size(); ++k)
            idx[k] = std::floor((t[k] - a) / b + 0.5);
        double sk = 0, st = 0, skk = 0, skt = 0, cnt = 0;
        for (std::size_t k = 0; k < t.size(); ++k)
            if (use[k])
            {
                const double kk = idx[k];
                sk += kk;
                st += t[k];
                skk += kk * kk;
                skt += kk * t[k];
                cnt += 1;
            }
        const double den = cnt * skk - sk * sk;
        if (cnt < 2 || !(den > 0))
            break;
        b = (cnt * skt - sk * st) / den;
        a = (st - b * sk) / cnt;
        for (std::size_t k = 0; k < t.size(); ++k)
            use[k] = std::fabs(t[k] - (a + b * idx[k])) < 0.15 * b;
    }
    if (!(b > 0))
        return;
    {
        const double first = t.front() - b / 2, lastT = t.back() + b / 2;
        std::vector<std::size_t> near;
        for (std::size_t i = 0; i < ons.size(); ++i)
            if (ons[i] >= first && ons[i] <= lastT)
                near.push_back(i);
        const std::vector<Onset>& onAll = m.onsets[kAll];
        double bestS = -1, bestA = a, bestB = b;
        for (int pj = -15; pj <= 15; ++pj)
        {
            const double bb = b * (1 + pj * 0.0002);
            for (int oi = -15; oi <= 15; ++oi)
            {
                const double aa = a + oi * 0.001;
                double s = 0;
                for (std::size_t i : near)
                {
                    const double q = (ons[i] - aa) / bb;
                    const double d = (q - std::floor(q + 0.5)) * bb;
                    const double r = d / 0.025;
                    if (r > -1 && r < 1)
                        s += onAll[i].strength * (1 - r * r);
                }
                if (s > bestS)
                {
                    bestS = s;
                    bestA = aa;
                    bestB = bb;
                }
            }
        }
        a = bestA;
        b = bestB;
    }
    int onGrid = 0;
    for (std::size_t k = 0; k < t.size(); ++k)
    {
        const double q = (t[k] - a) / b;
        if (std::fabs((q - std::floor(q + 0.5)) * b) < 0.03)
            ++onGrid;
    }
    const double gridFit = static_cast<double>(onGrid) / static_cast<double>(t.size());
    // ---- bars (4/4): the phase whose beats have the strongest low notes
    double phase[4] = {0, 0, 0, 0};
    for (std::size_t k = 0; k < frames.size(); ++k)
    {
        const std::size_t i = static_cast<std::size_t>(frames[k]);
        phase[k % 4] += (pl > 1e-6 ? flux_[kLow][i] / pl : 0.0) + 0.5 * flux_[kAll][i] / pa;
    }
    int down = 0;
    for (int k = 1; k < 4; ++k)
        if (phase[k] > phase[down])
            down = k;
    double second = 0;
    for (int k = 0; k < 4; ++k)
        if (k != down)
            second = std::max(second, phase[k]);
    // ---- into the map
    m.bpmMilli = static_cast<std::int32_t>(dm::round(60.0 / b * 1000));
    m.periodUs = static_cast<std::int32_t>(dm::round(b * 1e6));
    m.offsetUs = static_cast<std::int32_t>(dm::round(a * 1e6));
    m.gridFit = static_cast<std::int32_t>(dm::round(gridFit * 1000));
    m.downbeat = down;
    m.barConfidence = phase[down] > 0 ? static_cast<std::int32_t>(dm::round(clamp01((phase[down] - second) / phase[down]) * 1000)) : 0;
    double conf = (0.4 * supportGain + 0.3 * clamp01(cAc * 2) + 0.3 * clamp01((contrast - 1.5) / 3)) * (0.5 + 0.5 * gridFit);
    if (t.size() < 8)
        conf *= static_cast<double>(t.size()) / 8;
    m.confidence = static_cast<std::int32_t>(dm::round(clamp01(conf) * 1000));
    std::int32_t prev = 0;
    for (double x : t)
    {
        std::int32_t ms = static_cast<std::int32_t>(dm::round(std::max(0.0, x) * 1000));
        if (ms < prev)
            ms = prev;
        m.beats.push_back(prev = ms);
    }
}

void Analyzer::levelsDone()
{
    Work& w = *w_;
    Map& m = *map_;
    m.bands = opt_.bands;
    m.levelHop = kHop;
    const float top = *std::max_element(w.bandDb.begin(), w.bandDb.end());
    m.levels.resize(w.bandDb.size());
    for (std::size_t i = 0; i < w.bandDb.size(); ++i)
        m.levels[i] = static_cast<std::uint8_t>(dm::round(clamp01((w.bandDb[i] - (top - 60.0)) / 60.0) * 255));
    const float loud = *std::max_element(w.loudDb.begin(), w.loudDb.end());
    m.loudness.resize(w.loudDb.size());
    for (std::size_t i = 0; i < w.loudDb.size(); ++i)
        m.loudness[i] = static_cast<std::uint8_t>(dm::round(clamp01((w.loudDb[i] - (loud - 60.0)) / 60.0) * 255));
}

void Analyzer::pitchTrack()
{
    Work& w = *w_;
    Map& m = *map_;
    m.pitchHop = 1024;
    std::int16_t span[kPitchSpan];
    const std::int64_t n = static_cast<std::int64_t>(pcm_.size());
    for (int c = 0; c < 64 && static_cast<std::int64_t>(w.pitchFrame) * 1024 < n; ++c, ++w.pitchFrame)
    {
        const std::int64_t s0 = static_cast<std::int64_t>(w.pitchFrame) * 1024 - kPitchSpan / 2;
        for (int i = 0; i < kPitchSpan; ++i)
        {
            const std::int64_t j = s0 + i;
            span[i] = j >= 0 && j < n ? pcm_[static_cast<std::size_t>(j)] : 0;
        }
        const Pitch p = yin(span, kPitchSpan);
        m.pitchHz.push_back(static_cast<float>(dm::round(p.hz * 10) / 10.0));
        m.pitchConf.push_back(static_cast<std::uint8_t>(dm::round(p.confidence * 255)));
    }
}

} // namespace beat
