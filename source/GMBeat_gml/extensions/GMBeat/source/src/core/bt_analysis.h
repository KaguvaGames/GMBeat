// GMBeat: the analysis of a whole song, in steps (a thread runs them; in a browser a little in each frame).
//
// 1. Decode and resample to 22050 Hz mono (bt_decode).
// 2. Short-time spectra: 1024 samples (46 ms) every 256 (11.6 ms), Hann window, log magnitudes.
// 3. Onsets: spectral flux in four lanes (low < 150 Hz, mid 170 Hz - 2.6 kHz, high > 4 kHz, all), peaks over a moving
//    threshold, each placed to 3 ms on the energy of its band.
// 4. Tempo: autocorrelation of the onset curve with a preference around 120 BPM (inside the asked range).
// 5. Beats: dynamic programming (Ellis 2007), then a straight grid (BPM and offset) fitted to them.
// 6. Levels for visualisers and, if asked, a pitch track.
#pragma once

#include "bt_decode.h"
#include "bt_map.h"

#include <atomic>
#include <memory>
#include <string>
#include <vector>

namespace beat
{

struct Options
{
    double minBpm = 70, maxBpm = 180;
    bool keepAudio = true, pitch = false;
    int bands = 16;
    double sensitivity = 1;
};

constexpr int kFrame = 1024, kHop = 256;

// The onset curve of one lane and what peak picking makes of it. Shared with the live analyser
struct Lanes
{
    static void bins(int lane, int& k0, int& k1);
};

class Analyzer
{
public:
    Analyzer(std::unique_ptr<Decoder> decoder, const Options& o);
    ~Analyzer();
    // Works for about `ms` milliseconds (or a fixed amount, if ms <= 0). Returns false when finished
    bool step(double ms);
    double progress() const { return progress_; }
    bool failed() const { return !error_.empty(); }
    const std::string& error() const { return error_; }
    std::unique_ptr<Map> take() { return std::move(map_); }

    // For tests: the internal curves
    const std::vector<float>& flux(int lane) const { return flux_[lane]; }

private:
    void frames(int count);
    void finish();
    void pickOnsets(int lane);
    void tempoAndBeats();
    void levelsDone();
    void pitchTrack();

    std::unique_ptr<Decoder> dec_;
    Options opt_;
    std::unique_ptr<Map> map_;
    std::vector<std::int16_t> pcm_;
    std::string error_;
    double progress_ = 0;
    int stage_ = 0;
    std::size_t frame_ = 0, framesTotal_ = 0;
    struct Work;
    std::unique_ptr<Work> w_;
    std::vector<float> flux_[kLanes];
};

} // namespace beat
