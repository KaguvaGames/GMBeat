# GMBeat

Music analysis for rhythm games and visualisers, for GameMaker 2024.14. A song becomes a **beat map**: the tempo, a beat grid
with how sure it is, the beats, the onsets in four lanes (kick, snare, hats, all), loudness in frequency bands, and the pitch of a
melody if you want it. Functions start with **`beat_`**.

![Night drive, the demo's first page: every note of the song comes down the road and reaches the car in the moment it sounds](docs/pictures/drive.jpg)

| What | What the game gets |
|---|---|
| **Beat map of a song** | BPM, confidence, beats, bars (downbeat), onsets per lane with their strength. Saved and read back as JSON |
| **Visualiser** | band levels and a log-spaced spectrum at any moment of the song, or of sound as it comes |
| **Live** | onsets, beats and tempo of sound fed piece by piece (a stream, the game's own music, a microphone through GMMicrophone) |
| **Pitch** | the note of a melody or voice at a moment, in Hz, MIDI and cents (a tuner) |

**The same file gives the same beat map on every platform**, byte for byte: Windows, macOS, Linux, Android, iOS and HTML5 give
the same `beat_map_hash`. A map made in the editor can be shipped as JSON, or made on the player's device: the notes will be the same.

WAV, FLAC, MP3 and OGG Vorbis, or raw samples (16-bit or float). Windows x64, macOS 11 and later (Apple silicon and Intel),
Linux x64 (glibc 2.34 and later), Android (arm64-v8a, armeabi-v7a, x86_64), iOS 15 and later, HTML5.

> For steering a game with the voice or claps from the microphone (blow, clap patterns, vowels), use **GMBreath**: it is made for
> that. GMBeat analyses music.

## When to use it

**A good choice for:**

- Rhythm games: a song becomes beats and notes for kick, snare and hats, the same on every platform.
- Visualisers: a spectrum took 0.1 ms against 11.8 ms in plain GML on a Pixel 9.
- Songs the player brings, analysed on the device: a 64-second MP3 took about half a second on a Pixel 9.

**Better with something else:**

- One song whose tempo you know: count beats from audio_sound_get_track_position and the BPM, with no extension.
- Hand-made levels with exact notes: place them yourself, because the tempo can come out as half or double.
- Playing by blowing, clapping or singing into the microphone: GMBreath is made for that.

## Start

```gml
// Create event of a persistent object: analyse an included file, in the background
beat_analyse_file("song.ogg", beat_options({ max_bpm: 180 }), function(_r)   // _r: a BeatResult
{
    if (!_r.success) { show_debug_message($"GMBeat: {_r.message}"); return; }
    map = _r.map;
    pulse = new BeatPulse(map);
    var _info = beat_map_info(map);
    show_debug_message($"{_info.bpm} BPM, confidence {_info.confidence}");
});
map = 0;
voice = audio_play_sound(snd_song, 0, false);

// Step event
if (map > 0)
{
    var _t = audio_sound_get_track_position(voice);
    pulse.update(_t);
    if (pulse.beat) scale = 1.3;                                         // something jumps on every beat
    if (pulse.bar) flash = 1;                                            // and flashes on every bar
    var _notes = beat_map_onsets(map, BeatLane.All, _t, _t + 2);       // the next two seconds of notes
}

// Draw event: a visualiser
var _t = audio_sound_get_track_position(voice);
if (map > 0) for (var _i = 0; _i < 16; _i++) draw_rectangle(20 + _i * 30, 400, 40 + _i * 30, 400 - 200 * beat_map_band(map, _i, _t), false);
```

Copy the extension `GMBeat` and the scripts `GMBeat_API`, `GMBeat_Tools` and `ExtensionCore_api` (with the extension
`ExtensionCore`, if the project doesn't have it yet) into your project.

- Results come through the callback by themselves. There is nothing to poll.
- Functions that can fail return a `BeatError`, 0 if it worked. `beat_last_error()` says what went wrong.
- Option structs are constructors: use `beat_options({ ... })` or `new BeatOptions()`, not a plain struct.
- A 3-minute song takes about a second on a desktop, a few on HTML5, where the analysis runs in small steps between frames.
- Analyse once, then save the map with `beat_map_save` and load it next time with `beat_map_load`.

Every function is described in [docs/API.md](docs/API.md).

## How good it is

The tempo is found by autocorrelation of the onsets, then the beats by dynamic programming, and a straight grid is fitted to them.
`confidence` says how sure it is; below 0.3 there is no clear beat.

| Song | Its BPM | GMBeat, default range 70-180 | Narrower range |
|---|---|---|---|
| Made-up drums, 120 BPM (`beat_120.wav`) | 120 | **120.003** | |
| Made-up drums, 96 BPM (`beat_96.flac`) | 96 | **95.969** | |
| Made-up drums in GML, 128 and 100 BPM | 128, 100 | **127.995, 100.003** | |
| Sherwood (zesona) | 110 | **109.991** | |
| Zeal Soul (zesona) | 140 | 69.996 (half) | **139.998** with 100-180 |
| Friends, 2018 (Komiku) | 90 | 180.005 (double) | |
| Also tried, not shipped: Glitch Stairs (Fupi) | 100 | **100.000** | |
| Shine Blitz (zesona) | 140 | **140.007** | |
| Shakkar (zesona) | 140 | 70.021 (half) | **140.05** with 100-180 |
| Christmas synths (3xBlast) | 160 | 106.663 (2:3) | |

- On the made-up tracks every beat is within 1 to 3 ms, and the tempo within 0.08 BPM.
- **Half and double tempo** is the usual mistake of every beat tracker: the song can be heard both ways. 3 of the 7 real songs came
  out at their tagged tempo, 6 of 7 at the tagged tempo or half or double. When you know the style, narrow the range with
  `min_bpm` and `max_bpm`.
- The downbeat (which beat starts a bar) is a guess from where the low notes are strongest. It was one beat off on `beat_96.flac`.
- Pitch: a made-up A4 read 440.40 Hz (+1.6 cents), E5 659.90 Hz. Single notes only: chords and noise give no pitch.

## Speed

Measured by the self-test in the game on a real Pixel 9 and iPhone 13, on 2026-12-26 (GameMaker 2024.14.4.268). Lower is faster.

| Case | GMBeat | Plain GML |
|---|---|---|
| Spectrum of 2,048 samples in 64 bands, Pixel 9 | 104 µs | 11,804 µs |
| The same spectrum, iPhone 13 | 30 µs | 10,859 µs |
| Live analysis of 1 s of 44.1 kHz sound, Pixel 9 | 9.6 ms | no GML version |
| Analysing a 64 s MP3 song, Pixel 9 / iPhone 13 | 0.51 s / 0.30 s | no GML version |

The plain GML spectrum is the same work written in GML: a Hann window, a radix-2 FFT and the sums of 64 bands, the work of one
visualiser frame. On the desktops: Windows (Intel i7-7700HQ) 56 µs against 24,641 µs, a Mac mini (Apple M1) 15.5 µs against 10,862 µs.

## The demo

`source/GMBeat_gml` has five pages, each driven by nothing but a beat map. It starts with **Night drive**.

![Four of the demo's pages: the night drive, the ball, the trolls and the dance](docs/pictures/pages.jpg)

| Page | What the song does |
|---|---|
| **Night drive** | its notes come down the road and reach the car in the moment they sound; the city moves with the bands |
| **The ball** | every note is a tile in the sea, high when the loud bands are high. The ball is thrown so that it lands in the moment of the note |
| **The trolls** | one step on every beat, one step of their king on every bar, also while the piece gets faster |
| **The dance** | a hall of robots lands on every beat, the wall shows the 16 bands, the floor the notes |
| **The numbers** | bands, a spectrum line, a ring that pulses on the beat and flashes on every bar, and the onsets of three lanes |

M, ESC or the Menu button opens the menu, TAB the next page, 1 to 6 change the song, SPACE pauses. ENTER or a touch plays along: it says how
well you met the beat (on the road and with the ball: the note). The MP3 song plays silently on a clock (GameMaker can't play MP3 itself); the
OGG songs play through `audio_create_stream`. The first four pages are ray-marched shaders and take as many pixels as the graphics card draws fast
enough.

![The visualiser: bands, beats and tempo](docs/pictures/song.png)

## Tested

On 2026-12-26 with runtime 2024.14.4.268, the phones run by the self-test alone (no taps, no permissions, silent). The autotest analyses two made-up drum tracks (WAV and FLAC, known tempo and kicks),
three real songs (OGG and MP3), drums and tones made in GML, two analyses at once, a cancel, a file that is not sound, the live
analyser, the JSON round trip and the pitch. **Nothing plays out loud**: the game's sound is muted and only buffers are analysed.
Every platform must give the five beat maps the same hash.

The pages The ball, The trolls and The dance came on 2027-01-01. With their checks the autotest has 126 checks, and it ran on
Windows, macOS, Linux and HTML5 on 2027-01-01. The Android and iOS rows are older runs (2026-12-26), before these pages.

| | Autotest | Same 5 maps |
|---|---|---|
| Windows x64 | 126 of 126 | yes |
| macOS (Apple M1) | 126 of 126 | yes |
| Linux x64 (Ubuntu VM) | 126 of 126 | yes |
| HTML5 (headless Edge) | 126 of 126 | yes |
| Android (emulator, Android 15) | 118 of 118 | yes |
| iOS (simulator) | 118 of 118 | yes |
| **Pixel 9** (real phone) | 118 of 118 | yes |
| **iPhone 13** (real phone) | 118 of 118 | yes |

The C++ alone has its own test: 149 of 149 checks (`tests/core_test.cpp`, `tools/mac/core_test.sh`).

**Not tested:** other phones than these two, real microphones, and songs in other styles than these seven (no classical, no songs that change tempo).

## How the same map comes out everywhere

Floating point is not the same everywhere unless it is made so. GMBeat's own sine, cosine, exp and log (`bt_math.h`), used for the
FFT tables and the decoders' tables; no fused multiply-add (`-ffp-contract=off`, `/fp:precise`); its own resampler to 22050 Hz;
the rounding mode set to the default while it works; and the map stores whole milliseconds. One trap found on the way: stb_vorbis
uses a float pi when the C library has no `M_PI`, as with MSVC, and its OGG output then differed on Windows only.

## Build

`tools/` has one script per platform. The C++ is in `source/GMBeat_gml/extensions/GMBeat/source/src`: `core` (the analysis, no
system calls), `native` (extgen's functions, jobs and threads). After a change in `spec.gmidl` run `tools/mac/extgen.sh`: it runs
extgen and puts the patches back. HTML5 is the same C++ as WebAssembly (`tools/web/build_wasm.sh`, 151 KB gzipped).

| | |
|---|---|
| Windows | `tools/windows/bt_build.ps1`, the autotest with `bt_task.ps1` |
| macOS, with the autotest | `tools/mac/bt_run_mac.sh` |
| Linux, with the autotest | `tools/linux/run_linux.sh` |
| Android | `tools/windows/bt_android.ps1 -Ndk <NDK>`, then `tools/windows/bt_apk.ps1 -Autotest -Android <toolchain>` |
| iOS | `AUTOTEST=1 tools/mac/bt_ios_build.sh`, then `tools/mac/bt_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `tools/web/run_web.sh` |

The demo tests itself with `GMBEAT_AUTOTEST=1`, `-autotest` or `?autotest=1`. It writes `gmbeat_autotest_log.txt` (last line
`RESULT=PASS` or `FAIL`) and a picture of the demo. `tools/make_test_tracks.py` makes the drum tracks again.

## Support

GMBeat is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMBeat: free to use, also in games you sell. Your game's credits must say "Uses GMBeat by Kaguva". See [LICENSE](LICENSE).

GMBeat contains [KISS FFT](https://github.com/mborgerding/kissfft) (BSD 3-Clause), [miniaudio](https://miniaud.io) (public domain
or MIT-0) and [stb_vorbis](https://github.com/nothings/stb) (public domain or MIT). The demo's songs are CC0 from OpenGameArt:
Sherwood and Zeal Soul by zesona, and Friends, 2018 by Komiku. The Turkish March (Mozart), In the Hall of the Mountain King (Grieg) and the
Maple Leaf Rag (Joplin) are in the public domain and were played for this demo by GMFluidSynth. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
