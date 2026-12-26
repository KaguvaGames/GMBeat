#if defined(_WIN32) && !defined(NOMINMAX)
#define NOMINMAX // miniaudio includes windows.h
#endif
#include "bt_decode.h"
#include "bt_fpenv.h"
#include "bt_math.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>

// ---- miniaudio and stb_vorbis, compiled here with none of their names visible outside ------------------------------------
// No SIMD: SSE and NEON can round differently. Only the decoders: no devices, no threads, no encoders.
#define MA_API static
#define MA_NO_DEVICE_IO
#define MA_NO_THREADING
#define MA_NO_ENCODING
#define MA_NO_RESOURCE_MANAGER
#define MA_NO_NODE_GRAPH
#define MA_NO_ENGINE
#define MA_NO_GENERATION
#define MA_NO_SSE2
#define MA_NO_AVX2
#define MA_NO_NEON
#define MA_DR_MP3_NO_SIMD
#define MA_NO_RUNTIME_LINKING

#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wunused-variable"
#pragma GCC diagnostic ignored "-Wunused-but-set-variable"
#pragma GCC diagnostic ignored "-Wsign-compare"
#pragma GCC diagnostic ignored "-Wimplicit-fallthrough"
#pragma GCC diagnostic ignored "-Wmissing-field-initializers"
#pragma GCC diagnostic ignored "-Wshadow"
#pragma GCC diagnostic ignored "-Wcast-qual"
#pragma GCC diagnostic ignored "-Wdouble-promotion"
#pragma GCC diagnostic ignored "-Wconversion"
#pragma GCC diagnostic ignored "-Wsign-conversion"
#pragma GCC diagnostic ignored "-Wold-style-cast"
#pragma GCC diagnostic ignored "-Wpedantic"
#pragma GCC diagnostic ignored "-Wcomma"
#pragma GCC diagnostic ignored "-Wextra-semi-stmt"
#pragma GCC diagnostic ignored "-Wzero-as-null-pointer-constant"
#pragma GCC diagnostic ignored "-Wunknown-warning-option"
#elif defined(_MSC_VER)
#pragma warning(push, 0)
#pragma warning(disable : 4244 4245 4456 4457 4701 4703 4100 4189 4127 4505 4267 4996)
#endif

// stb_vorbis builds its tables with sin, cos, exp, log and pow: give it ours (these names only, from here to the end of the file)
// stb_vorbis falls back to a float pi when the C library has no M_PI (MSVC without _USE_MATH_DEFINES): its tables then differ from
// every other platform's. The same double everywhere
#undef M_PI
#define M_PI 3.14159265358979323846
#define STB_VORBIS_NO_INTEGER_CONVERSION
#define STB_VORBIS_HEADER_ONLY
#include "stb_vorbis.c"
#define MINIAUDIO_IMPLEMENTATION
#include "miniaudio.h"
#undef STB_VORBIS_HEADER_ONLY
namespace bt_vorbis_math
{
inline double sin(double x) { return beat::dm::sin(x); }
inline double cos(double x) { return beat::dm::cos(x); }
inline double exp(double x) { return beat::dm::exp(x); }
inline double log(double x) { return beat::dm::log(x); }
inline double pow(double x, double y) { return beat::dm::pow(x, y); }
inline double atan(double x) { return beat::dm::atan(x); }
// The C library's qsort may order equal keys in any way, and differently from one library to the next: a stable sort of ours
inline void qsort(void* base, std::size_t n, std::size_t size, int (*cmp)(const void*, const void*))
{
    unsigned char* b = static_cast<unsigned char*>(base);
    std::vector<std::size_t> order(n);
    for (std::size_t i = 0; i < n; ++i)
        order[i] = i;
    std::stable_sort(order.begin(), order.end(), [&](std::size_t x, std::size_t y) { return cmp(b + x * size, b + y * size) < 0; });
    std::vector<unsigned char> sorted(n * size);
    for (std::size_t i = 0; i < n; ++i)
        std::memcpy(sorted.data() + i * size, b + order[i] * size, size);
    if (n)
        std::memcpy(b, sorted.data(), n * size);
}
} // namespace bt_vorbis_math
#define sin(x) bt_vorbis_math::sin(x)
#define cos(x) bt_vorbis_math::cos(x)
#define exp(x) bt_vorbis_math::exp(x)
#define log(x) bt_vorbis_math::log(x)
#define pow(x, y) bt_vorbis_math::pow(x, y)
#define atan(x) bt_vorbis_math::atan(x)
#define qsort(b, n, s, c) bt_vorbis_math::qsort(b, n, s, c)
#include "stb_vorbis.c"
#undef sin
#undef cos
#undef exp
#undef log
#undef pow
#undef atan

#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#elif defined(_MSC_VER)
#pragma warning(pop)
#endif

namespace beat
{

// ---------------------------------------------------------------------------------------------------------------- resampler

Resampler::Resampler(int inRate) : in_(inRate), same_(inRate == kRate)
{
    const double scale = std::min(1.0, static_cast<double>(kRate) / inRate);
    const double fc = 0.92 * scale; // passband, as a share of the input's Nyquist frequency
    half_ = static_cast<int>(std::ceil(16 / scale));
    step_ = fc;
    table_.resize(static_cast<std::size_t>(half_ * phases_ + 2));
    for (std::size_t j = 0; j < table_.size(); ++j)
    {
        const double t = static_cast<double>(j) / phases_;
        const double u = t / half_;
        if (u >= 1)
        {
            table_[j] = 0;
            continue;
        }
        const double x = fc * t;
        const double sinc = x == 0 ? 1.0 : dm::sin(dm::kPi * x) / (dm::kPi * x);
        const double w = 0.42 + 0.5 * dm::cos(dm::kPi * u) + 0.08 * dm::cos(2 * dm::kPi * u);
        table_[j] = fc * sinc * w;
    }
}

std::int16_t Resampler::quantise(double v)
{
    const double s = v * 32768.0;
    std::int64_t q = dm::round(s);
    if (q > 32767)
        q = 32767;
    if (q < -32768)
        q = -32768;
    return static_cast<std::int16_t>(q);
}

void Resampler::push(const float* x, std::size_t n, std::vector<std::int16_t>& out)
{
    if (same_)
    {
        for (std::size_t i = 0; i < n; ++i)
            out.push_back(quantise(x[i]));
        total_ += static_cast<std::int64_t>(n);
        return;
    }
    buf_.insert(buf_.end(), x, x + n);
    total_ += static_cast<std::int64_t>(n);
    run(out, false);
}

void Resampler::finish(std::vector<std::int16_t>& out)
{
    if (!same_)
        run(out, true);
}

void Resampler::run(std::vector<std::int16_t>& out, bool all)
{
    // outputs whose position lies inside the input: ceil(total * kRate / in)
    const std::int64_t last = (total_ * kRate + in_ - 1) / in_;
    while (next_ < last)
    {
        const std::int64_t num = next_ * in_;
        const std::int64_t i0 = num / kRate;
        if (!all && i0 + half_ >= total_)
            break;
        const double frac = static_cast<double>(num - i0 * kRate) / kRate;
        double sum = 0;
        for (std::int64_t j = i0 - half_ + 1; j <= i0 + half_; ++j)
        {
            if (j < 0 || j >= total_)
                continue;
            double t = static_cast<double>(j - i0) - frac;
            if (t < 0)
                t = -t;
            const double p = t * phases_;
            const std::int64_t k = static_cast<std::int64_t>(std::floor(p));
            if (k + 1 >= static_cast<std::int64_t>(table_.size()))
                continue;
            const double f = p - static_cast<double>(k);
            const double h = table_[static_cast<std::size_t>(k)] + (table_[static_cast<std::size_t>(k + 1)] - table_[static_cast<std::size_t>(k)]) * f;
            sum += static_cast<double>(buf_[static_cast<std::size_t>(j - base_)]) * h;
        }
        out.push_back(quantise(sum));
        ++next_;
    }
    // keep only what the next output still needs
    const std::int64_t need = (next_ * in_) / kRate - half_ + 1;
    if (need > base_)
    {
        const std::int64_t drop = std::min<std::int64_t>(need - base_, static_cast<std::int64_t>(buf_.size()));
        buf_.erase(buf_.begin(), buf_.begin() + drop);
        base_ += drop;
    }
}

// ---------------------------------------------------------------------------------------------------------------- decoder

struct Decoder::Impl
{
    std::vector<unsigned char> data;
    ma_decoder dec{};
    bool open = false;
    std::uint64_t length = 0, done = 0;
    std::vector<float> chunk;
    stb_vorbis* vorbis = nullptr; // OGG: stb_vorbis straight on the whole file, not through miniaudio's streaming wrapper
    ~Impl()
    {
        if (open)
            ma_decoder_uninit(&dec);
        if (vorbis)
            stb_vorbis_close(vorbis);
    }
};

Decoder::Decoder() = default;
Decoder::~Decoder() = default;

std::string Decoder::openFile(std::vector<unsigned char> data)
{
    const FpDefault fp;
    impl_ = std::make_unique<Impl>();
    impl_->data = std::move(data);
    if (impl_->data.size() < 4)
        return "the file is empty or too short";
    ma_uint32 ch = 0, sr = 0;
    if (std::memcmp(impl_->data.data(), "OggS", 4) == 0)
    {
        int err = 0;
        impl_->vorbis = stb_vorbis_open_memory(impl_->data.data(), static_cast<int>(impl_->data.size()), &err, nullptr);
        if (!impl_->vorbis)
            return "not an OGG Vorbis file GMBeat can read";
        const stb_vorbis_info vi = stb_vorbis_get_info(impl_->vorbis);
        ch = static_cast<ma_uint32>(vi.channels);
        sr = vi.sample_rate;
        impl_->length = stb_vorbis_stream_length_in_samples(impl_->vorbis);
    }
    else
    {
        ma_decoder_config cfg = ma_decoder_config_init(ma_format_f32, 0, 0);
        if (ma_decoder_init_memory(impl_->data.data(), impl_->data.size(), &cfg, &impl_->dec) != MA_SUCCESS)
            return "not a sound file GMBeat can read (WAV, FLAC, MP3, OGG Vorbis)";
        impl_->open = true;
        ma_format f;
        ma_decoder_get_data_format(&impl_->dec, &f, &ch, &sr, nullptr, 0);
    }
    if (ch < 1 || ch > 32 || sr < 4000 || sr > 384000)
        return "the file has a channel count or rate GMBeat doesn't take";
    channels_ = static_cast<int>(ch);
    rate_ = static_cast<int>(sr);
    ma_uint64 len = 0;
    if (impl_->open && ma_decoder_get_length_in_pcm_frames(&impl_->dec, &len) == MA_SUCCESS)
        impl_->length = len;
    // which decoder: by the first bytes
    const unsigned char* b = impl_->data.data();
    kind_ = std::memcmp(b, "RIFF", 4) == 0 || std::memcmp(b, "RIFX", 4) == 0 ? "wav"
          : std::memcmp(b, "fLaC", 4) == 0                                    ? "flac"
          : std::memcmp(b, "OggS", 4) == 0                                    ? "ogg"
                                                                              : "mp3";
    res_ = std::make_unique<Resampler>(rate_);
    return "";
}

std::string Decoder::openPcm(std::vector<unsigned char> data, int rate, int channels, int format)
{
    const FpDefault fp;
    if (rate < 4000 || rate > 384000)
        return "rate goes from 4000 to 384000";
    if (channels < 1 || channels > 32)
        return "channels go from 1 to 32";
    if (format != 0 && format != 1)
        return "format: a BeatFormat";
    pcm_mode_ = true;
    pcm_ = std::move(data);
    rate_ = rate;
    channels_ = channels;
    format_ = format;
    pcmFrames_ = pcm_.size() / static_cast<std::size_t>((format == 0 ? 2 : 4) * channels);
    kind_ = "pcm";
    res_ = std::make_unique<Resampler>(rate_);
    return "";
}

bool Decoder::step(int frames, std::vector<std::int16_t>& out)
{
    if (done_)
        return false;
    const std::size_t ch = static_cast<std::size_t>(channels_);
    std::size_t got = 0;
    if (pcm_mode_)
    {
        const std::uint64_t n = std::min<std::uint64_t>(static_cast<std::uint64_t>(frames), pcmFrames_ - pcmDone_);
        got = static_cast<std::size_t>(n);
        mono_.resize(got);
        const std::size_t size = format_ == 0 ? 2 : 4;
        const unsigned char* p = pcm_.data() + static_cast<std::size_t>(pcmDone_) * ch * size;
        for (std::size_t i = 0; i < got; ++i)
        {
            float s = 0;
            for (std::size_t c = 0; c < ch; ++c)
            {
                if (format_ == 0)
                {
                    std::int16_t v;
                    std::memcpy(&v, p + (i * ch + c) * 2, 2);
                    s += static_cast<float>(v) * (1.0f / 32768.0f);
                }
                else
                {
                    float v;
                    std::memcpy(&v, p + (i * ch + c) * 4, 4);
                    if (!(v == v)) // NaN
                        v = 0;
                    s += v;
                }
            }
            mono_[i] = ch == 1 ? s : s / static_cast<float>(ch);
        }
        pcmDone_ += n;
    }
    else
    {
        impl_->chunk.resize(static_cast<std::size_t>(frames) * ch);
        ma_uint64 read = 0;
        ma_result r = MA_SUCCESS;
        if (impl_->vorbis)
        {
            while (read < static_cast<ma_uint64>(frames))
            {
                const int n = stb_vorbis_get_samples_float_interleaved(impl_->vorbis, static_cast<int>(ch), impl_->chunk.data() + read * ch,
                                                                       static_cast<int>((static_cast<ma_uint64>(frames) - read) * ch));
                if (n <= 0)
                {
                    r = MA_AT_END;
                    break;
                }
                read += static_cast<ma_uint64>(n);
            }
        }
        else
            r = ma_decoder_read_pcm_frames(&impl_->dec, impl_->chunk.data(), static_cast<ma_uint64>(frames), &read);
        got = static_cast<std::size_t>(read);
        if (r != MA_SUCCESS && r != MA_AT_END && got == 0 && impl_->done == 0)
        {
            error_ = "the file could not be decoded";
            done_ = true;
            return false;
        }
        mono_.resize(got);
        for (std::size_t i = 0; i < got; ++i)
        {
            float s = 0;
            for (std::size_t c = 0; c < ch; ++c)
            {
                float v = impl_->chunk[i * ch + c];
                if (!(v == v))
                    v = 0;
                s += v;
            }
            mono_[i] = ch == 1 ? s : s / static_cast<float>(ch);
        }
        impl_->done += read;
    }
    if (got > 0)
        res_->push(mono_.data(), got, out);
    if (got < static_cast<std::size_t>(frames))
    {
        res_->finish(out);
        done_ = true;
        if (out.empty() && error_.empty())
            error_ = "the file has no sound in it";
        return false;
    }
    return true;
}

double Decoder::progress() const
{
    if (done_)
        return 1;
    if (pcm_mode_)
        return pcmFrames_ ? static_cast<double>(pcmDone_) / static_cast<double>(pcmFrames_) : 1;
    if (impl_ && impl_->length)
        return std::min(1.0, static_cast<double>(impl_->done) / static_cast<double>(impl_->length));
    return 0;
}

} // namespace beat
