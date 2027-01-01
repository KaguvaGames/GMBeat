// The demo: a song plays and its beat map drives the pages. Menu: the night drive (scr_bt_road), a ball that lands on every note, trolls
// that step on every beat, robots that jump on every beat (scr_bt_scenes), and the numbers: bands, a spectrum, a ring that pulses on every
// beat and flashes on every bar, and the onsets of three lanes that come down to a line as the notes of a rhythm game would.
// Keys: M the menu, TAB the next page, 1 to 6 another song, SPACE pause, ENTER or a touch: play along on the beat. The autotest is in scr_bt_tests.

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

/// The songs of the demo. The first three are CC0, the others are old enough to belong to everybody and were played for this demo (see
/// THIRD_PARTY_NOTICES). low and high: between which tempos GMBeat looks
function demo_songs()
{
    return [
        { file: "gmbeat_songs/sherwood.ogg", name: "Sherwood - zesona", low: 70, high: 180 },
        { file: "gmbeat_songs/zeal_soul.ogg", name: "Zeal Soul - zesona", low: 100, high: 180 },
        { file: "gmbeat_songs/komiku_friends.mp3", name: "Friends, 2018 - Komiku", low: 60, high: 110 },
        { file: "gmbeat_songs/turkish_march.ogg", name: "Turkish March - Mozart", low: 70, high: 180 },
        { file: "gmbeat_songs/mountain_king.ogg", name: "In the Hall of the Mountain King - Grieg", low: 70, high: 180 },
        { file: "gmbeat_songs/maple_leaf.ogg", name: "Maple Leaf Rag - Joplin", low: 70, high: 180 }
    ];
}

/// The pages of the demo and the song each one starts with. fast: with twice the beats, for a faster game
function demo_pages()
{
    return [
        { id: "road", name: "Night drive", text: "every note reaches the car in the moment it sounds", song: 0 },
        { id: "bounce", name: "The ball", text: "one tile for every note of the song", song: 3 },
        { id: "march", name: "The trolls", text: "one step on every beat, also when the song gets faster", song: 4 },
        { id: "dance", name: "The dance", text: "a hall of robots that land on every beat", song: 1 },
        { id: "numbers", name: "The numbers", text: "bands, spectrum, tempo and three lanes of notes", song: 2 }
    ];
}
function demo_make_page(_id, _map)
{
    switch (_id)
    {
        case "road": return new RoadDrive(_map);
        case "bounce": return new BounceScene(_map);
        case "march": return new MarchScene(_map);
        case "dance": return new DanceScene(_map);
    }
    return undefined;
}

/// The menu. Returns the number of the page that was chosen, or -1
function demo_menu()
{
    static mark = 0;
    var _p = demo_pages(), _n = array_length(_p), _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _got = -1;
    demo_box(0, 0, DEMO_W, DEMO_H, DEMO_BACK);
    road_text(DEMO_W / 2, 50, "GMBeat " + beat_get_version(), DEMO_HOT, 0.8, fa_center, fnt_bt_big);
    road_text(DEMO_W / 2, 130, "It hears the beat, the tempo and the notes of a song. The pages follow them.", DEMO_SOFT, 0.9, fa_center);
    mark = clamp(mark + keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up), 0, _n - 1);
    for (var _i = 0; _i < _n; _i++)
    {
        var _y = 200 + _i * 92, _over = _mx > 290 && _mx < 990 && _my >= _y && _my < _y + 80;
        if (_over && device_mouse_check_button_pressed(0, mb_left)) { mark = _i; _got = _i; }
        demo_box(290, _y, 700, 80, mark == _i ? #2b4a6e : (_over ? #25344c : DEMO_PANEL));
        demo_box(290, _y, 6, 80, mark == _i ? DEMO_HOT : DEMO_COOL);
        road_text(320, _y + 8, _p[_i].name, DEMO_TEXT, 1.05);
        road_text(320, _y + 44, _p[_i].text, DEMO_SOFT, 0.78);
    }
    if (keyboard_check_pressed(vk_enter)) _got = mark;
    return _got;
}

/// One song: its analysis, its sound, and the pictures of it. Without sound (the autotest) it counts time by itself
function DemoPlayer(_index, _silent, _fast = false, _page = "numbers") constructor
{
    var _songs = demo_songs();
    song = _songs[_index];
    silent = _silent;
    map = 0;
    job = beat_analyse_file(song.file, beat_options({ min_bpm: _fast ? 90 : song.low, max_bpm: _fast ? 200 : song.high }), method(self, function(_r)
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
    page = _page;
    scene = undefined;      // the world of the page, when it has one
    hits = 0;               // notes and beats in a row that the player met
    judged = -1;            // seconds since the last touch
    verdict = "";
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
        if (!paused) clock += _dt;
        var _info = beat_map_info(map);
        if (clock > _info.duration) clock = 0;
        var _t = time();
        pulse.update(_t);
        if (page != "numbers")
        {
            if (scene == undefined) scene = demo_make_page(page, map);
            scene.step(_t, paused ? 0 : _dt);
        }
        if (judged >= 0) judged += _dt;
        if (!silent && !paused && (keyboard_check_pressed(vk_enter) || (device_mouse_check_button_pressed(0, mb_left) && device_mouse_y_to_gui(0) > 110))) play_along(_t);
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
    /// The player touched the screen: how far was it from the nearest beat (or note, where the page shows notes)?
    static play_along = function(_t)
    {
        var _lane = page == "bounce" || page == "road", _far = 1;
        if (_lane)
        {
            var _list = page == "bounce" ? scene.tiles : scene.notes;
            for (var _i = 0; _i < array_length(_list); _i++) if (abs(_list[_i].time - _t) < abs(_far)) _far = _list[_i].time - _t;
        }
        else
        {
            var _b = round(beat_map_beat_at(map, _t));
            if (_b >= 0 && _b < beat_map_beat_count(map)) _far = beat_map_beat_time(map, _b) - _t;
        }
        judged = 0;
        if (abs(_far) < 0.11) { hits++; verdict = abs(_far) < 0.05 ? "Perfect" : "Good"; if (page == "march") scene.hop = 1; }
        else { hits = 0; verdict = _far > 0 ? "Too early" : "Too late"; }
    };
    static draw = function()
    {
        if (page != "numbers" && scene != undefined)
        {
            scene.draw();
            road_text(170, 22, song.name, #ffffff, 1);
            road_text(170, 54, "1 to 6: songs     SPACE: pause     TAB: next page     ENTER or touch: play along", #d8c8ea, 0.72);
            road_text(DEMO_W - 36, 12, string_format(scene.info.bpm, 1, 1), #ffd070, 0.8 + 0.06 * pulse.pulse, fa_right, fnt_bt_big);
            road_text(DEMO_W - 36, 70, "beats per minute, found by GMBeat", #d8c8ea, 0.72, fa_right);
            if (page == "road") road_text(DEMO_W - 36, DEMO_H - 50, $"{scene.hits} notes", #ffffff, 0.9, fa_right);
            draw_verdict();
            return;
        }
        demo_box(0, 0, DEMO_W, DEMO_H, DEMO_BACK);
        demo_text(170, 24, "GMBeat " + beat_get_version(), DEMO_HOT, 2);
        demo_text(170, 60, song.name + "   (1 to 6: songs, SPACE: pause, TAB: next page)", DEMO_SOFT);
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
        draw_verdict();
    };
    static draw_verdict = function()
    {
        if (judged < 0 || judged > 0.7) return;
        var _good = hits > 0, _a = 1 - sqr(judged / 0.7);
        road_text(DEMO_W / 2, 150 - 30 * judged, verdict, _good ? #ffe27a : #ff9a9a, 0.9 + 0.3 * exp(-judged * 14), fa_center, fnt_bt_big, _a);
        if (hits > 1) road_text(DEMO_W / 2, 232 - 30 * judged, $"{hits} in a row", #ffffff, 1, fa_center, fnt_bt, _a);
    };
    static clean = function()
    {
        if (voice >= 0) audio_stop_sound(voice);
        if (stream >= 0) audio_destroy_stream(stream);
        if (scene != undefined) scene.destroy();
        if (job > 0) beat_job_cancel(job);
        if (map > 0) beat_map_destroy(map);
        buffer_delete(spec);
    };
}
