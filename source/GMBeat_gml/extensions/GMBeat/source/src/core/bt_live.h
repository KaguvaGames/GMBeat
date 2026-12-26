// GMBeat: live analysis of samples fed as they come (a microphone through GMMicrophone, a synthesised stream, a buffer the game
// plays). Same spectra and lanes as the song analysis, but causal: an onset is known about 35 ms after it, the tempo after a few
// seconds, from the last 6 seconds.
#pragma once

#include "bt_decode.h"
#include "bt_fft.h"
#include "bt_map.h"
#include "bt_pitch.h"

#include <cstdint>
#include <memory>
#include <vector>

namespace beat
{

struct LiveOnset
{
    double time = 0;
    int lane = 0;
    double strength = 0;
};

struct LiveState
{
    double time = 0;          // seconds fed
    double bpm = 0, confidence = 0;
    int beats = 0;            // beats passed since the tempo was found
    double phase = 0;         // 0 on a beat, up to 1 before the next
    int onsets = 0;           // total (lane all)
    int newOnsets = 0, newBeats = 0; // in the last feed
    int newLane[kLanes] = {0, 0, 0, 0};
    double level = 0;         // loudness 0..1 (-60 dB to 0 dB)
    LiveOnset last;
};

class Live
{
public:
    Live(int rate, int channels, int format, int bands, double minBpm, double maxBpm, double sensitivity);
    // bytes of interleaved samples; returns the onsets found in this piece (lane all)
    int feed(const unsigned char* data, std::size_t frames);
    void reset();
    const LiveState& state() const { return st_; }
    double band(int b) const { return b >= 0 && b < bands_ ? bandLevel_[static_cast<std::size_t>(b)] : 0; }
    int bands() const { return bands_; }
    void spectrumNow(int bins, float* out) const;
    Pitch pitchNow() const;
    const std::vector<LiveOnset>& recent() const { return recent_; } // onsets of the last feed (all lanes)

private:
    void frame();
    void tempo();
    int rate_, channels_, format_, bands_;
    double minBpm_, maxBpm_, sens_;
    std::unique_ptr<Resampler> res_;
    std::vector<std::int16_t> pcm_;   // 22050 Hz, the last few seconds
    std::int64_t pcmBase_ = 0;        // sample index of pcm_[0]
    std::int64_t nextFrame_ = 0;      // centre sample of the next frame
    RealFft fft_{1024};
    std::vector<float> win_, buf_, mag_, logPrev_, softPrev_;
    std::vector<int> bandLo_, bandHi_;
    std::vector<double> bandLevel_, bandTop_;
    // per-frame history (the last ~6 s)
    std::vector<double> flux_[kLanes];
    std::vector<double> norm_;        // running scale of each lane
    std::int64_t frames_ = 0;
    double loudTop_ = -200;
    std::vector<double> oss_;         // onset curve for the tempo, one value a frame (last 512)
    double period_ = 0;               // frames
    double lastBeatFrame_ = -1;       // frame of the last predicted beat
    std::int64_t tempoAt_ = 0;
    LiveState st_;
    std::vector<LiveOnset> recent_;
    std::vector<float> mono_;
};

} // namespace beat
