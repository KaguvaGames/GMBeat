#include "bt_live.h"
#include "bt_analysis.h"
#include "bt_fpenv.h"
#include "bt_math.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace beat
{

namespace
{
constexpr int kKeep = kRate * 3;   // samples kept
constexpr int kHistory = 512;      // frames of onset curve for the tempo (5.9 s)
double clamp01(double v) { return v < 0 ? 0 : v > 1 ? 1 : v; }
} // namespace

Live::Live(int rate, int channels, int format, int bands, double minBpm, double maxBpm, double sensitivity)
    : rate_(rate), channels_(channels), format_(format), bands_(std::max(1, std::min(64, bands))), minBpm_(minBpm), maxBpm_(maxBpm),
      sens_(std::max(0.1, std::min(10.0, sensitivity)))
{
    win_ = hann(kFrame);
    buf_.resize(kFrame);
    mag_.resize(kFrame / 2 + 1);
    const double lo = 40, hi = 11000, binHz = static_cast<double>(kRate) / kFrame;
    for (int b = 0; b < bands_; ++b)
    {
        const double e0 = lo * dm::exp(dm::log(hi / lo) * b / bands_), e1 = lo * dm::exp(dm::log(hi / lo) * (b + 1) / bands_);
        int k0 = static_cast<int>(std::ceil(e0 / binHz)), k1 = static_cast<int>(std::ceil(e1 / binHz)) - 1;
        if (k1 < k0)
            k0 = k1 = static_cast<int>(dm::round(std::sqrt(e0 * e1) / binHz));
        bandLo_.push_back(std::max(1, k0));
        bandHi_.push_back(std::min(kFrame / 2, std::max(1, k1)));
    }
    reset();
}

void Live::reset()
{
    res_ = std::make_unique<Resampler>(rate_);
    pcm_.clear();
    pcmBase_ = 0;
    nextFrame_ = 0;
    logPrev_.assign(kFrame / 2 + 1, 0.0f);
    softPrev_.assign(kFrame / 2 + 1, 0.0f);
    bandLevel_.assign(static_cast<std::size_t>(bands_), 0.0);
    bandTop_.assign(1, -200.0);
    for (auto& f : flux_)
        f.clear();
    norm_.assign(kLanes, 1e-6);
    frames_ = 0;
    loudTop_ = -200;
    oss_.clear();
    period_ = 0;
    lastBeatFrame_ = -1;
    tempoAt_ = 0;
    st_ = LiveState{};
    recent_.clear();
}

int Live::feed(const unsigned char* data, std::size_t frames)
{
    const FpDefault fp;
    st_.newOnsets = st_.newBeats = 0;
    for (int& n : st_.newLane)
        n = 0;
    recent_.clear();
    const std::size_t ch = static_cast<std::size_t>(channels_);
    mono_.resize(frames);
    for (std::size_t i = 0; i < frames; ++i)
    {
        float s = 0;
        for (std::size_t c = 0; c < ch; ++c)
        {
            if (format_ == 0)
            {
                std::int16_t v;
                std::memcpy(&v, data + (i * ch + c) * 2, 2);
                s += static_cast<float>(v) * (1.0f / 32768.0f);
            }
            else
            {
                float v;
                std::memcpy(&v, data + (i * ch + c) * 4, 4);
                s += v == v ? v : 0.0f;
            }
        }
        mono_[i] = ch == 1 ? s : s / static_cast<float>(ch);
    }
    res_->push(mono_.data(), frames, pcm_);
    while (nextFrame_ + kFrame / 2 <= pcmBase_ + static_cast<std::int64_t>(pcm_.size()))
    {
        frame();
        nextFrame_ += kHop;
    }
    // keep the last 3 seconds (and what the next frame needs)
    const std::int64_t keepFrom = std::min(pcmBase_ + static_cast<std::int64_t>(pcm_.size()) - kKeep, nextFrame_ - kFrame / 2);
    if (keepFrom > pcmBase_)
    {
        pcm_.erase(pcm_.begin(), pcm_.begin() + (keepFrom - pcmBase_));
        pcmBase_ = keepFrom;
    }
    st_.time = static_cast<double>(pcmBase_ + static_cast<std::int64_t>(pcm_.size())) / kRate;
    return st_.newOnsets;
}

void Live::frame()
{
    const std::int64_t s0 = nextFrame_ - kFrame / 2;
    double e = 0, ew = 0;
    for (int i = 0; i < kFrame; ++i)
    {
        const std::int64_t j = s0 + i - pcmBase_;
        const float v = j >= 0 && j < static_cast<std::int64_t>(pcm_.size()) ? pcm_[static_cast<std::size_t>(j)] * (1.0f / 32768.0f) : 0.0f;
        const float x = v * win_[static_cast<std::size_t>(i)];
        buf_[static_cast<std::size_t>(i)] = x;
        e += static_cast<double>(x) * x;
        ew += static_cast<double>(win_[static_cast<std::size_t>(i)]) * win_[static_cast<std::size_t>(i)];
    }
    fft_.magnitudes(buf_.data(), mag_.data());
    double fl[kLanes] = {0, 0, 0, 0};
    for (int l = 0; l < kLanes; ++l)
    {
        int k0, k1;
        Lanes::bins(l, k0, k1);
        for (int k = k0; k <= k1; ++k)
        {
            const float m = mag_[static_cast<std::size_t>(k)];
            const float now = l == kAll ? dm::logf(1.0f + 10.0f * m) : dm::logf(1.0f + 0.1f * m);
            const float d = now - (l == kAll ? logPrev_ : softPrev_)[static_cast<std::size_t>(k)];
            if (frames_ > 0 && d > 0)
                fl[l] += d;
        }
    }
    for (int k = 0; k <= kFrame / 2; ++k)
    {
        logPrev_[static_cast<std::size_t>(k)] = dm::logf(1.0f + 10.0f * mag_[static_cast<std::size_t>(k)]);
        softPrev_[static_cast<std::size_t>(k)] = dm::logf(1.0f + 0.1f * mag_[static_cast<std::size_t>(k)]);
    }
    const double loud = 10 * dm::log10(e / ew + 1e-12);
    loudTop_ = std::max(loudTop_ - 0.005, loud);
    st_.level = clamp01((loud + 60) / 60);
    // bands, against the loudest band lately
    double top = bandTop_[0] - 0.005;
    std::vector<double> db(static_cast<std::size_t>(bands_));
    for (int b = 0; b < bands_; ++b)
    {
        double p = 0;
        for (int k = bandLo_[static_cast<std::size_t>(b)]; k <= bandHi_[static_cast<std::size_t>(b)]; ++k)
            p += static_cast<double>(mag_[static_cast<std::size_t>(k)]) * mag_[static_cast<std::size_t>(k)];
        p /= (bandHi_[static_cast<std::size_t>(b)] - bandLo_[static_cast<std::size_t>(b)] + 1);
        db[static_cast<std::size_t>(b)] = 10 * dm::log10(p + 1e-12);
        top = std::max(top, db[static_cast<std::size_t>(b)]);
    }
    bandTop_[0] = top;
    for (int b = 0; b < bands_; ++b)
        bandLevel_[static_cast<std::size_t>(b)] = clamp01((db[static_cast<std::size_t>(b)] - (top - 60)) / 60);
    // onsets, 3 frames late
    for (int l = 0; l < kLanes; ++l)
    {
        norm_[static_cast<std::size_t>(l)] = std::max(norm_[static_cast<std::size_t>(l)] * 0.9995, fl[l]);
        flux_[l].push_back(fl[l] / norm_[static_cast<std::size_t>(l)]);
        if (flux_[l].size() > 32)
            flux_[l].erase(flux_[l].begin());
    }
    oss_.push_back(flux_[kAll].back());
    if (oss_.size() > kHistory)
        oss_.erase(oss_.begin());
    ++frames_;
    const double gateLoud = loud;
    for (int l = 0; l < kLanes; ++l)
    {
        const std::vector<double>& x = flux_[l];
        const int n = static_cast<int>(x.size());
        const int m = n - 4;
        if (m < 11)
            continue;
        const double v = x[static_cast<std::size_t>(m)];
        const double floor = (l == kLow ? 0.35 : l == kMid ? 0.15 : 0.08) / sens_;
        if (v < floor || !(v > x[static_cast<std::size_t>(m - 1)]) || v < x[static_cast<std::size_t>(m + 1)])
            continue;
        bool topv = true;
        for (int j = m - 3; j <= m + 3 && topv; ++j)
            if (x[static_cast<std::size_t>(j)] > v)
                topv = false;
        double mean = 0;
        for (int j = m - 10; j <= m + 3; ++j)
            mean += x[static_cast<std::size_t>(j)];
        mean /= 14;
        if (!topv || v < mean + 0.1 / sens_ || gateLoud < loudTop_ - 50 || gateLoud < -75)
            continue;
        // no second onset within 4 frames in this lane
        const double t = static_cast<double>(nextFrame_ - 3 * kHop) / kRate;
        bool near = false;
        for (const LiveOnset& r : recent_)
            if (r.lane == l && t - r.time < 4.0 * kHop / kRate)
                near = true;
        if (near)
            continue;
        LiveOnset o;
        o.time = t;
        o.lane = l;
        o.strength = std::min(1.0, v);
        recent_.push_back(o);
        st_.newLane[l]++;
        if (l == kAll)
        {
            st_.newOnsets++;
            st_.onsets++;
            st_.last = o;
        }
    }
    if (frames_ - tempoAt_ >= 43 && oss_.size() >= 258)
    {
        tempoAt_ = frames_;
        tempo();
    }
    if (period_ > 0)
    {
        const double now = static_cast<double>(frames_ - 1);
        while (now >= lastBeatFrame_ + period_)
        {
            lastBeatFrame_ += period_;
            st_.beats++;
            st_.newBeats++;
        }
        st_.phase = clamp01((now - lastBeatFrame_) / period_);
    }
}

void Live::tempo()
{
    const int F = static_cast<int>(oss_.size());
    const double fps = static_cast<double>(kRate) / kHop;
    std::vector<double> o(static_cast<std::size_t>(F));
    for (int i = 0; i < F; ++i)
    {
        const int a = std::max(0, i - 32), b = std::min(F, i + 33);
        double s = 0;
        for (int j = a; j < b; ++j)
            s += oss_[static_cast<std::size_t>(j)];
        o[static_cast<std::size_t>(i)] = std::max(0.0, oss_[static_cast<std::size_t>(i)] - s / (b - a));
    }
    const int lmin = std::max(2, static_cast<int>(std::floor(fps * 60 / maxBpm_)));
    const int lmax = std::min(F / 2, static_cast<int>(std::ceil(fps * 60 / minBpm_)));
    auto ac = [&](int L) {
        if (L >= F)
            return 0.0;
        double s = 0;
        for (int i = 0; i + L < F; ++i)
            s += o[static_cast<std::size_t>(i)] * o[static_cast<std::size_t>(i + L)];
        return s / (F - L);
    };
    const double ac0 = ac(0);
    if (!(ac0 > 0) || lmax <= lmin)
    {
        st_.confidence = 0;
        return;
    }
    int best = -1;
    double bestS = -1;
    std::vector<double> sc(static_cast<std::size_t>(lmax) + 2, 0.0);
    for (int L = lmin - 1; L <= lmax + 1; ++L)
        sc[static_cast<std::size_t>(std::max(0, L))] = ac(L) + 0.5 * ac(2 * L);
    for (int L = lmin; L <= lmax; ++L)
    {
        const double z = dm::log2(fps * 60 / L / 120);
        const double s = sc[static_cast<std::size_t>(L)] * dm::exp(-0.5 * z * z);
        if (s > bestS)
        {
            bestS = s;
            best = L;
        }
    }
    double p = best;
    const double a = sc[static_cast<std::size_t>(best - 1)], b = sc[static_cast<std::size_t>(best)], c = sc[static_cast<std::size_t>(best + 1)];
    if (a - 2 * b + c < 0)
        p += std::max(-0.5, std::min(0.5, 0.5 * (a - c) / (a - 2 * b + c)));
    const double conf = clamp01(2 * ac(best) / ac0);
    st_.confidence = conf;
    if (conf < 0.15)
    {
        period_ = 0;
        st_.bpm = 0;
        return;
    }
    // phase: where the comb of the last 4 beats fits the curve best
    int bestPh = 0;
    double bestV = -1;
    for (int ph = 0; ph < static_cast<int>(p); ++ph)
    {
        double v = 0;
        for (int j = 0; j < 4; ++j)
        {
            const int i = F - 1 - ph - static_cast<int>(dm::round(j * p));
            if (i >= 0)
                v += o[static_cast<std::size_t>(i)];
        }
        if (v > bestV)
        {
            bestV = v;
            bestPh = ph;
        }
    }
    const double candidate = static_cast<double>(frames_ - 1 - bestPh);
    if (period_ <= 0 || std::fabs(candidate - lastBeatFrame_) > 0.2 * p)
        lastBeatFrame_ = candidate;
    period_ = p;
    st_.bpm = 60 * fps / p;
}

void Live::spectrumNow(int bins, float* out) const
{
    spectrum(pcm_.data(), pcm_.size(), static_cast<std::int64_t>(pcm_.size()) - kSpectrumSize / 2, bins, out);
}

Pitch Live::pitchNow() const
{
    if (pcm_.size() < static_cast<std::size_t>(kPitchSpan))
        return Pitch{};
    return yin(pcm_.data() + (pcm_.size() - kPitchSpan), kPitchSpan);
}

} // namespace beat
