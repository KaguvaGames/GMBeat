#include "bt_pitch.h"
#include "bt_fft.h"
#include "bt_fpenv.h"
#include "bt_math.h"

#include <algorithm>
#include <memory>

namespace beat
{

Pitch yin(const std::int16_t* x, std::size_t n)
{
    const FpDefault fp;
    Pitch p;
    if (n < static_cast<std::size_t>(kPitchSpan))
        return p;
    // the middle kPitchSpan samples, halved to 11025 Hz (a [1 2 1] filter first)
    const std::size_t start = (n - kPitchSpan) / 2;
    const int m = kPitchSpan / 2;
    float y[kPitchSpan / 2];
    double energy = 0;
    for (int i = 0; i < m; ++i)
    {
        const std::size_t j = start + static_cast<std::size_t>(i) * 2;
        const float a = j > 0 ? x[j - 1] : x[j], b = x[j], c = x[j + 1];
        y[i] = (a + 2 * b + c) * (1.0f / (4 * 32768.0f));
        energy += static_cast<double>(y[i]) * y[i];
    }
    if (energy / m < 1e-7) // quieter than -70 dB
        return p;
    const double rate = 11025;
    const int tauMax = static_cast<int>(rate / kPitchMinHz), tauMin = static_cast<int>(rate / kPitchMaxHz);
    const int w = m - tauMax - 2;
    double d[256], dn[256];
    d[0] = 0;
    dn[0] = 1;
    double run = 0;
    for (int tau = 1; tau <= tauMax + 1; ++tau)
    {
        double s = 0;
        for (int j = 0; j < w; ++j)
        {
            const double v = static_cast<double>(y[j]) - y[j + tau];
            s += v * v;
        }
        d[tau] = s;
        run += s;
        dn[tau] = run > 0 ? s * tau / run : 1;
    }
    int best = -1;
    for (int tau = tauMin; tau <= tauMax; ++tau)
        if (dn[tau] < 0.15)
        {
            while (tau + 1 <= tauMax && dn[tau + 1] < dn[tau])
                ++tau;
            best = tau;
            break;
        }
    if (best < 0)
    {
        best = tauMin;
        for (int tau = tauMin; tau <= tauMax; ++tau)
            if (dn[tau] < dn[best])
                best = tau;
        if (dn[best] > 0.45)
            return p; // no clear pitch
    }
    double t = best;
    if (best > 1 && best < tauMax + 1)
    {
        const double a = dn[best - 1], b = dn[best], c = dn[best + 1];
        const double den = a - 2 * b + c;
        if (den > 0)
            t += 0.5 * (a - c) / den;
    }
    p.hz = rate / t;
    p.confidence = std::max(0.0, std::min(1.0, 1 - dn[best]));
    return p;
}

double midiOf(double hz) { return hz > 0 ? 69 + 12 * dm::log2(hz / 440) : 0; }

std::string noteName(double midi)
{
    if (!(midi > 0))
        return "";
    static const char* names[12] = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"};
    const std::int64_t k = dm::round(midi);
    const int idx = static_cast<int>(((k % 12) + 12) % 12);
    const std::int64_t octave = k / 12 - 1;
    return std::string(names[idx]) + std::to_string(octave);
}

void spectrum(const std::int16_t* x, std::size_t n, std::int64_t centre, int bins, float* out)
{
    const FpDefault fp;
    thread_local std::unique_ptr<RealFft> fft;
    thread_local std::vector<float> win, buf, mag;
    if (!fft)
    {
        fft = std::make_unique<RealFft>(kSpectrumSize);
        win = hann(kSpectrumSize);
        buf.resize(kSpectrumSize);
        mag.resize(kSpectrumSize / 2 + 1);
    }
    const std::int64_t s0 = centre - kSpectrumSize / 2;
    for (int i = 0; i < kSpectrumSize; ++i)
    {
        const std::int64_t j = s0 + i;
        const float v = j >= 0 && j < static_cast<std::int64_t>(n) ? x[j] * (1.0f / 32768.0f) : 0.0f;
        buf[static_cast<std::size_t>(i)] = v * win[static_cast<std::size_t>(i)];
    }
    fft->magnitudes(buf.data(), mag.data());
    const double binHz = 22050.0 / kSpectrumSize, lo = 30, hi = 11025;
    const double ratio = dm::log(hi / lo);
    for (int b = 0; b < bins; ++b)
    {
        const double e0 = lo * dm::exp(ratio * b / bins), e1 = lo * dm::exp(ratio * (b + 1) / bins);
        int k0 = static_cast<int>(std::ceil(e0 / binHz)), k1 = static_cast<int>(std::ceil(e1 / binHz)) - 1;
        float peak = 0;
        if (k1 < k0) // narrower than a bin: read between the two nearest
        {
            const double f = std::sqrt(e0 * e1) / binHz;
            const int k = static_cast<int>(f);
            const float a = mag[static_cast<std::size_t>(std::min(k, kSpectrumSize / 2))];
            const float c = mag[static_cast<std::size_t>(std::min(k + 1, kSpectrumSize / 2))];
            peak = a + (c - a) * static_cast<float>(f - k);
        }
        else
            for (int k = k0; k <= std::min(k1, kSpectrumSize / 2); ++k)
                peak = std::max(peak, mag[static_cast<std::size_t>(k)]);
        const double db = peak > 0 ? 20 * dm::log10(peak / (kSpectrumSize / 4.0)) : -200;
        out[b] = static_cast<float>(std::max(0.0, std::min(1.0, (db + 80) / 80)));
    }
}

} // namespace beat
