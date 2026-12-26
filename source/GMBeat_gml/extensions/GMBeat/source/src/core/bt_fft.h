// GMBeat: Fourier transforms on kissfft (BSD-3), with twiddle factors from bt_math.h so every platform gets the same bits.
#pragma once

#include <vector>

struct kiss_fft_state;

namespace beat
{

// Real input of n samples (n even) -> n / 2 + 1 complex bins
class RealFft
{
public:
    explicit RealFft(int n);
    ~RealFft();
    RealFft(const RealFft&) = delete;
    RealFft& operator=(const RealFft&) = delete;

    int size() const { return n_; }
    void forward(const float* in, float* re, float* im);
    // |X[k]| for k = 0 .. n / 2
    void magnitudes(const float* in, float* mag);
    // |X[k]|^2
    void powers(const float* in, float* pow);

private:
    int n_;
    kiss_fft_state* cfg_ = nullptr;
    std::vector<float> z_, out_, wr_, wi_, re_, im_;
};

// A Hann window of n points (periodic), from bt_math
std::vector<float> hann(int n);

} // namespace beat
