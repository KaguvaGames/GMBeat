// The demo's films. GMBEAT_SHOW=<take> writes every picture of a take as raw RGBA, 1920 x 1080, into the folder gmbeat_show of the
// save folder, with the times of the beats and notes that GMBeat found beside them (gmbeat_take.txt). Nothing is played: the sound
// is the same seconds of the song file, added later. Time is counted in pictures, so a slow computer makes the same film.
// GMBEAT_STILLS=<second,second,...>: only these pictures, as PNG files. GMBEAT_FINE=<number>: pictures drawn this many times larger.

function film_takes()
{
    return {
        // ---- the ball
        bounce: { song: 3, page: "bounce", from: 20.6, length: 11, tone: 0, view: function(_s, _t)
        {
            var _k = clamp((_t - 20.6) / 11, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _s.orbit(lerp(-0.66, 0.2, _k), lerp(5.6, 7.4, _k), lerp(1.9, 2.4, _k), lerp(1.7, 1.0, _k));
        } },
        rag: { song: 5, page: "bounce", from: 19.5, length: 10, tone: 1, view: function(_s, _t)
        {
            var _k = clamp((_t - 19.5) / 10, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _s.orbit(lerp(0.7, -0.7, _k), lerp(7.3, 5.9, _k), lerp(1.3, 2.1, _k), lerp(0.2, 1.9, _k));
        } },
        // ---- the trolls: a slow piece, and a fast one
        march: { song: 4, page: "march", from: 24.9, length: 11, tone: 0, view: function(_s, _t)
        {
            var _k = clamp((_t - 24.9) / 11, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _s.camera(lerp(-3.3, 1.7, _k), lerp(1.35, 0.7, _k), lerp(-6.4, -3.5, _k), lerp(-3.3, -2.4, _k), 1.6, lerp(0, 1.1, _k));
        } },
        run: { song: 5, fast: true, page: "march", from: 39.3, length: 9, tone: 0.9, view: function(_s, _t)
        {
            var _k = clamp((_t - 39.3) / 9, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _s.camera(lerp(2.4, -3.0, _k), lerp(0.7, 1.5, _k), lerp(-3.6, -7.2, _k), lerp(-2.2, -3.2, _k), lerp(1.7, 1.9, _k), lerp(1.3, 0, _k));
        } },
        // ---- the robots
        dance: { song: 1, page: "dance", from: 13.7, length: 11, tone: 0, view: function(_s, _t)
        {
            var _k = clamp((_t - 13.7) / 11, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _s.eye = [lerp(0.9, -2.6, _k), lerp(1.0, 3.9, _k), lerp(-4.1, -8.0, _k)];
            _s.look = [lerp(0.2, 0.3, _k), lerp(1.75, 0.9, _k), 4.5];
        } },
        pink: { song: 2, page: "dance", from: 32.0, length: 10, tone: 1, view: function(_s, _t)
        {
            var _k = clamp((_t - 32.0) / 10, 0, 1);
            _s.eye = [lerp(4.4, -3.6, _k), 1.9 + 0.5 * sin(_k * 3), -4.6 - 0.9 * sin(_k * pi)];
            _s.look = [lerp(-0.6, 0.6, _k), 1.45, 4.5];
        } },
        // ---- the road
        drive: { song: 0, page: "road", from: 12.0, length: 10, tone: 0, view: undefined },
        green: { song: 2, page: "road", from: 20.0, length: 10, tone: 1, view: function(_s, _t)
        {
            var _k = clamp((_t - 20) / 10, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _s.cam_side = lerp(-2.6, 2.2, _k); _s.cam_up = lerp(-1.3, 0.9, _k); _s.cam_back = lerp(-1.2, 1.6, _k); _s.cam_turn = lerp(0.34, -0.24, _k);
        } }
    };
}

function BeatFilm(_name) constructor
{
    static WIDE = 1920;
    static HIGH = 1080;
    static FPS = 60;
    name = _name;
    take = struct_get(film_takes(), _name);
    if (take == undefined) { show_debug_message("film: no take " + _name); game_end(); return; }
    var _stills = environment_get_variable("GMBEAT_STILLS"), _fine = environment_get_variable("GMBEAT_FINE");
    stills = [];
    if (_stills != "")
    {
        var _list = string_split(_stills, ",");
        for (var _i = 0; _i < array_length(_list); _i++) array_push(stills, real(_list[_i]));
    }
    fine = _fine == "" ? 1.5 : real(_fine);
    player = new DemoPlayer(take.song, true, take[$ "fast"] ?? false);
    scene = undefined;
    frame = -2 * FPS;               // two seconds before it, so that everything is in place
    total = round(take.length * FPS);
    small = -1;
    bytes = buffer_create(WIDE * HIGH * 4, buffer_fixed, 1);
    t0 = 0;
    if (directory_exists("gmbeat_show")) directory_destroy("gmbeat_show");
    directory_create("gmbeat_show");

    static start = function()
    {
        scene = demo_make_page(take.page, player.map);
        scene.tone = take.tone;
        scene.fixed_view = take.view;
        scene.aspect = WIDE / HIGH;
        // what GMBeat found in these seconds
        var _f = file_text_open_write("gmbeat_take.txt"), _i = beat_map_info(player.map);
        file_text_write_string(_f, $"take {name}\nsong {player.song.file}\nfrom {take.from}\nlength {take.length}\nbpm {_i.bpm}\n");
        var _beats = beat_map_beats(player.map), _text = "beats";
        for (var _k = 0; _k < array_length(_beats); _k++) if (_beats[_k] >= take.from && _beats[_k] < take.from + take.length) _text += " " + string_format(_beats[_k] - take.from, 1, 3);
        file_text_write_string(_f, _text + "\n");
        _text = "events";
        var _list = take.page == "bounce" ? scene.tiles : (take.page == "road" ? scene.notes : []);
        for (var _k = 0; _k < array_length(_list); _k++) if (_list[_k].time >= take.from && _list[_k].time < take.from + take.length) _text += " " + string_format(_list[_k].time - take.from, 1, 3);
        file_text_write_string(_f, _text + "\n");
        file_text_close(_f);
        t0 = current_time;
    };
    static number = function(_i) { return string_replace_all(string_format(_i, 4, 0), " ", "0"); };
    static picture = function(_file)
    {
        scene.draw_canvas(round(WIDE * fine), 6);
        if (!surface_exists(small)) small = surface_create(WIDE, HIGH);
        surface_set_target(small);
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        draw_surface_stretched(scene.canvas, 0, 0, WIDE, HIGH);
        gpu_set_tex_filter(false);
        gpu_set_blendenable(true);
        surface_reset_target();
        if (array_length(stills) > 0) { surface_save(small, _file + ".png"); return; }
        buffer_get_surface(bytes, small, 0);
        buffer_save(bytes, _file + ".raw");
    };
    static draw = function()
    {
        draw_clear(c_black);
        if (take == undefined) return;
        if (player.map <= 0) { if (player.error != "") { show_debug_message("film: " + player.error); game_end(); } return; }
        if (scene == undefined) start();
        var _until = get_timer() + 200000;
        while (get_timer() < _until)
        {
            if (frame >= total)
            {
                show_debug_message($"film: {name} {total} pictures, {(current_time - t0) / 1000} s");
                frame = -1000000;
                take = undefined;
                game_end();
                return;
            }
            var _t = take.from + frame / FPS;
            scene.step(max(0, _t), 1 / FPS);
            if (frame >= 0)
            {
                if (array_length(stills) == 0) { picture("gmbeat_show/" + number(frame)); frame++; break; }
                for (var _i = 0; _i < array_length(stills); _i++) if (round(stills[_i] * FPS) == frame) picture("gmbeat_show/" + name + "_" + number(frame));
            }
            frame++;
        }
        if (surface_exists(small)) draw_surface_stretched(small, 0, 0, DEMO_W, DEMO_H);
    };
}
