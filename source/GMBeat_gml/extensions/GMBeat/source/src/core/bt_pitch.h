// GMBeat: one voice's or instrument's pitch (YIN, de Cheveigne and Kawahara 2002) and spectra for visualisers.
#pragma once

#include "bt_map.h"

#include <cstdint>
#include <string>
#include <vector>

namespace beat
{

constexpr double kPitchMinHz = 60, kPitchMaxHz = 1100;

// x: samples at 22050 Hz around the moment (at least kPitchSpan of them; the middle ones are used)
constexpr int kPitchSpan = 1536;
Pitch yin(const std::int16_t* x, std::size_t n);

// midi note number (69 = A4 = 440 Hz), name ("A4"), cents from it
double midiOf(double hz);
std::string noteName(double midi);

// Spectrum around sample `centre` of 22050 Hz samples, `bins` bands spaced by octaves from 30 Hz to 11 kHz, each 0..1
// (0 = -80 dB or less, 1 = a full-scale sine). Window 2048 samples (93 ms)
constexpr int kSpectrumSize = 2048;
void spectrum(const std::int16_t* x, std::size_t n, std::int64_t centre, int bins, float* out);

} // namespace beat
