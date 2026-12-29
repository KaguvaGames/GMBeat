// The demo: a song plays and its beat map drives two pages (TAB changes them): the night drive of scr_bt_road, and a visualiser. Bands and a spectrum move with the music, a ring pulses on every
// beat and flashes on every bar, and the onsets of three lanes come down to a line as the notes of a rhythm game would.
// Keys: SPACE pause, 1 2 3 another song, TAB the other page. The autotest is in scr_bt_tests.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_BACK #10141c
#macro DEMO_PANEL #1a2130
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a

function demo_text(_x, _y, _text, _color = DEMO_TEXT, _scale = 1.5, _align = fa_left)
{
    draw_set_font(fnt_bt);
    _scale *= 0.62;
    _y -= 2;
    draw_set_halign(_align);
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color, _alpha = 1)
{
    draw_set_alpha(_alpha);
    draw_rectangle_color(_x, _y, _x + _w - 1, _y + _h - 1, _color, _color, _color, _color, false);
    draw_set_alpha(1);
}

/// The songs of the demo (CC0, see README)
function demo_songs()
{
    return [
        { file: "gmbeat_songs/sherwood.ogg", name: "Sherwood - zesona" },
        { file: "gmbeat_songs/zeal_soul.ogg", name: "Zeal Soul - zesona" },
        { file: "gmbeat_songs/komiku_friends.mp3", name: "Friends, 2018 - Komiku" }
    ];
}

/// One song: its analysis, its sound, and the pictures of it. Without sound (the autotest) it counts time by itself
function DemoPlayer(_index, _silent) constructor
{
    var _songs = demo_songs();
    song = _songs[_index];
    silent = _silent;
    map = 0;
    job = beat_analyse_file(song.file, beat_options({ max_bpm: 180 }), method(self, function(_r)
    {
        if (_r.success) map = _r.map;
        else error = _r.message;
    }));
    error = job < 0 ? beat_last_error() : "";
    stream = -1;
    voice = -1;
    clock = 0;
    paused = false;
    pulse = undefined;
    flash = 0;
    road = undefined;
    show_road = global.bt_road;
    bars = array_create(64, 0);
    spec = buffer_create(64 * 4, buffer_fixed, 4);
    spectrum = array_create(64, 0);

    static start_sound = function()
    {
        if (silent) return;
        var _f = song.file;
        if (!file_exists(_f) && file_exists(string_lower(_f))) _f = string_lower(_f);
        // OGG plays from the file; MP3 is analysed but GameMaker can't stream it: the demo then counts time without sound
        if (string_pos(".ogg", _f) > 0) stream = audio_create_stream(_f);
        if (stream >= 0) voice = audio_play_sound(stream, 1, true);
    };
    static time = function()
    {
        if (voice >= 0 && audio_is_playing(voice)) return audio_sound_get_track_position(voice);
        return clock;
    };
    static step = function(_dt)
    {
        if (map <= 0) return;
        if (pulse == undefined)
        {
            pulse = new BeatPulse(map);
            start_sound();
        }
        if (keyboard_check_pressed(vk_space))
        {
            paused = !paused;
            if (voice >= 0) { if (paused) audio_pause_sound(voice); else audio_resume_sound(voice); }
        }
        if (keyboard_check_pressed(vk_tab) || (device_mouse_check_button_pressed(0, mb_left) && device_mouse_x_to_gui(0) > DEMO_W * 0.75)) show_road = !show_road;
        global.bt_road = show_road;
        if (!paused) clock += _dt;
        var _info = beat_map_info(map);
        if (clock > _info.duration) clock = 0;
        var _t = time();
        pulse.update(_t);
        if (show_road)
        {
            if (road == undefined) road = new RoadDrive(map);
            road.step(_t, paused ? 0 : _dt);
        }
        flash = pulse.bar ? 1 : max(0, flash - _dt * 3);
        // bands: quick up, slow down
        var _n = _info.bands;
        for (var _i = 0; _i < _n; _i++)
        {
            var _v = beat_map_band(map, _i, _t);
            bars[_i] = _v > bars[_i] ? _v : max(_v, bars[_i] - _dt * 1.5);
        }
        if (beat_map_spectrum(map, _t, 64, spec, 0) == 64)
            for (var _i = 0; _i < 64; _i++) spectrum[_i] = buffer_peek(spec, _i * 4, buffer_f32);
    };
    static draw = function()
    {
        if (show_road && road != undefined) { road.draw(song.name, "1 2 3: songs     SPACE: pause     TAB: the numbers"); return; }
        demo_box(0, 0, DEMO_W, DEMO_H, DEMO_BACK);
        demo_text(40, 24, "GMBeat " + beat_get_version(), DEMO_HOT, 2);
        demo_text(40, 60, song.name + "   (1 2 3: songs, SPACE: pause, TAB: the night drive)", DEMO_SOFT);
        if (map <= 0 || pulse == undefined) // the map can come between Step and Draw: Step makes the pulse
        {
            var _p = beat_job_progress(job);
            demo_text(DEMO_W / 2, DEMO_H / 2, error != "" ? "failed: " + error : $"analysing... {round(max(_p, 0) * 100)}%", error != "" ? DEMO_BAD : DEMO_TEXT, 2, fa_center);
            return;
        }
        var _info = beat_map_info(map), _t = time(), _pos = pulse.position;
        // the ring
        var _cx = 1010, _cy = 300, _r = 90 + 50 * pulse.pulse;
        draw_set_alpha(0.25 + 0.5 * flash);
        draw_circle_color(_cx, _cy, _r + 40 * flash, DEMO_HOT, DEMO_BACK, false);
        draw_set_alpha(1);
        draw_circle_color(_cx, _cy, _r, merge_color(DEMO_COOL, DEMO_HOT, pulse.pulse), DEMO_PANEL, false);
        if (_pos != undefined && _pos.beat >= 0)
        {
            demo_text(_cx, _cy - 30, string(_pos.bar_beat + 1), DEMO_TEXT, 4, fa_center);
            for (var _i = 0; _i < 4; _i++) draw_circle_color(_cx - 45 + _i * 30, _cy + 130, 9, _i == _pos.bar_beat ? DEMO_HOT : DEMO_PANEL, _i == _pos.bar_beat ? DEMO_HOT : DEMO_PANEL, false);
        }
        demo_text(_cx, 470, $"{string_format(_info.bpm, 1, 2)} BPM", DEMO_TEXT, 2, fa_center);
        demo_text(_cx, 505, $"confidence {string_format(_info.confidence, 1, 2)}, grid {string_format(_info.grid_fit, 1, 2)}", DEMO_SOFT, 1.3, fa_center);
        demo_text(_cx, 530, $"{string_format(_t, 1, 1)} / {string_format(_info.duration, 1, 1)} s, beat {_pos == undefined ? -1 : _pos.beat}", DEMO_SOFT, 1.3, fa_center);
        demo_text(_cx, 555, _info.hash, DEMO_SOFT, 1.3, fa_center);
        // bands
        var _n = _info.bands, _w = 680 / _n;
        demo_box(40, 110, 700, 250, DEMO_PANEL);
        for (var _i = 0; _i < _n; _i++)
        {
            var _h = 230 * bars[_i];
            var _c = merge_color(DEMO_COOL, DEMO_HOT, _i / max(1, _n - 1));
            demo_box(50 + _i * _w, 350 - _h, _w - 4, _h, _c);
        }
        // the spectrum
        demo_box(40, 370, 700, 90, DEMO_PANEL);
        draw_set_color(DEMO_GOOD);
        for (var _i = 1; _i < 64; _i++)
            draw_line_width(40 + (_i - 1) * 11, 455 - 80 * spectrum[_i - 1], 40 + _i * 11, 455 - 80 * spectrum[_i], 2);
        draw_set_color(c_white);
        // the lanes: two seconds of onsets coming down to the line
        var _names = ["low", "mid", "high"], _colors = [DEMO_HOT, DEMO_GOOD, DEMO_COOL];
        demo_box(40, 470, 700, 230, DEMO_PANEL);
        draw_line_color(40, 670, 740, 670, DEMO_SOFT, DEMO_SOFT);
        for (var _l = 0; _l < 3; _l++)
        {
            var _x = 140 + _l * 240;
            demo_text(_x, 676, _names[_l], DEMO_SOFT, 1.2, fa_center);
            var _notes = beat_map_onsets(map, _l, _t - 0.1, _t + 2);
            for (var _k = 0; _k < array_length(_notes); _k++)
            {
                var _y = 670 - (_notes[_k].time - _t) / 2 * 190;
                if (_y < 475) continue;
                demo_box(_x - 50, _y - 5, 100, 10, _colors[_l], 0.3 + 0.7 * _notes[_k].strength);
            }
        }
    };
    static clean = function()
    {
        if (voice >= 0) audio_stop_sound(voice);
        if (stream >= 0) audio_destroy_stream(stream);
        if (road != undefined) road.destroy();
        if (job > 0) beat_job_cancel(job);
        if (map > 0) beat_map_destroy(map);
        buffer_delete(spec);
    };
}
