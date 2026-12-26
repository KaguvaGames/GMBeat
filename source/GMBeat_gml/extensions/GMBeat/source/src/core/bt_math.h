// GMBeat: maths that gives the same bits on every platform.
//
// The C libraries of Windows, Apple, Android, Linux and the browser each have their own sin, cos, exp and log, and they may differ
// in the last bit. A beat map must not depend on that, so everything GMBeat computes goes through these functions: only +, -, *,
// /, sqrt, floor, frexp and ldexp, which IEEE 754 defines exactly. Build with -ffp-contract=off (no fused multiply-add) and without
// fast-math (CMakeLists does).
#pragma once

#include <cmath>
#include <cstdint>

namespace beat
{
namespace dm
{

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 6.28318530717958647692;
constexpr double kLn2 = 0.69314718055994530942;

// pi/2 split in two parts, so x - k * pi/2 loses nothing for the sizes GMBeat uses
constexpr double kHalfPiHi = 1.57079632673412561417;
constexpr double kHalfPiLo = 6.07710050650619224932e-11;

inline double sinPoly(double r) // |r| <= pi/4
{
    const double r2 = r * r;
    return r + r * r2 * (-1.0 / 6 + r2 * (1.0 / 120 + r2 * (-1.0 / 5040 + r2 * (1.0 / 362880 + r2 * (-1.0 / 39916800 + r2 * (1.0 / 6227020800.0 + r2 * (-1.0 / 1307674368000.0)))))));
}
inline double cosPoly(double r)
{
    const double r2 = r * r;
    return 1 + r2 * (-0.5 + r2 * (1.0 / 24 + r2 * (-1.0 / 720 + r2 * (1.0 / 40320 + r2 * (-1.0 / 3628800 + r2 * (1.0 / 479001600.0 + r2 * (-1.0 / 87178291200.0)))))));
}

// sin and cos at once: quadrant from floor(), then a polynomial on [-pi/4, pi/4]
inline void sincos(double x, double& s, double& c)
{
    const double q = std::floor(x / (kPi / 2) + 0.5);
    const double r = (x - q * kHalfPiHi) - q * kHalfPiLo;
    const double ps = sinPoly(r), pc = cosPoly(r);
    double qm = q - 4 * std::floor(q / 4); // 0..3
    switch (static_cast<int>(qm))
    {
    case 0: s = ps; c = pc; break;
    case 1: s = pc; c = -ps; break;
    case 2: s = -ps; c = -pc; break;
    default: s = -pc; c = ps; break;
    }
}
inline double sin(double x)
{
    double s, c;
    sincos(x, s, c);
    return s;
}
inline double cos(double x)
{
    double s, c;
    sincos(x, s, c);
    return c;
}

inline double exp(double x)
{
    if (x > 700)
        return HUGE_VAL;
    if (x < -700)
        return 0;
    const double k = std::floor(x / kLn2 + 0.5);
    const double r = x - k * kLn2; // |r| <= 0.35
    double t = 1, sum = 1;
    for (int i = 1; i <= 18; ++i)
    {
        t = t * r / i;
        sum += t;
    }
    return std::ldexp(sum, static_cast<int>(k));
}

inline double log(double x)
{
    if (!(x > 0))
        return x == 0 ? -HUGE_VAL : NAN;
    if (x == HUGE_VAL)
        return x;
    int e;
    double m = std::frexp(x, &e); // [0.5, 1)
    if (m < 0.70710678118654752440)
    {
        m *= 2;
        --e;
    }
    const double f = (m - 1) / (m + 1), f2 = f * f;
    double t = f, sum = 0;
    for (int i = 1; i <= 27; i += 2)
    {
        sum += t / i;
        t *= f2;
    }
    return 2 * sum + e * kLn2;
}
inline double log2(double x) { return log(x) * 1.44269504088896340736; }
inline double log10(double x) { return log(x) * 0.43429448190325182765; }

// x^y. Whole y (small) by multiplying, which is exact for whole x: stb_vorbis compares such powers with whole numbers
inline double pow(double x, double y)
{
    if (y == std::floor(y) && y >= -64 && y <= 64)
    {
        long n = static_cast<long>(y < 0 ? -y : y);
        double r = 1, b = x;
        while (n)
        {
            if (n & 1)
                r *= b;
            b *= b;
            n >>= 1;
        }
        return y < 0 ? 1 / r : r;
    }
    if (x == 0)
        return 0;
    return exp(y * log(x));
}

inline double atan(double x) // not used by the analysis, only by stb_vorbis' table setup (never in fact)
{
    // atan(x) = 2 atan(x / (1 + sqrt(1 + x^2))) twice, then a series
    double y = x / (1 + std::sqrt(1 + x * x));
    y = y / (1 + std::sqrt(1 + y * y));
    const double y2 = y * y;
    double t = y, sum = 0;
    for (int i = 1; i <= 41; i += 2)
    {
        sum += t / i;
        t *= -y2;
    }
    return 4 * sum;
}

// A quick log for the hot loop (single precision: about 1e-7 off, the same everywhere)
inline float logf(float x)
{
    if (!(x > 0))
        return -1e30f;
    int e;
    float m = std::frexp(x, &e);
    if (m < 0.70710678f)
    {
        m *= 2;
        --e;
    }
    const float f = (m - 1) / (m + 1), f2 = f * f;
    const float s = f * (2.0f + f2 * (2.0f / 3 + f2 * (2.0f / 5 + f2 * (2.0f / 7 + f2 * (2.0f / 9 + f2 * (2.0f / 11))))));
    return s + static_cast<float>(e) * 0.69314718f;
}

// Rounds half away from zero, as a whole number
inline std::int64_t round(double x) { return static_cast<std::int64_t>(x < 0 ? -std::floor(-x + 0.5) : std::floor(x + 0.5)); }

} // namespace dm
} // namespace beat
