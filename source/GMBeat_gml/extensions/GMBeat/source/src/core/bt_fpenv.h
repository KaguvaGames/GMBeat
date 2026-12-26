// GMBeat: the processor's default way of computing with floats, for as long as an object of FpDefault lives.
// A host program can switch on "flush to zero" (tiny numbers become 0) or another rounding; then the same file would give another
// beat map. Every analysis step and every live feed runs inside one, and the previous mode comes back after it.
#pragma once

#if defined(__x86_64__) || defined(_M_X64) || defined(__i386__) || defined(_M_IX86)
#include <xmmintrin.h>
#define BT_FP_X86 1
#elif (defined(__aarch64__) || defined(_M_ARM64)) && !defined(_MSC_VER)
#define BT_FP_ARM64 1
#endif

namespace beat
{

class FpDefault
{
public:
    FpDefault()
    {
#if defined(BT_FP_X86)
        saved_ = _mm_getcsr();
        _mm_setcsr((saved_ & ~0xE040u) | 0x1F80u); // round to nearest, no flush to zero, no denormals-are-zero, exceptions masked
#elif defined(BT_FP_ARM64)
        unsigned long long v;
        __asm__ __volatile__("mrs %0, fpcr" : "=r"(v));
        saved_ = v;
        v &= ~((1ull << 24) | (1ull << 19) | (3ull << 22)); // FZ, FZ16 off, round to nearest
        __asm__ __volatile__("msr fpcr, %0" : : "r"(v));
#endif
    }
    ~FpDefault()
    {
#if defined(BT_FP_X86)
        _mm_setcsr(static_cast<unsigned int>(saved_));
#elif defined(BT_FP_ARM64)
        __asm__ __volatile__("msr fpcr, %0" : : "r"(saved_));
#endif
    }
    FpDefault(const FpDefault&) = delete;
    FpDefault& operator=(const FpDefault&) = delete;

private:
#if defined(BT_FP_X86) || defined(BT_FP_ARM64)
    unsigned long long saved_ = 0;
#endif
};

} // namespace beat
