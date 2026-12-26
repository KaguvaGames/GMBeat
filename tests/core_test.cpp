// GMBeat core test: made-up songs with known beats, onsets and notes, analysed by the same code as the extension.
//   bash tests/run.sh                  (on the Mac or Linux; prints a table and "core: N passed, M failed")
//   ./core_test file.ogg [min max]     analyses one file and prints what it found
// Nothing is played: everything stays in memory.
#include "bt_analysis.h"
#include "bt_live.h"
#include "bt_math.h"
#include "bt_pitch.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <thread>
#include <cstdlib>
#include <memory>
#include <string>
#include <vector>

using namespace beat;

static int passed = 0, failed = 0;
static void check(bool ok, const char* what, const std::string& detail = "")
{
    (ok ? passed : failed)++;
    if (!ok)
        std::printf("  FAIL %s %s\n", what, detail.c_str());
}

// ---- a tiny deterministic synthesiser
struct Rng
{
    std::uint32_t s = 12345;
    float next()
    {
        s = s * 1664525u + 1013904223u;
        return static_cast<float>((s >> 8) & 0xFFFF) / 32768.0f - 1.0f;
    }
};

struct Song
{
    int rate = 44100;
    std::vector<float> x;
    std::vector<double> beats, kicks, snares, hats;
    void ensure(double sec) { x.resize(std::max(x.size(), static_cast<std::size_t>(sec * rate) + 1), 0.0f); }
    void kick(double t, float g)
    {
        kicks.push_back(t);
        const std::size_t s0 = static_cast<std::size_t>(t * rate);
        double ph = 0;
        for (int i = 0; i < rate * 0.25; ++i)
        {
            const double u = static_cast<double>(i) / rate;
            const double f = 50 + 70 * std::exp(-u * 30);
            ph += 2 * M_PI * f / rate;
            if (s0 + i < x.size())
                x[s0 + i] += g * static_cast<float>(std::sin(ph) * std::exp(-u * 12));
        }
    }
    void snare(double t, float g, Rng& r)
    {
        snares.push_back(t);
        const std::size_t s0 = static_cast<std::size_t>(t * rate);
        for (int i = 0; i < rate * 0.18; ++i)
        {
            const double u = static_cast<double>(i) / rate;
            const float v = 0.6f * r.next() * static_cast<float>(std::exp(-u * 25)) + 0.4f * static_cast<float>(std::sin(2 * M_PI * 190 * u) * std::exp(-u * 20));
            if (s0 + i < x.size())
                x[s0 + i] += g * v;
        }
    }
    void hat(double t, float g, Rng& r)
    {
        hats.push_back(t);
        const std::size_t s0 = static_cast<std::size_t>(t * rate);
        float prev = 0;
        for (int i = 0; i < rate * 0.05; ++i)
        {
            const double u = static_cast<double>(i) / rate;
            const float n = r.next();
            const float hp = n - prev; // crude high pass
            prev = n;
            if (s0 + i < x.size())
                x[s0 + i] += g * 0.5f * hp * static_cast<float>(std::exp(-u * 70));
        }
    }
    void tone(double t, double dur, double hz, float g, int harmonics)
    {
        const std::size_t s0 = static_cast<std::size_t>(t * rate);
        for (int i = 0; i < rate * dur; ++i)
        {
            const double u = static_cast<double>(i) / rate;
            const double env = std::min(1.0, u * 50) * std::min(1.0, (dur - u) * 50);
            double v = 0;
            for (int h = 1; h <= harmonics; ++h)
                v += std::sin(2 * M_PI * hz * h * u) / h;
            if (s0 + i < x.size())
                x[s0 + i] += g * static_cast<float>(v * env);
        }
    }
};

// A drum loop: kick on 1 and 3 (accented 1), snare on 2 and 4, hats on eighths; optional bass and chords
static Song drums(double bpm, double seconds, double start, int rate, bool music, std::uint32_t seed)
{
    Song s;
    s.rate = rate;
    s.ensure(seconds + 1);
    Rng r;
    r.s = seed;
    const double p = 60 / bpm;
    for (int k = 0; start + k * p < seconds; ++k)
    {
        const double t = start + k * p;
        s.beats.push_back(t);
        if (k % 2 == 0)
            s.kick(t, k % 4 == 0 ? 0.9f : 0.6f);
        else
            s.snare(t, 0.45f, r);
        s.hat(t, 0.25f, r);
        s.hat(t + p / 2, 0.15f, r);
        if (music && k % 4 == 0)
        {
            static const double roots[4] = {110, 87.31, 130.81, 98};
            const double root = roots[(k / 4) % 4];
            s.tone(t, p * 4, root, 0.18f, 3);       // bass
            s.tone(t, p * 4, root * 4, 0.05f, 2);   // chord
            s.tone(t, p * 4, root * 5, 0.05f, 2);
            s.tone(t, p * 4, root * 6, 0.05f, 2);
        }
    }
    return s;
}

static std::unique_ptr<Map> analyse(const Song& s, const Options& o, double* secs = nullptr)
{
    std::vector<unsigned char> bytes(s.x.size() * 4);
    std::memcpy(bytes.data(), s.x.data(), bytes.size());
    auto d = std::make_unique<Decoder>();
    const std::string e = d->openPcm(std::move(bytes), s.rate, 1, 1);
    if (!e.empty())
    {
        std::printf("openPcm: %s\n", e.c_str());
        return nullptr;
    }
    const auto t0 = std::chrono::steady_clock::now();
    Analyzer a(std::move(d), o);
    while (a.step(0))
    {
    }
    if (secs)
        *secs = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    if (a.failed())
    {
        std::printf("analysis: %s\n", a.error().c_str());
        return nullptr;
    }
    return a.take();
}

// F-measure of found times against true ones within tol; mean absolute error of the matches (ms)
static void match(const std::vector<double>& truth, const std::vector<double>& found, double tol, double& f, double& err, double& bias)
{
    std::vector<char> used(found.size(), 0);
    int hits = 0;
    double e = 0, b = 0;
    for (double t : truth)
    {
        int best = -1;
        double bd = tol;
        for (std::size_t i = 0; i < found.size(); ++i)
            if (!used[i] && std::fabs(found[i] - t) <= bd)
            {
                bd = std::fabs(found[i] - t);
                best = static_cast<int>(i);
            }
        if (best >= 0)
        {
            used[static_cast<std::size_t>(best)] = 1;
            ++hits;
            e += bd;
            b += found[static_cast<std::size_t>(best)] - t;
        }
    }
    const double prec = found.empty() ? 0 : static_cast<double>(hits) / found.size();
    const double rec = truth.empty() ? 0 : static_cast<double>(hits) / truth.size();
    f = prec + rec > 0 ? 2 * prec * rec / (prec + rec) : 0;
    err = hits ? e / hits * 1000 : 0;
    bias = hits ? b / hits * 1000 : 0;
}

static std::vector<double> secsOf(const std::vector<std::int32_t>& ms)
{
    std::vector<double> v;
    for (auto x : ms)
        v.push_back(x / 1000.0);
    return v;
}
static std::vector<double> secsOf(const std::vector<Onset>& o)
{
    std::vector<double> v;
    for (auto x : o)
        v.push_back(x.ms / 1000.0);
    return v;
}

static void tempoCase(double bpm, bool music, int rate, double start, double minB = 70, double maxB = 180)
{
    Song s = drums(bpm, 30, start, rate, music, static_cast<std::uint32_t>(bpm * 100));
    Options o;
    o.minBpm = minB;
    o.maxBpm = maxB;
    double secs = 0;
    auto m = analyse(s, o, &secs);
    char name[96];
    std::snprintf(name, sizeof name, "%s %.1f BPM @%d Hz start %.2f", music ? "music" : "drums", bpm, rate, start);
    if (!m)
    {
        check(false, name, "no map");
        return;
    }
    const double found = m->bpmMilli / 1000.0;
    double fb, eb, bb, fk, ek, bk, fs, es, bs, fh, eh, bh;
    match(s.beats, secsOf(m->beats), 0.07, fb, eb, bb);
    match(s.kicks, secsOf(m->onsets[kLow]), 0.03, fk, ek, bk);
    match(s.snares, secsOf(m->onsets[kMid]), 0.03, fs, es, bs);
    match(s.hats, secsOf(m->onsets[kHigh]), 0.03, fh, eh, bh);
    double fa, ea, ba;
    match(s.hats, secsOf(m->onsets[kAll]), 0.03, fa, ea, ba);
    std::vector<double> strongAll;
    for (auto& on : m->onsets[kAll])
        if (on.strength >= 400)
            strongAll.push_back(on.ms / 1000.0);
    double fs2, es2, bs2;
    match(s.beats, strongAll, 0.05, fs2, es2, bs2);
    std::printf("  all lane vs every hit: F %.3f err %.1f bias %+.1f (%zu found); strong vs beats F %.3f err %.1f bias %+.1f (%zu)\n", fa, ea, ba,
                m->onsets[kAll].size(), fs2, es2, bs2, strongAll.size());
    // grid error: grid beats against the truth
    std::vector<double> grid;
    for (int k = -2; k < 200; ++k)
    {
        const double t = m->offsetUs / 1e6 + k * m->periodUs / 1e6;
        if (t >= s.beats.front() - 0.01 && t <= s.beats.back() + 0.01)
            grid.push_back(t);
    }
    double fg, eg, bg;
    match(s.beats, grid, 0.07, fg, eg, bg);
    std::printf("%-36s bpm %8.3f (err %6.3f) conf %.3f fit %.3f | beats F %.3f err %4.1f ms bias %+5.1f | grid F %.3f err %4.1f | kick F %.2f %4.1f ms %+5.1f | snare F %.2f %4.1f %+5.1f | hat F %.2f %4.1f %+5.1f | %.2f s | n %zu/%zu %zu/%zu %zu/%zu\n",
                name, found, found - bpm, m->confidence / 1000.0, m->gridFit / 1000.0, fb, eb, bb, fg, eg, fk, ek, bk, fs, es, bs, fh, eh, bh, secs, m->onsets[kLow].size(), s.kicks.size(), m->onsets[kMid].size(), s.snares.size(), m->onsets[kHigh].size(), s.hats.size());
    check(std::fabs(found - bpm) < 0.1, name, "bpm");
    check(fb > 0.95, name, "beat F");
    check(eg < 6, name, "grid error");
    check(m->confidence > 700, name, "confidence");
    check(fk > 0.7 && ek < 6, name, "kick onsets"); // the low lane also hears bass notes: frequency regions, not instruments
    check(fh > 0.85 && eh < 6, name, "hat onsets");
    check(m->downbeat == 0 || std::fabs(s.beats[0] - m->beats[static_cast<std::size_t>(m->downbeat)] / 1000.0) < 0.07 ||
              (m->beats.size() > 4 && std::fabs(std::fmod(m->beats[static_cast<std::size_t>(m->downbeat)] / 1000.0 - start + 0.01, 4 * 60 / bpm)) < 0.08),
          name, "downbeat");
    // JSON round trip
    Map back;
    std::string why;
    const bool ok = Map::fromJson(m->json(true), back, why);
    check(ok && back.hash() == m->hash() && back.json(true) == m->json(true), name, "json round trip " + why);
}

int main(int argc, char** argv)
{
    if (argc >= 2)
    {
        if (std::getenv("GMBEAT_DIRTY")) // later allocations get used memory full of junk, as inside a game: finds unset memory
        {
            std::vector<void*> junk;
            for (int i = 0; i < 4000; ++i)
            {
                const std::size_t n = 64 + static_cast<std::size_t>(i % 97) * 1031;
                void* p = std::malloc(n);
                std::memset(p, 0x5A + i % 7, n);
                junk.push_back(p);
            }
            for (void* p : junk)
                std::free(p);
        }
        std::ifstream f(argv[1], std::ios::binary);
        std::vector<unsigned char> data((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
        auto d = std::make_unique<Decoder>();
        const std::string e = d->openFile(std::move(data));
        if (!e.empty())
        {
            std::printf("error: %s\n", e.c_str());
            return 1;
        }
        Options o;
        if (argc >= 4)
        {
            o.minBpm = std::atof(argv[2]);
            o.maxBpm = std::atof(argv[3]);
        }
        const auto t0 = std::chrono::steady_clock::now();
        // GMBEAT_STEP_MS: steps of that many milliseconds, as the extension runs them; GMBEAT_TWICE: a second analysis of the same
        // file on another thread at the same time
        const char* stepMs = std::getenv("GMBEAT_STEP_MS");
        std::thread other;
        std::string otherHash;
        if (std::getenv("GMBEAT_TWICE"))
            other = std::thread([&] {
                std::ifstream g(std::getenv("GMBEAT_OTHER") ? std::getenv("GMBEAT_OTHER") : argv[1], std::ios::binary);
                std::vector<unsigned char> bytes((std::istreambuf_iterator<char>(g)), std::istreambuf_iterator<char>());
                auto d2 = std::make_unique<Decoder>();
                d2->openFile(std::move(bytes));
                Analyzer a2(std::move(d2), o);
                while (a2.step(stepMs ? std::atof(stepMs) : 0))
                {
                }
                otherHash = a2.take()->hash();
            });
        Analyzer a(std::move(d), o);
        while (a.step(stepMs ? std::atof(stepMs) : 0))
        {
        }
        if (other.joinable())
        {
            other.join();
            std::printf("the other thread: hash %s\n", otherHash.c_str());
        }
        if (a.failed())
        {
            std::printf("error: %s\n", a.error().c_str());
            return 1;
        }
        auto m = a.take();
        std::printf("%s: %s %d Hz %d ch, %.2f s, bpm %.3f conf %.3f fit %.3f beats %zu onsets low %zu mid %zu high %zu all %zu downbeat %d pcm %08x hash %s (%.2f s)\n",
                    argv[1], m->kind.c_str(), m->sourceRate, m->sourceChannels, m->durationMs / 1000.0, m->bpmMilli / 1000.0, m->confidence / 1000.0,
                    m->gridFit / 1000.0, m->beats.size(), m->onsets[0].size(), m->onsets[1].size(), m->onsets[2].size(), m->onsets[3].size(), m->downbeat,
                    m->pcmHash, m->hash().c_str(), std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count());
        {
            Map back;
            std::string why;
            const bool okBack = Map::fromJson(m->json(true), back, why);
            std::printf("json with levels: %s %s, back hash %s, band 3 at 5 s %.6f / %.6f, sizes %zu %zu\n", okBack ? "read" : "NOT READ", why.c_str(),
                        okBack ? back.hash().c_str() : "-", m->band(5, 3), okBack ? back.band(5, 3) : -1.0, m->levels.size(), back.levels.size());
        }
        if (argc >= 5)
            std::printf("%s\n", m->json(false).c_str());
        return 0;
    }

    std::printf("== maths\n");
    {
        double worst = 0;
        for (int i = -2000; i <= 2000; ++i)
        {
            const double x = i * 0.01;
            worst = std::max(worst, std::fabs(dm::sin(x) - std::sin(x)));
            worst = std::max(worst, std::fabs(dm::cos(x) - std::cos(x)));
            if (x > -20 && x < 20)
                worst = std::max(worst, std::fabs(dm::exp(x) - std::exp(x)) / std::exp(x));
            if (x > 0)
                worst = std::max(worst, std::fabs(dm::log(x) - std::log(x)));
        }
        std::printf("worst difference to the C library: %.3g\n", worst);
        check(worst < 1e-13, "deterministic maths accuracy");
        check(dm::pow(3, 4) == 81 && dm::pow(2, -2) == 0.25, "pow of whole numbers");
    }

    std::printf("== tempo, beats and onsets (30 s songs)\n");
    for (double bpm : {75.0, 90.0, 100.0, 110.0, 120.0, 128.0, 140.0, 150.0, 165.0})
        tempoCase(bpm, false, 44100, 0.37);
    for (double bpm : {85.0, 120.0, 132.5, 174.0})
        tempoCase(bpm, true, 44100, 0.81, bpm > 170 ? 100 : 70, bpm > 170 ? 200 : 180);
    tempoCase(123.0, true, 48000, 0.5);
    tempoCase(97.0, true, 22050, 0.25);
    tempoCase(140.0, true, 32000, 1.0);

    std::printf("== the same song at other rates gives the same beats\n");
    {
        Options o;
        auto a = analyse(drums(118, 20, 0.4, 44100, true, 7), o);
        auto b = analyse(drums(118, 20, 0.4, 48000, true, 7), o);
        double f, e, bias;
        match(secsOf(a->beats), secsOf(b->beats), 0.01, f, e, bias);
        std::printf("44.1 vs 48 kHz: F %.3f err %.2f ms, bpm %.3f vs %.3f\n", f, e, a->bpmMilli / 1000.0, b->bpmMilli / 1000.0);
        check(f > 0.95 && e < 3, "rate independence");
    }

    std::printf("== no beat\n");
    {
        Song n;
        n.ensure(15);
        Rng r;
        for (float& v : n.x)
            v = 0.3f * r.next();
        auto m = analyse(n, Options{});
        std::printf("white noise: bpm %.3f conf %.3f beats %zu onsets %zu\n", m->bpmMilli / 1000.0, m->confidence / 1000.0, m->beats.size(), m->onsets[kAll].size());
        check(m->confidence < 400, "noise has low confidence", std::to_string(m->confidence));
        Song z;
        z.ensure(10);
        auto q = analyse(z, Options{});
        std::printf("silence: bpm %.3f conf %.3f beats %zu onsets %zu\n", q->bpmMilli / 1000.0, q->confidence / 1000.0, q->beats.size(), q->onsets[kAll].size());
        check(q->bpmMilli == 0 && q->beats.empty() && q->onsets[kAll].empty(), "silence has no beat");
    }

    std::printf("== live\n");
    for (double bpm : {96.0, 120.0, 140.0})
    {
        Song s = drums(bpm, 20, 0.3, 48000, true, 99);
        Live live(48000, 1, 1, 16, 70, 180, 1);
        int onsets = 0, beats = 0;
        double bpmAt10 = 0, levelAt10 = 0, band0 = 0;
        float sp[16] = {0};
        for (std::size_t i = 0; i + 1024 <= s.x.size(); i += 1024)
        {
            onsets += live.feed(reinterpret_cast<const unsigned char*>(s.x.data() + i), 1024);
            if (live.state().time > 10)
            {
                beats += live.state().newBeats;
                if (bpmAt10 == 0)
                {
                    bpmAt10 = live.state().bpm;
                    levelAt10 = live.state().level;
                    band0 = live.band(1);
                    live.spectrumNow(16, sp);
                }
            }
        }
        const double expect = (live.state().time - 10) * bpm / 60;
        std::printf("live %.0f BPM: bpm at 10 s %.2f, end %.2f conf %.2f; onsets %d (hits %zu); beats after 10 s %d (expected %.1f); level %.2f band0 %.2f\n", bpm,
                    bpmAt10, live.state().bpm, live.state().confidence, onsets, s.hats.size(), beats, expect, levelAt10, band0);
        check(std::fabs(live.state().bpm - bpm) < 1.5, "live tempo");
        check(std::fabs(beats - expect) <= 2, "live beat count");
        check(onsets > 0.8 * s.hats.size() && onsets < 1.3 * s.hats.size(), "live onsets");
        float spMax = 0;
        for (float v : sp)
            spMax = std::max(spMax, v);
        check(spMax > 0.2f && levelAt10 > 0.2, "live spectrum and level");
    }

    std::printf("== pitch\n");
    {
        double worst = 0;
        for (double hz : {82.41, 110.0, 146.83, 196.0, 261.63, 329.63, 440.0, 523.25, 659.25, 880.0, 1046.5})
            for (int harm : {1, 5})
            {
                Song s;
                s.rate = 22050;
                s.ensure(1);
                s.tone(0.1, 0.8, hz, 0.3f, harm);
                std::vector<std::int16_t> pcm;
                for (float v : s.x)
                    pcm.push_back(static_cast<std::int16_t>(std::lround(v * 32767)));
                const Pitch p = yin(pcm.data() + 8000, kPitchSpan);
                const double cents = p.hz > 0 ? 1200 * std::log2(p.hz / hz) : 9999;
                worst = std::max(worst, std::fabs(cents));
                std::printf("%8.2f Hz (%d harmonics): %8.2f Hz %+6.1f cents conf %.2f %s\n", hz, harm, p.hz, cents, p.confidence, noteName(midiOf(p.hz)).c_str());
            }
        check(worst < 5, "pitch within 5 cents", std::to_string(worst));
        Song s;
        s.rate = 22050;
        s.ensure(2);
        s.tone(0.0, 2, 220, 0.3f, 4);
        Options o;
        o.pitch = true;
        auto m = analyse(s, o);
        const Pitch p = m->pitchAt(1.0);
        std::printf("pitch track at 1.0 s: %.1f Hz conf %.2f (%zu values)\n", p.hz, p.confidence, m->pitchHz.size());
        check(std::fabs(p.hz - 220) < 1, "pitch track");
        Map back;
        std::string why;
        check(Map::fromJson(m->json(false), back, why) && back.hash() == m->hash(), "pitch json round trip", why);
    }

    std::printf("== spectrum\n");
    {
        Song s;
        s.rate = 22050;
        s.ensure(1);
        s.tone(0, 1, 1000, 1.0f, 1);
        std::vector<std::int16_t> pcm;
        for (float v : s.x)
            pcm.push_back(static_cast<std::int16_t>(std::lround(std::max(-1.0f, std::min(1.0f, v)) * 32767)));
        float out[32];
        spectrum(pcm.data(), pcm.size(), 11025, 32, out);
        int top = 0;
        for (int b = 1; b < 32; ++b)
            if (out[b] > out[top])
                top = b;
        const double e0 = 30 * std::exp(std::log(11025.0 / 30) * top / 32), e1 = 30 * std::exp(std::log(11025.0 / 30) * (top + 1) / 32);
        std::printf("1 kHz full-scale sine: loudest band %d (%.0f-%.0f Hz) = %.3f, band 2 = %.3f\n", top, e0, e1, out[top], out[2]);
        check(e0 <= 1250 && e1 >= 800 && out[top] > 0.95 && out[2] < 0.3, "spectrum");
    }

    std::printf("core: %d passed, %d failed\n", passed, failed);
    return failed ? 1 : 0;
}
