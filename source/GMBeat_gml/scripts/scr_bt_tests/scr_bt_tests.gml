// The autotest. It plays nothing: every sound is analysed from a buffer. The test files have a known tempo (tools/make_test_tracks.py)
// and a known beat map: the hash below was worked out by tests/core_test.cpp, so the same hash here proves that this platform makes
// the very same map. More tracks are made right here in GML, with a known tempo and pitch.

/// file, expected map hash (default options), tempo it should find (0 = a song: its tag tempo is in tag)
function bt_files()
{
    return [
        { file: "gmbeat_test/beat_120.wav", hash: "bb9787d791377bd6", bpm: 120, tag: 120 },
        { file: "gmbeat_test/beat_96.flac", hash: "bd381b1771ee9a0a", bpm: 96, tag: 96 },
        { file: "gmbeat_songs/sherwood.ogg", hash: "2849cba236e26fbb", bpm: 0, tag: 110 },
        { file: "gmbeat_songs/zeal_soul.ogg", hash: "768bb6c87f3b7c9c", bpm: 0, tag: 140 },
        { file: "gmbeat_songs/komiku_friends.mp3", hash: "e1a1e0626b61d056", bpm: 0, tag: 90 }
    ];
}

function bt_start()
{
    global.bt = { passed: 0, failed: 0, lines: [], steps: [], at: 0, wait: undefined, since: 0, done: false, s: {}, same: 0, speed: [] };
    var _t = global.bt;
    array_push(_t.steps, bt_basics, bt_files_start, bt_files_check, bt_queries, bt_pcm_start, bt_pcm_check, bt_pitch_start, bt_pitch_check);
    array_push(_t.steps, bt_no_audio, bt_cancel_start, bt_cancel_check, bt_two_start, bt_two_check, bt_live, bt_live_check, bt_speed, bt_speed_song, bt_end);
}

function bt_log(_line)
{
    array_push(global.bt.lines, _line);
    show_debug_message("GBT: " + _line);
}
function bt_ok(_good, _what)
{
    if (_good) { global.bt.passed++; return true; }
    global.bt.failed++;
    bt_log("  FAIL " + _what);
    return false;
}
function bt_near(_a, _b, _tol, _what)
{
    return bt_ok(is_real(_a) && abs(_a - _b) <= _tol, $"{_what}: {_a}, expected {_b} +- {_tol}");
}
/// The next step waits until f() is true (at most 120 s)
function bt_wait(_f)
{
    global.bt.wait = _f;
    global.bt.since = current_time;
}

/// Call every frame until global.bt.done
function bt_step()
{
    var _t = global.bt;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (current_time - _t.since < 120000) return;
            bt_ok(false, $"step {_t.at} never ended");
        }
        _t.wait = undefined;
    }
    if (_t.at >= array_length(_t.steps)) { _t.done = true; return; }
    var _s = _t.steps[_t.at];
    _t.at++;
    _s();
}

/// Writes interleaved samples of a function f(time, channel) into a new buffer. format 0 = s16, 1 = f32
function bt_make(_rate, _channels, _format, _seconds, _f)
{
    var _n = floor(_rate * _seconds), _b = buffer_create(_n * _channels * (_format == 0 ? 2 : 4), buffer_fixed, 1);
    for (var _i = 0; _i < _n; _i++)
    {
        var _time = _i / _rate;
        for (var _c = 0; _c < _channels; _c++)
        {
            var _v = clamp(_f(_time, _c), -1, 1);
            if (_format == 0) buffer_write(_b, buffer_s16, round(_v * 32767));
            else buffer_write(_b, buffer_f32, _v);
        }
    }
    return _b;
}

/// Drums at a tempo, as a function of time: a kick on every beat, a noise hat on every half beat
function bt_drums(_bpm)
{
    return method({ beat: 60 / _bpm, seed: 1 }, function(_time, _c)
    {
        seed = (seed * 16807) mod 2147483647;
        var _noise = seed / 1073741823.5 - 1;
        var _k = _time mod beat, _h = _time mod (beat / 2);
        return 0.6 * exp(-_k * 14) * sin(2 * pi * (55 + 60 * exp(-_k * 30)) * _k) + 0.2 * exp(-_h * 80) * _noise;
    });
}

// ------------------------------------------------------------------------------------------------ steps

function bt_basics()
{
    bt_log($"GMBeat {beat_get_version()} on os {os_type}, browser {os_browser}");
    bt_ok(beat_get_version() == "1.0.0", "version");
    bt_ok(beat_map_count() == 0, "no maps at the start");
    var _b = buffer_create(4, buffer_fixed, 1);
    bt_ok(beat_analyse_buffer(_b) == BeatError.InvalidArgument && beat_last_error() != "", "4 bytes are no sound file");
    buffer_resize(_b, 64);
    bt_ok(beat_analyse_buffer(_b) == BeatError.Failed, "64 zero bytes are no sound file: " + beat_last_error());
    bt_ok(beat_analyse_buffer(_b, 60, 10) == BeatError.InvalidArgument, "beyond the buffer");
    bt_ok(beat_analyse_pcm(_b, 0, 16, 44100, 1, 7) == BeatError.InvalidArgument, "bad format");
    bt_ok(beat_analyse_pcm(_b, 0, 16, 44100, 1, BeatFormat.Int16, beat_options({ min_bpm: 10 })) == BeatError.InvalidArgument, "bad options");
    buffer_delete(_b);
    bt_ok(beat_map_from_json("nope") == BeatError.Failed, "not JSON");
    bt_ok(beat_map_info(123456) == undefined && beat_map_beat_count(123456) == 0, "no such map");
    bt_ok(beat_map_destroy(123456) == BeatError.NoHandle, "destroy a map that is none");
    bt_ok(beat_job_progress(123456) == -1 && beat_job_cancel(123456) == BeatError.NoHandle, "no such job");
    bt_ok(beat_live_create(100, 1, 0) == BeatError.InvalidArgument, "live rate too low");
}

function bt_files_start()
{
    var _s = global.bt.s, _f = bt_files();
    _s.results = array_create(array_length(_f), undefined);
    _s.count = 0;
    for (var _i = 0; _i < array_length(_f); _i++)
    {
        var _job = beat_analyse_file(_f[_i].file, undefined, method({ i: _i }, function(_r) { global.bt.s.results[i] = _r; global.bt.s.count++; }));
        if (!bt_ok(_job > 0, $"{_f[_i].file}: {beat_last_error()}")) _s.count++;
    }
    bt_wait(function() { return global.bt.s.count >= array_length(bt_files()); });
}

function bt_files_check()
{
    var _s = global.bt.s, _f = bt_files();
    _s.maps = [];
    var _acc1 = 0, _acc2 = 0;
    for (var _i = 0; _i < array_length(_f); _i++)
    {
        var _r = _s.results[_i];
        if (!bt_ok(_r != undefined && _r.success, $"{_f[_i].file} analysed: {_r == undefined ? "no result" : _r.message}")) continue;
        array_push(_s.maps, _r.map);
        var _m = _r.map, _info = beat_map_info(_m);
        var _same = _info.hash == _f[_i].hash;
        if (_same) global.bt.same++;
        if (!bt_ok(_same, $"{_f[_i].file}: map hash {_info.hash}, other platforms {_f[_i].hash}"))
        {
            var _js = beat_map_to_json(_m), _at = string_pos("\"pcm_hash\"", _js);
            bt_log("  " + string_copy(_js, max(1, _at - 60), 120)); // was it the decoding (pcm_hash) or the analysis?
        }
        var _ratio = _info.bpm / _f[_i].tag;
        var _a1 = abs(_ratio - 1) <= 0.04, _a2 = _a1 || abs(_ratio - 2) <= 0.08 || abs(_ratio - 0.5) <= 0.02 || abs(_ratio - 1.5) <= 0.06 || abs(_ratio - 2 / 3) <= 0.027;
        _acc1 += _a1;
        _acc2 += _a2;
        bt_log($"{_f[_i].file}: {_info.kind} {_info.source_rate} Hz {_info.source_channels} ch {string_format(_info.duration, 1, 2)} s, {string_format(_info.bpm, 1, 3)} BPM (tag {_f[_i].tag}), confidence {string_format(_info.confidence, 1, 3)}, beats {_info.beats}, onsets {_info.onsets}, hash {_info.hash}{_same ? " same" : " DIFFERS"}, {string_format(_r.seconds, 1, 3)} s");
        if (_f[_i].bpm > 0)
        {
            bt_near(_info.bpm, _f[_i].bpm, 0.1, $"{_f[_i].file} tempo");
            bt_ok(_info.confidence > 0.7, $"{_f[_i].file} confidence {_info.confidence}");
        }
        bt_ok(_a2, $"{_f[_i].file}: {_info.bpm} BPM is not the tag {_f[_i].tag} or a simple ratio of it");
        // JSON there and back, with and without levels
        var _j = beat_map_to_json(_m), _back = beat_map_from_json(_j);
        bt_ok(_back > 0 && beat_map_hash(_back) == _info.hash, "JSON round trip");
        bt_ok(beat_map_to_json(_back) == _j, "JSON written again is the same text");
        beat_map_destroy(_back);
        var _jl = beat_map_to_json(_m, true);
        _back = beat_map_from_json(_jl);
        if (bt_ok(_back > 0, $"JSON with levels read back ({string_length(_jl)} characters): {beat_last_error()}"))
        {
            bt_ok(beat_map_hash(_back) == _info.hash, "JSON with levels: same map");
            bt_near(beat_map_band(_back, 3, 5), beat_map_band(_m, 3, 5), 0.000001, "JSON with levels: same band");
        }
        beat_map_destroy(_back);
    }
    bt_log($"tempo of {array_length(_f)} files: {_acc1} right (within 4%), {_acc2} right or a simple ratio (x2, x1/2, x3/2, x2/3)");
    bt_ok(global.bt.same == array_length(_f), $"{global.bt.same} of {array_length(_f)} maps are the same as on the other platforms");
}

function bt_queries()
{
    var _m = global.bt.s.maps[0]; // beat_120.wav: beats at 0.25 + k * 0.5 s
    bt_near(beat_map_beat_time(_m, 0), 0.25, 0.02, "first beat");
    bt_near(beat_map_beat_time(_m, 4), 2.25, 0.02, "beat 4");
    bt_near(beat_map_beat_at(_m, 2.5), 4.5, 0.05, "beat at 2.5 s");
    var _p = beat_map_position(_m, 2.5);
    bt_ok(_p != undefined && _p.beat == 4 && abs(_p.phase - 0.5) < 0.05 && _p.bar_beat == (4 - beat_map_info(_m).downbeat + 4) mod 4, "position at 2.5 s");
    bt_ok(_p != undefined && abs(_p.bpm - 120) < 1 && abs(_p.next - 2.75) < 0.02, "position's bpm and next beat");
    var _i = beat_map_onset_next(_m, BeatLane.Low, 1.0);
    bt_near(beat_map_onset_time(_m, BeatLane.Low, _i), 1.25, 0.012, "next kick after 1 s");
    bt_ok(beat_map_onset_count(_m, BeatLane.High) >= 40, "hats");
    bt_ok(beat_map_onset_strength(_m, BeatLane.All, 3) > 0, "strength");
    bt_ok(beat_map_level(_m, 2.27) > beat_map_level(_m, 2.7), "louder on a kick");
    var _b = buffer_create(1024, buffer_fixed, 4);
    bt_ok(beat_map_bands(_m, 2.27, _b, 0) == 16, "bands into a buffer");
    var _top = 0;
    for (var _k = 0; _k < 16; _k++) _top = max(_top, buffer_peek(_b, _k * 4, buffer_f32));
    bt_ok(_top > 0.3 && _top <= 1, $"bands are 0 to 1: {_top}");
    bt_ok(beat_map_spectrum(_m, 2.27, 64, _b, 8) == 64, "spectrum into a buffer");
    _top = 0;
    for (var _k = 0; _k < 64; _k++) _top = max(_top, buffer_peek(_b, 8 + _k * 4, buffer_f32));
    bt_ok(_top > 0.3 && _top <= 1, $"spectrum is 0 to 1: {_top}");
    bt_ok(beat_map_spectrum(_m, 1, 64, _b, 1000) == BeatError.InvalidArgument, "spectrum beyond the buffer");
    buffer_delete(_b);
    var _a = beat_map_onsets(_m, BeatLane.Low, 1, 3);
    bt_ok(array_length(_a) == 4, $"kicks from 1 to 3 s: {array_length(_a)}");
    bt_ok(beat_map_save(_m, "gmbeat_test_map.json"), "save");
    var _l = beat_map_load("gmbeat_test_map.json");
    bt_ok(_l > 0 && beat_map_hash(_l) == beat_map_hash(_m), "load");
    beat_map_destroy(_l);
    file_delete("gmbeat_test_map.json");
}

function bt_pcm_start()
{
    var _s = global.bt.s;
    _s.pcm = [undefined, undefined];
    var _b = bt_make(22050, 2, BeatFormat.Float32, 12, bt_drums(128));
    beat_analyse_pcm(_b, 0, buffer_get_size(_b) / 8, 22050, 2, BeatFormat.Float32, undefined, function(_r) { global.bt.s.pcm[0] = _r; });
    buffer_delete(_b);
    _b = bt_make(32000, 1, BeatFormat.Int16, 12, bt_drums(100));
    beat_analyse_pcm(_b, 0, buffer_get_size(_b) / 2, 32000, 1, BeatFormat.Int16, beat_options({ keep_audio: false }), function(_r) { global.bt.s.pcm[1] = _r; });
    buffer_delete(_b);
    bt_wait(function() { return global.bt.s.pcm[0] != undefined && global.bt.s.pcm[1] != undefined; });
}

function bt_pcm_check()
{
    var _s = global.bt.s, _bpm = [128, 100];
    for (var _i = 0; _i < 2; _i++)
    {
        var _r = _s.pcm[_i];
        if (!bt_ok(_r.success, "GML drums analysed: " + _r.message)) continue;
        var _info = beat_map_info(_r.map);
        bt_log($"GML drums {_bpm[_i]} BPM ({_info.kind}, {_info.source_rate} Hz, {_info.source_channels} ch): {string_format(_info.bpm, 1, 3)} BPM, confidence {string_format(_info.confidence, 1, 3)}, hash {_info.hash}");
        bt_near(_info.bpm, _bpm[_i], 0.1, "GML drums tempo");
        bt_ok(_info.kind == "pcm" && _info.has_audio == (_i == 0), "kind and audio");
        array_push(_s.maps, _r.map);
    }
    // keep_audio false: no spectrum
    var _b = buffer_create(256, buffer_fixed, 4);
    if (_s.pcm[1].success) bt_ok(beat_map_spectrum(_s.pcm[1].map, 1, 16, _b, 0) == BeatError.NoAudio, "no spectrum without the samples");
    buffer_delete(_b);
}

function bt_pitch_start()
{
    var _s = global.bt.s;
    _s.pitch = [undefined, undefined];
    // A4 for a second, then E5
    var _f = function(_time, _c) { var _hz = _time < 1 ? 440 : 659.26; return 0.5 * sin(2 * pi * _hz * _time) + 0.2 * sin(4 * pi * _hz * _time); };
    var _b = bt_make(22050, 1, BeatFormat.Int16, 2, _f);
    beat_analyse_pcm(_b, 0, buffer_get_size(_b) / 2, 22050, 1, BeatFormat.Int16, beat_options({ pitch: true }), function(_r) { global.bt.s.pitch[0] = _r; });
    beat_analyse_pcm(_b, 0, buffer_get_size(_b) / 2, 22050, 1, BeatFormat.Int16, undefined, function(_r) { global.bt.s.pitch[1] = _r; });
    buffer_delete(_b);
    bt_wait(function() { return global.bt.s.pitch[0] != undefined && global.bt.s.pitch[1] != undefined; });
}

function bt_pitch_check()
{
    var _s = global.bt.s, _how = ["pitch track", "pitch from the samples"];
    for (var _i = 0; _i < 2; _i++)
    {
        var _r = _s.pitch[_i];
        if (!bt_ok(_r.success, "tone analysed: " + _r.message)) continue;
        bt_ok(beat_map_info(_r.map).has_pitch == (_i == 0), "has_pitch");
        var _a = beat_map_pitch(_r.map, 0.5), _e = beat_map_pitch(_r.map, 1.5);
        bt_log($"{_how[_i]}: {string_format(_a.hz, 1, 2)} Hz {_a.note} {string_format(_a.cents, 1, 1)} cents, {string_format(_e.hz, 1, 2)} Hz {_e.note}");
        bt_ok(_a.note == "A4" && abs(_a.cents) < 5 && _a.confidence > 0.5, _how[_i] + " A4");
        bt_ok(_e.note == "E5" && abs(_e.hz - 659.26) < 3, _how[_i] + " E5");
        array_push(_s.maps, _r.map);
    }
}

function bt_no_audio()
{
    var _b = buffer_create(22050 * 2, buffer_fixed, 1); // a second of silence
    global.bt.s.silent = undefined;
    beat_analyse_pcm(_b, 0, 22050, 22050, 1, BeatFormat.Int16, undefined, function(_r) { global.bt.s.silent = _r; });
    buffer_delete(_b);
    bt_wait(function() { return global.bt.s.silent != undefined; });
}

function bt_cancel_start()
{
    var _r = global.bt.s.silent;
    if (bt_ok(_r.success, "silence analysed")) {
        var _info = beat_map_info(_r.map);
        bt_ok(_info.bpm == 0 || _info.confidence < 0.3, $"no beat in silence: {_info.bpm} {_info.confidence}");
        bt_ok(_info.onsets == 0, "no onsets in silence");
        beat_map_destroy(_r.map);
    }
    global.bt.s.cancelled = undefined;
    var _job = beat_analyse_file("gmbeat_songs/komiku_friends.mp3", undefined, function(_r) { global.bt.s.cancelled = _r; });
    bt_ok(_job > 0 && beat_job_count() >= 1, "a job");
    bt_ok(beat_job_cancel(_job) == BeatError.Ok, "cancel");
    global.bt.s.cancel_job = _job;
    bt_wait(function() { return global.bt.s.cancelled != undefined; });
}

function bt_cancel_check()
{
    var _r = global.bt.s.cancelled;
    bt_ok(!_r.success && _r.error == BeatError.Cancelled && _r.job == global.bt.s.cancel_job && _r.map == 0, "the callback says cancelled");
    bt_ok(beat_job_progress(_r.job) == -1, "the job is over");
}

function bt_two_start()
{
    global.bt.s.two = [];
    var _f = function(_r) { array_push(global.bt.s.two, _r); };
    beat_analyse_file("gmbeat_test/beat_120.wav", undefined, _f);
    beat_analyse_file("gmbeat_test/beat_96.flac", undefined, _f);
    bt_wait(function() { return array_length(global.bt.s.two) == 2; });
}

function bt_two_check()
{
    var _a = global.bt.s.two;
    bt_ok(_a[0].success && _a[1].success && _a[0].map != _a[1].map, "two at once");
    var _h = [beat_map_hash(_a[0].map), beat_map_hash(_a[1].map)];
    bt_ok(array_contains(_h, "bb9787d791377bd6") && array_contains(_h, "bd381b1771ee9a0a"), "two at once give the same maps as one by one");
    beat_map_destroy(_a[0].map);
    beat_map_destroy(_a[1].map);
}

function bt_live()
{
    var _s = global.bt.s;
    _s.events = [0, 0];
    _s.live = beat_live_create(44100, 1, BeatFormat.Float32, undefined, function(_e) { global.bt.s.events[_e.type]++; });
    bt_ok(_s.live > 0, "live analyser");
    var _b = bt_make(44100, 1, BeatFormat.Float32, 12, bt_drums(120));
    var _onsets = 0, _n = buffer_get_size(_b) / 4;
    for (var _at = 0; _at + 1024 <= _n; _at += 1024) _onsets += beat_live_feed(_s.live, _b, _at * 4, 1024);
    buffer_delete(_b);
    _s.live_onsets = _onsets;
    var _st = beat_live_state(_s.live);
    bt_log($"live, GML drums 120 BPM: {string_format(_st.bpm, 1, 2)} BPM, confidence {string_format(_st.confidence, 1, 2)}, {_st.onsets} onsets, {_st.beats} beats, level {string_format(_st.level, 1, 2)}");
    bt_near(_st.bpm, 120, 1.5, "live tempo");
    bt_ok(_onsets >= 40 && _onsets <= 60, $"live onsets: {_onsets} for 48 drum hits");
    bt_near(_st.time, 12, 0.05, "live time");
    var _buf = buffer_create(512, buffer_fixed, 4);
    bt_ok(beat_live_bands(_s.live, _buf, 0) == 16, "live bands");
    bt_ok(beat_live_spectrum(_s.live, 32, _buf, 0) == 32, "live spectrum");
    buffer_delete(_buf);
    // a tuner: a G3 fed into a new analyser
    var _t = beat_live_create(48000, 1, BeatFormat.Int16);
    _b = bt_make(48000, 1, BeatFormat.Int16, 0.3, function(_time, _c) { return 0.4 * sin(2 * pi * 196 * _time) + 0.3 * sin(4 * pi * 196 * _time); });
    beat_live_feed(_t, _b, 0, buffer_get_size(_b) / 2);
    buffer_delete(_b);
    var _p = beat_live_pitch(_t);
    bt_ok(_p != undefined && _p.note == "G3" && abs(_p.cents) < 5, $"live pitch: {_p == undefined ? "none" : _p.note}");
    bt_ok(beat_live_destroy(_t) == BeatError.Ok && beat_live_destroy(_t) == BeatError.NoHandle, "live destroy");
    _s.frames = 0;
    bt_wait(function() { global.bt.s.frames++; return global.bt.s.frames > 3; }); // the events come in the next frames
}

function bt_live_check()
{
    var _s = global.bt.s;
    bt_ok(_s.events[BeatLiveEventType.Onset] >= _s.live_onsets, $"onset events: {_s.events[0]}");
    bt_ok(_s.events[BeatLiveEventType.Beat] >= 8, $"beat events: {_s.events[1]}");
    bt_ok(beat_live_reset(_s.live) == BeatError.Ok && beat_live_state(_s.live).time == 0, "live reset");
    beat_live_destroy(_s.live);
}

/// A plain GML spectrum of 2048 samples into 64 log bands, the fair rival of beat_live_spectrum: Hann window, radix-2 FFT, band
/// maximum in dB
function bt_gml_spectrum(_x, _out)
{
    var _n = 2048, _re = array_create(_n), _im = array_create(_n, 0);
    for (var _i = 0; _i < _n; _i++) _re[_i] = _x[_i] * (0.5 - 0.5 * cos(2 * pi * _i / _n));
    var _j = 0;
    for (var _i = 1; _i < _n; _i++)
    {
        var _bit = _n >> 1;
        while ((_j & _bit) != 0) { _j = _j ^ _bit; _bit = _bit >> 1; }
        _j = _j ^ _bit;
        if (_i < _j) { var _t = _re[_i]; _re[_i] = _re[_j]; _re[_j] = _t; }
    }
    for (var _len = 2; _len <= _n; _len = _len << 1)
    {
        var _ang = -2 * pi / _len, _wr = cos(_ang), _wi = sin(_ang), _half = _len >> 1;
        for (var _i = 0; _i < _n; _i += _len)
        {
            var _cr = 1, _ci = 0;
            for (var _k = 0; _k < _half; _k++)
            {
                var _a = _i + _k, _b = _a + _half;
                var _tr = _re[_b] * _cr - _im[_b] * _ci, _ti = _re[_b] * _ci + _im[_b] * _cr;
                _re[_b] = _re[_a] - _tr; _im[_b] = _im[_a] - _ti;
                _re[_a] += _tr; _im[_a] += _ti;
                var _nr = _cr * _wr - _ci * _wi;
                _ci = _cr * _wi + _ci * _wr;
                _cr = _nr;
            }
        }
    }
    var _bins = array_length(_out);
    for (var _b = 0; _b < _bins; _b++)
    {
        var _k0 = max(1, floor(30 * power(11000 / 30, _b / _bins) / 22050 * _n)), _k1 = max(_k0, floor(30 * power(11000 / 30, (_b + 1) / _bins) / 22050 * _n));
        var _m = 0;
        for (var _k = _k0; _k <= _k1; _k++) _m = max(_m, _re[_k] * _re[_k] + _im[_k] * _im[_k]);
        _out[@ _b] = clamp((10 * log10(_m / 1048576 + 0.000000000001) + 80) / 80, 0, 1);
    }
}

function bt_speed()
{
    // 1. a spectrum of the last 2048 samples, 64 bands
    var _live = beat_live_create(22050, 1, BeatFormat.Float32), _b = bt_make(22050, 1, BeatFormat.Float32, 0.2, bt_drums(120));
    beat_live_feed(_live, _b, 0, buffer_get_size(_b) / 4);
    var _out = buffer_create(256, buffer_fixed, 4), _reps = 200, _t0 = get_timer();
    for (var _i = 0; _i < _reps; _i++) beat_live_spectrum(_live, 64, _out, 0);
    var _ext = (get_timer() - _t0) / _reps;
    var _x = array_create(2048), _o = array_create(64);
    for (var _i = 0; _i < 2048; _i++) _x[_i] = buffer_peek(_b, (_i + 2000) * 4, buffer_f32);
    var _greps = 20;
    _t0 = get_timer();
    for (var _i = 0; _i < _greps; _i++) bt_gml_spectrum(_x, _o);
    var _gml = (get_timer() - _t0) / _greps;
    buffer_delete(_out);
    // 2. one second of live sound: onsets, bands, tempo
    beat_live_reset(_live);
    buffer_delete(_b);
    _b = bt_make(44100, 1, BeatFormat.Float32, 1, bt_drums(120));
    beat_live_destroy(_live);
    _live = beat_live_create(44100, 1, BeatFormat.Float32);
    _t0 = get_timer();
    for (var _at = 0; _at + 1024 <= 44100; _at += 1024) beat_live_feed(_live, _b, _at * 4, 1024);
    var _feed = (get_timer() - _t0) / 1000;
    beat_live_destroy(_live);
    buffer_delete(_b);
    global.bt.speed = [_ext, _gml, _feed, -1];
    bt_log($"speed: spectrum 2048 samples -> 64 bands: GMBeat {string_format(_ext, 1, 1)} us, plain GML FFT {string_format(_gml, 1, 1)} us ({string_format(_gml / max(_ext, 0.01), 1, 0)}x)");
    bt_log($"speed: live analysis of 1 s of 44.1 kHz sound (onsets, bands, tempo): {string_format(_feed, 1, 2)} ms");
    // 3. the analysis of the 64 s MP3, alone
    global.bt.s.alone = undefined;
    beat_analyse_file("gmbeat_songs/komiku_friends.mp3", undefined, function(_r) { global.bt.s.alone = _r; });
    bt_wait(function() { return global.bt.s.alone != undefined; });
}

function bt_speed_song()
{
    var _r = global.bt.s.alone;
    if (bt_ok(_r.success, "the MP3 again")) {
        bt_ok(beat_map_hash(_r.map) == "e1a1e0626b61d056", "the MP3 again gives the same map");
        global.bt.speed[3] = _r.seconds;
        bt_log($"speed: analysis of a 64 s MP3 song (decode, onsets, tempo, beats, levels), from the call to the callback: {string_format(_r.seconds, 1, 3)} s");
        beat_map_destroy(_r.map);
    }
}

function bt_end()
{
    var _s = global.bt.s;
    for (var _i = 0; _i < array_length(_s.maps); _i++) beat_map_destroy(_s.maps[_i]);
    bt_ok(beat_map_count() == 0, $"maps left: {beat_map_count()}");
    bt_ok(beat_job_count() == 0, "jobs left");
}

// ------------------------------------------------------------------------------------------------ the demo's pages

/// Call every frame after the tests: opens each page of the demo silently, checks that it follows the song, and asks for its picture.
/// Returns true when all are done
function bt_pages(_app, _dt)
{
    static page = -1;
    static count = 0;
    var _pages = demo_pages();
    if (page < 0 || count > 50)
    {
        page++;
        count = 0;
        if (page == array_length(_pages) - 1) { _app.menu = true; return false; }   // the last one, the numbers, had its picture before: now the menu's
        if (page >= array_length(_pages)) return true;
        _app.player.clean();
        _app.player = new DemoPlayer(_pages[page].song, true, false, _pages[page].id);
        return false;
    }
    if (_app.menu) { count++; if (count == 20) _app.shot = "menu"; return false; }
    var _p = _app.player, _id = _pages[page].id;
    if (_p.map <= 0)
    {
        if (_p.error != "") { bt_ok(false, $"page {_id}: {_p.error}"); count = 100; }
        return false;
    }
    count++;
    if (count == 2) _p.clock = 12;
    if (count == 45) _app.shot = _id;
    if (count != 40) return false;
    var _s = _p.scene, _map = _p.map, _worst = 0;
    bt_ok(_s != undefined && abs(_s.seconds - _p.clock) < 0.2, $"page {_id} follows the song");
    if (_id == "bounce")
    {
        // the ball (radius 0.3) lies on the tile in the moment of its note
        var _n = array_length(_s.tiles), _between = 0;
        for (var _i = 0; _i < _n - 1; _i++)
        {
            var _a = _s.tiles[_i], _b = _s.ball_at(_a.time), _m = (_a.time + _s.tiles[_i + 1].time) / 2;
            _worst = max(_worst, abs(_b[1] - 0.3 - _a.top), abs(_b[0] - _a.x));
            if (_s.ball_at(_m)[1] - 0.3 > (_a.top + _s.tiles[_i + 1].top) / 2) _between++;
        }
        bt_ok(_n > 200 && _worst < 0.001, $"the ball is on the tile at every one of {_n} notes, off by {_worst}");
        bt_ok(_between == _n - 1, "and in the air between them");
    }
    if (_id == "march")
    {
        // the song gets faster from 112 to 138 beats a minute: the steps must go with it
        var _first = beat_map_beat_time(_map, 20) - beat_map_beat_time(_map, 10), _late = beat_map_beat_time(_map, 140) - beat_map_beat_time(_map, 130);
        bt_ok(_late < _first * 0.9, $"the beats follow a song that gets faster: {600 / _first} to {600 / _late} a minute");
        for (var _i = 1; _i < 100; _i++)
        {
            _s.step(beat_map_beat_time(_map, _i) + 0.002, 0);
            if (_s.beat != _i || _s.step_part > 0.01) _worst++;
        }
        bt_ok(_worst == 0, $"a step ends on every beat ({_worst} do not)");
    }
    return false;
}
