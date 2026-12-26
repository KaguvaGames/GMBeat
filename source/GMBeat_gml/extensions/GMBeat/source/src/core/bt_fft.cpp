#include "bt_fft.h"
#include "bt_math.h"

#include "kiss_fft.h"
#include "_kiss_fft_guts.h"

#include <cstdlib>

namespace beat
{

RealFft::RealFft(int n) : n_(n)
{
    const int m = n / 2;
    cfg_ = kiss_fft_alloc(m, 0, nullptr, nullptr);
    // kissfft fills its twiddles with the C library's cos and sin: put in our own, which are the same on every platform
    for (int i = 0; i < m; ++i)
    {
        double s, c;
        dm::sincos(-2 * dm::kPi * i / m, s, c);
        cfg_->twiddles[i].r = static_cast<float>(c);
        cfg_->twiddles[i].i = static_cast<float>(s);
    }
    z_.resize(static_cast<std::size_t>(m) * 2);
    out_.resize(static_cast<std::size_t>(m) * 2);
    wr_.resize(static_cast<std::size_t>(m) + 1);
    wi_.resize(static_cast<std::size_t>(m) + 1);
    for (int k = 0; k <= m; ++k)
    {
        double s, c;
        dm::sincos(-2 * dm::kPi * k / n, s, c);
        wr_[static_cast<std::size_t>(k)] = static_cast<float>(c);
        wi_[static_cast<std::size_t>(k)] = static_cast<float>(s);
    }
    re_.resize(static_cast<std::size_t>(m) + 1);
    im_.resize(static_cast<std::size_t>(m) + 1);
}

RealFft::~RealFft() { kiss_fft_free(cfg_); }

// Two real samples in one complex one, an n / 2 transform, then the halves apart:
// X[k] = (Z[k] + conj Z[m-k]) / 2 + W^k (Z[k] - conj Z[m-k]) / 2i
void RealFft::forward(const float* in, float* re, float* im)
{
    const int m = n_ / 2;
    for (int i = 0; i < n_; ++i)
        z_[static_cast<std::size_t>(i)] = in[i];
    kiss_fft(cfg_, reinterpret_cast<const kiss_fft_cpx*>(z_.data()), reinterpret_cast<kiss_fft_cpx*>(out_.data()));
    const float* Z = out_.data();
    for (int k = 0; k <= m; ++k)
    {
        const int a = k == m ? 0 : k, b = k == 0 ? 0 : m - k;
        const float zr = Z[2 * a], zi = Z[2 * a + 1];
        const float cr = Z[2 * b], ci = -Z[2 * b + 1]; // conj Z[m-k]
        const float er = (zr + cr) * 0.5f, ei = (zi + ci) * 0.5f;
        // (Z - conj) / 2i = (dr + i di) / 2i = (di - i dr) / 2
        const float dr = zr - cr, di = zi - ci;
        const float or_ = di * 0.5f, oi = -dr * 0.5f;
        const float w_r = wr_[static_cast<std::size_t>(k)], w_i = wi_[static_cast<std::size_t>(k)];
        const float pr = w_r * or_, pr2 = w_i * oi, pi1 = w_r * oi, pi2 = w_i * or_;
        re[k] = er + (pr - pr2);
        im[k] = ei + (pi1 + pi2);
    }
}

void RealFft::magnitudes(const float* in, float* mag)
{
    forward(in, re_.data(), im_.data());
    for (int k = 0; k <= n_ / 2; ++k)
    {
        const float a = re_[static_cast<std::size_t>(k)] * re_[static_cast<std::size_t>(k)];
        const float b = im_[static_cast<std::size_t>(k)] * im_[static_cast<std::size_t>(k)];
        mag[k] = std::sqrt(a + b);
    }
}

void RealFft::powers(const float* in, float* pow)
{
    forward(in, re_.data(), im_.data());
    for (int k = 0; k <= n_ / 2; ++k)
    {
        const float a = re_[static_cast<std::size_t>(k)] * re_[static_cast<std::size_t>(k)];
        const float b = im_[static_cast<std::size_t>(k)] * im_[static_cast<std::size_t>(k)];
        pow[k] = a + b;
    }
}

std::vector<float> hann(int n)
{
    std::vector<float> w(static_cast<std::size_t>(n));
    for (int i = 0; i < n; ++i)
        w[static_cast<std::size_t>(i)] = static_cast<float>(0.5 - 0.5 * dm::cos(2 * dm::kPi * i / n));
    return w;
}

} // namespace beat
