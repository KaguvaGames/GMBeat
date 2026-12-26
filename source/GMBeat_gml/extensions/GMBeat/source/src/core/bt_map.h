// GMBeat: a beat map, what the analysis of one song found. Times are whole milliseconds, strengths whole thousandths: a map
// read back from its JSON is the same map, and the same file gives the same map on every platform.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace beat
{

enum Lane { kLow = 0, kMid = 1, kHigh = 2, kAll = 3, kLanes = 4 };

struct Onset
{
    std::int32_t ms = 0;
    std::int32_t strength = 0; // 0..1000
};

struct Pitch
{
    double hz = 0, confidence = 0;
};

struct Map
{
    // ---- in the JSON
    std::int32_t durationMs = 0;
    std::int32_t bpmMilli = 0;     // beats a minute x 1000, of the grid. 0 = no beat found
    std::int32_t confidence = 0;   // 0..1000
    std::int32_t gridFit = 0;      // 0..1000: tracked beats that lie on the grid
    std::int32_t periodUs = 0;     // grid: microseconds a beat
    std::int32_t offsetUs = 0;     // grid: time of its beat 0 (the first tracked beat), microseconds
    std::int32_t downbeat = 0;     // index of the first beat that starts a bar (0..3, 4/4 assumed)
    std::int32_t barConfidence = 0;
    std::vector<std::int32_t> beats; // tracked beats, ms: they follow small changes of tempo
    std::vector<Onset> onsets[kLanes];
    std::string kind;              // wav flac mp3 ogg pcm json
    std::int32_t sourceRate = 0, sourceChannels = 0;
    std::uint32_t pcmHash = 0;     // FNV-1a of the 22050 Hz samples (compare platforms)
    // levels for visualisers: frames x bands, 0..255, one frame every levelHop samples (optional in the JSON)
    std::int32_t bands = 0;
    std::int32_t levelHop = 0; // samples at 22050 Hz between frames
    double levelRate() const { return levelHop ? 22050.0 / levelHop : 0; }
    std::vector<std::uint8_t> levels, loudness;
    // pitch track (BeatOptions.pitch), one value every pitchHop samples; hz 0 = none
    std::int32_t pitchHop = 0;
    double pitchRate() const { return pitchHop ? 22050.0 / pitchHop : 0; }
    std::vector<float> pitchHz;
    std::vector<std::uint8_t> pitchConf;

    // ---- not in the JSON
    std::vector<std::int16_t> pcm; // 22050 Hz, kept for spectra and pitch (BeatOptions.keep_audio)

    std::string json(bool withLevels) const;
    std::string hash() const;             // 16 hex digits: FNV-1a 64 of json(false)
    static bool fromJson(const std::string& text, Map& out, std::string& why);

    // queries
    int beatAt(double t) const;           // last beat at or before t, -1 before the first
    double bpmAt(int beat) const;         // from the beats around it
    int onsetNext(int lane, double t) const;
    double level(double t) const;         // 0..1
    double band(double t, int b) const;   // 0..1
    Pitch pitchAt(double t) const;
};

std::uint32_t fnv32(const std::int16_t* x, std::size_t n);

} // namespace beat
