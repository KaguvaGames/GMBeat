// GMBeat: from a sound file (WAV, FLAC, MP3, OGG Vorbis) or raw samples to the analysis signal: one channel, 22050 Hz, 16 bits.
// Decoders: miniaudio (dr_wav, dr_flac, dr_mp3) and stb_vorbis, without SIMD and with bt_math for their tables, so the same file
// gives the same samples on every platform. The resampler is ours (bt_math), for the same reason.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace beat
{

constexpr int kRate = 22050; // every analysis runs at this rate

// One channel at any rate in, kRate out, in pieces: the result does not depend on how the input is cut
class Resampler
{
public:
    explicit Resampler(int inRate);
    void push(const float* x, std::size_t n, std::vector<std::int16_t>& out);
    void finish(std::vector<std::int16_t>& out); // the last samples (as if silence followed)

private:
    void run(std::vector<std::int16_t>& out, bool all);
    static std::int16_t quantise(double v);
    int in_;
    bool same_;
    int half_;              // kernel half width, input samples
    int phases_ = 512;      // table points per input sample
    double step_;           // kernel units per input sample (cutoff scaling)
    std::vector<double> table_;
    std::vector<float> buf_;
    std::int64_t base_ = 0;  // input index of buf_[0]
    std::int64_t next_ = 0;  // next output index
    std::int64_t total_ = 0; // input samples so far
};

// The sound of a file, piece by piece
class Decoder
{
public:
    Decoder();
    ~Decoder();
    Decoder(const Decoder&) = delete;
    Decoder& operator=(const Decoder&) = delete;

    // An encoded file in memory (taken over). Returns "" or why it can't be read
    std::string openFile(std::vector<unsigned char> data);
    // Raw samples: format 0 = 16-bit signed, 1 = 32-bit float; interleaved channels
    std::string openPcm(std::vector<unsigned char> data, int rate, int channels, int format);

    // Decodes about `frames` more input frames. Returns false at the end (or on an error: error() then says it)
    bool step(int frames, std::vector<std::int16_t>& out);
    const std::string& error() const { return error_; }
    double progress() const;  // 0..1, about
    int sourceRate() const { return rate_; }
    int sourceChannels() const { return channels_; }
    const char* kind() const { return kind_; }

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
    std::unique_ptr<Resampler> res_;
    int rate_ = 0, channels_ = 0, format_ = 0;
    std::uint64_t pcmFrames_ = 0, pcmDone_ = 0;
    std::vector<unsigned char> pcm_;
    std::vector<float> mono_;
    std::string error_;
    const char* kind_ = "";
    bool pcm_mode_ = false, done_ = false;
};

} // namespace beat
