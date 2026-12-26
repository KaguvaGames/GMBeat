# GMBeat API

Every function, struct and enum of GMBeat. The source of truth is
[spec.gmidl](../source/GMBeat_gml/extensions/GMBeat/source/spec.gmidl); the GML helpers are in
[GMBeat_Tools](../source/GMBeat_gml/scripts/GMBeat_Tools/GMBeat_Tools.gml).

- Times are seconds. Strengths, levels and confidences go from 0 to 1.
- Functions that can fail return a `BeatError` (`Ok` = 0). Functions that make something return its number (above 0), or a
  `BeatError` (below 0). `beat_last_error()` says why the last call failed.
- Results arrive through callbacks, which run on the game's own thread, by themselves. There is nothing to
  poll.
- Option structs are constructors: pass `new BeatOptions()` or the helper `beat_options({ ... })`, not a plain struct.

## Enums

| Enum | Values |
|---|---|
| `BeatError` | `Ok` 0, `NoHandle` -1 (no such map, job or live analyser), `InvalidArgument` -2, `Failed` -3 (the file could not be read), `NoAudio` -4 (the map kept no samples), `Cancelled` -5 |
| `BeatFormat` | `Int16` 0 (`buffer_s16`), `Float32` 1 (`buffer_f32`) |
| `BeatLane` | `Low` 0 (40-130 Hz: kick, bass), `Mid` 1 (170 Hz-2.6 kHz: snare, claps, voice, chords), `High` 2 (above 4 kHz: hats, cymbals), `All` 3 (everything: the notes of a rhythm game) |
| `BeatLiveEventType` | `Onset` 0, `Beat` 1 |

## Analysing a song

### `beat_analyse_buffer(buffer, [offset], [size], [options], [callback])` → job or BeatError

A whole sound file in a buffer (from `buffer_load`): WAV, FLAC, MP3 or OGG Vorbis. `offset` and `size` are in bytes (default: the
whole buffer). The bytes are copied at once, so the buffer can be deleted right after the call. The analysis runs on a background
thread (on HTML5, in small steps between frames). `callback(BeatResult)` comes once, with the map's number.

### `beat_analyse_pcm(buffer, offset, frames, rate, channels, format, [options], [callback])` → job or BeatError

Samples the game already has: `frames` frames of interleaved channels, starting at byte `offset`. `format` is a `BeatFormat`.

### `beat_analyse_file(filename, [options], [callback])` → job or BeatError (GML helper)

`buffer_load` plus `beat_analyse_buffer`, for an included file or a saved one.

### Jobs

| Function | Returns |
|---|---|
| `beat_job_progress(job)` | 0 to 1; -1 when the job is over (its callback came or comes this frame), or unknown |
| `beat_job_cancel(job)` | BeatError. The callback comes with `BeatError.Cancelled` |
| `beat_job_count()` | how many analyses wait or run |

### `BeatOptions`

Leave out what you don't need.

| Field | Default | Meaning |
|---|---|---|
| `min_bpm`, `max_bpm` | 70, 180 | The tempo is looked for between these (30 to 300; `max_bpm` at least 1.5 × `min_bpm`). A song can be heard at half or twice its tempo: when you know the style, narrow the range |
| `keep_audio` | true | Keep the samples (22050 Hz mono, 2.6 MB a minute) for `beat_map_spectrum` and `beat_map_pitch` at any moment |
| `pitch` | false | Work out a pitch track (singing, tuner, melody games). It takes about as long as the rest |
| `bands` | 16 | Frequency bands of `beat_map_band`, 1 to 64 |
| `sensitivity` | 1 | More onsets (above 1) or fewer (below 1), 0.25 to 4 |

### `BeatResult` (the callback's argument)

`success`, `error` (BeatError), `message` ("" when it worked), `map` (0 if it failed), `job`, `seconds` (how long it took).

## Beat maps

| Function | Returns |
|---|---|
| `beat_map_exists(map)` | bool |
| `beat_map_destroy(map)` | BeatError |
| `beat_map_count()` | how many maps exist |
| `beat_map_info(map)` | a `BeatInfo`, or undefined |
| `beat_map_beat_count(map)` | number of beats |
| `beat_map_beat_time(map, index)` | seconds of beat `index`, -1 if there is none |
| `beat_map_beat_at(map, time)` | the beat with its fraction: 3.5 = half way from beat 3 to 4. Before the first beat it is below 0, counted back with the grid |
| `beat_map_position(map, time)` | a `BeatPosition`, or undefined |
| `beat_map_onset_count(map, lane)` | onsets of a lane |
| `beat_map_onset_time(map, lane, index)` | seconds |
| `beat_map_onset_strength(map, lane, index)` | 0 to 1 |
| `beat_map_onset_next(map, lane, time)` | index of the first onset at or after `time`, `beat_map_onset_count` if none |
| `beat_map_level(map, time)` | loudness there, 0 to 1 (against the song's loudest moment, over 60 dB) |
| `beat_map_band(map, band, time)` | one band (0 = lowest, 40 Hz to 11 kHz) there, 0 to 1 |
| `beat_map_bands(map, time, buffer, [offset])` | writes all bands as `buffer_f32`; returns how many, or a BeatError |
| `beat_map_spectrum(map, time, bins, buffer, [offset])` | writes `bins` values (1 to 512), 0 to 1 (-80 to 0 dB), log spaced 30 Hz to 11 kHz, as `buffer_f32`; returns bins, or a BeatError (`NoAudio` without `keep_audio`) |
| `beat_map_pitch(map, time)` | a `BeatPitch` (from the pitch track, else from the kept samples), or undefined |
| `beat_map_to_json(map, [levels])` | the map as text; `levels` adds the band levels (about 30 KB a minute). "" on error |
| `beat_map_from_json(text)` | a map, or a BeatError. It has no samples |
| `beat_map_hash(map)` | 16 hex digits, the same for the same map on every platform |

GML helpers: `beat_map_beats(map)` (array of beat times), `beat_map_onsets(map, lane, [from], [to])` (array of `{ time, strength }`),
`beat_map_save(map, filename, [levels])` and `beat_map_load(filename)`.

### `BeatInfo`

| Field | Meaning |
|---|---|
| `duration` | seconds |
| `bpm` | of the grid; 0 = no beat found |
| `confidence` | 0 to 1: how sure the tempo and grid are. Below 0.3: no clear beat |
| `grid_fit` | 0 to 1: part of the beats that lie on the grid (1 = steady tempo) |
| `period`, `offset` | seconds a beat, and the time of the grid's first beat |
| `downbeat` | index of the first beat that starts a bar (4/4) |
| `beats`, `onsets`, `bands` | counts (`onsets` in lane All) |
| `has_audio`, `has_pitch` | what the map kept |
| `kind`, `source_rate`, `source_channels` | wav, flac, mp3, ogg or pcm, and the file's own rate and channels |
| `hash` | as `beat_map_hash` |

### `BeatPosition`

`beat` (the last beat at or before the time, -1 before the first), `phase` (0 on that beat, up to 1 before the next), `bar_beat`
(0 to 3, 0 = the downbeat), `previous` and `next` (seconds of that beat and the next), `bpm` (the tempo there; it can drift a little).

### `BeatPitch`

`hz` (0 = no pitch: silence, noise, chords), `midi` (with its fraction, 69 = A4 = 440 Hz), `cents` (-50 to 50 from the nearest
note), `note` ("A4", "C#5", "" = none), `confidence`.

### `BeatPulse(map)` (GML helper)

Call `.update(seconds)` every step with the song's position. Then `.beat` is true in the step a beat passed, `.bar` in the step a bar
started, `.pulse` goes from 1 on a beat down to 0, and `.position` is the `BeatPosition`.

## Live: sound as it comes

For sound that is not a whole song: a microphone (with GMMicrophone), a stream, sound the game makes.

| Function | Returns |
|---|---|
| `beat_live_create(rate, channels, format, [options], [callback])` | a live analyser, or a BeatError. `rate` 8000 to 192000, `channels` 1 to 8. `callback(BeatLiveEvent)` for each onset and beat |
| `beat_live_feed(live, buffer, offset, frames)` | how many onsets (lane All) these frames had, or a BeatError |
| `beat_live_state(live)` | a `BeatLiveState`, or undefined |
| `beat_live_band(live, band)` | one band now, 0 to 1 (against the loudest band of the last seconds) |
| `beat_live_bands(live, buffer, [offset])` | all bands now as `buffer_f32`; how many, or a BeatError |
| `beat_live_spectrum(live, bins, buffer, [offset])` | as `beat_map_spectrum`, of the last 93 ms |
| `beat_live_pitch(live)` | the pitch of the last 70 ms (a tuner), a `BeatPitch` or undefined |
| `beat_live_reset(live)`, `beat_live_destroy(live)` | BeatError |

`BeatLiveOptions` has `min_bpm`, `max_bpm`, `bands` and `sensitivity`, as `BeatOptions` (helper: `beat_live_options({ ... })`).

`BeatLiveEvent`: `type` (`BeatLiveEventType`), `lane` and `strength` (Onset), `time` (seconds of sound fed when it happened),
`count` (Beat: beats since the tempo was found), `value` (Beat: BPM), `live`.

`BeatLiveState`: `time` (seconds fed), `bpm` (0 until it hears a beat, about 6 seconds), `confidence`, `beats`, `phase`, `onsets`,
`level` (loudness of this moment, 0 = -60 dB to 1 = 0 dB), `last_onset` (-1 = none yet).

## General

| Function | Returns |
|---|---|
| `beat_get_version()` | the version, as text |
| `beat_last_error()` | why the last call failed, "" if it worked |
| `beat_shutdown()` | stops running analyses and frees everything. Runs by itself at the end of the game |
