// The night drive: a song becomes a road. Every line across the road is a beat, the bright ones start a bar, every note reaches
// the car in the moment it sounds, and the towers are the song's 16 frequency bands. It uses only what the beat map gives:
// beat_map_position, beat_map_band, beat_map_level and beat_map_onsets. The drawing is in the shader shd_bt_road.

#macro ROAD_SPEED 17        // metres of road for a second of song
#macro ROAD_NOTES 24        // as in the shader

/// The widest picture that this graphics card draws in less than 28 ms
function road_best_width(_sizes, _draw)
{
    surface_getpixel(_draw(320), 2, 2);             // the first picture also makes the shader ready
    var _t0 = get_timer(), _s = -1;
    repeat (4) _s = _draw(480);
    surface_getpixel(_s, 2, 2);
    var _ms = (get_timer() - _t0) / 4000, _best = _sizes[0];
    for (var _i = 1; _i < array_length(_sizes); _i++) if (_ms * sqr(_sizes[_i] / 480) < 28) _best = _sizes[_i];
    return _best;
}

function road_text(_x, _y, _text, _color, _scale = 1, _align = fa_left, _font = fnt_bt, _alpha = 1)
{
    draw_set_font(_font);
    draw_set_halign(_align);
    draw_text_transformed_color(_x + 2, _y + 2, _text, _scale, _scale, 0, c_black, c_black, c_black, c_black, _alpha * 0.6);
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, _alpha);
    draw_set_halign(fa_left);
}

/// A drive over the beat map _map
function RoadDrive(_map) constructor
{
    map = _map;
    info = beat_map_info(map);
    canvas = -1;
    wide = 0;
    bands = array_create(16, 0);
    level = 0;
    pulse = 0;
    flash = 0;
    x = 0;                          // the car, across the road
    lean = 0;
    hits = 0;
    hit = { x: 0, age: 1, lane: 0 };
    seconds = 0;
    last = 0;
    u_note = array_create(ROAD_NOTES * 4, 0);

    // The notes of the road: of the three lanes, without the weakest and without two at the same moment
    notes = [];
    static collect = function()
    {
        var _all = [];
        for (var _l = 0; _l < 3; _l++)
        {
            var _o = beat_map_onsets(map, _l);
            for (var _i = 0; _i < array_length(_o); _i++) if (_o[_i].strength > 0.12) array_push(_all, { time: _o[_i].time, strength: _o[_i].strength, lane: _l });
        }
        array_sort(_all, function(_a, _b) { return sign(_a.time - _b.time); });
        var _end = -1;
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _n = _all[_i];
            if (_n.time - _end < 0.17)
            {
                var _p = notes[array_length(notes) - 1];
                if (_n.time - _p.time < 0.09 && _n.strength > _p.strength * 1.3) { _p.lane = _n.lane; _p.strength = _n.strength; }
                continue;
            }
            array_push(notes, _n);
            _end = _n.time;
        }
        // where they lie: low, middle and high notes in the left, middle and right lane, but never farther than the car can go
        var _x = 0, _t = 0;
        for (var _i = 0; _i < array_length(notes); _i++)
        {
            var _far = (notes[_i].time - _t) * 7;
            _x += clamp((notes[_i].lane - 1) * 3 - _x, -_far, _far);
            _t = notes[_i].time;
            notes[_i].x = _x;
        }
    };
    collect();
    next = 0;                       // the first note the car hasn't reached

    /// _t: the song's time, _dt: seconds since the last call
    static step = function(_t, _dt)
    {
        if (_t < last - 0.5) { next = 0; hits = 0; }         // the song starts again
        last = _t;
        seconds = _t;
        for (var _i = 0; _i < 16; _i++)
        {
            var _v = beat_map_band(map, _i, _t);
            bands[_i] = _v > bands[_i] ? lerp(bands[_i], _v, 1 - exp(-_dt * 30)) : max(_v, bands[_i] - _dt * 1.1);
        }
        level = lerp(level, beat_map_level(map, _t), 1 - exp(-_dt * 8));
        var _pos = beat_map_position(map, _t);
        if (_pos != undefined)
        {
            pulse = exp(-_pos.phase * 4.5);
            flash = _pos.bar_beat == 0 ? pulse : 0;
        }
        hit.age = min(1, hit.age + _dt * 2.6);
        var _count = array_length(notes);
        while (next < _count && notes[next].time <= _t)
        {
            hit = { x: notes[next].x, age: 0, lane: notes[next].lane };
            hits++;
            next++;
        }
        // the car goes from note to note
        var _was = x, _from = next > 0 ? notes[next - 1] : { x: 0, time: 0 };
        if (next < _count)
        {
            var _wait = max(_from.time, notes[next].time - 1);          // after a long pause it turns only in the last second
            var _k = clamp((_t - _wait) / max(0.01, notes[next].time - _wait), 0, 1);
            x = lerp(_from.x, notes[next].x, _k * _k * (3 - 2 * _k));
        }
        var _side = _dt > 0 ? clamp((x - _was) / _dt / 14, -1, 1) : 0;
        lean = lerp(lean, _side * 0.3, 1 - exp(-_dt * 12));
    };

    static bend = function(_z) { return 7 * sin(_z * 0.011) + 2.2 * sin(_z * 0.027); };    // as in the shader

    static draw_canvas = function(_pixels, _aspect = 16 / 9)
    {
        var _ph = max(8, round(_pixels / _aspect));
        if (surface_exists(canvas) && (surface_get_width(canvas) != _pixels || surface_get_height(canvas) != _ph)) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, _ph);
        var _s = shd_bt_road;
        var _set = function(_name, _a, _b, _c, _d) { shader_set_uniform_f(shader_get_uniform(shd_bt_road, _name), _a, _b, _c, _d); };
        var _z = seconds * ROAD_SPEED, _eye = _z - 6.4;
        var _heading = arctan2(bend(_z + 16) - bend(_eye), _z + 16 - _eye);
        // the notes near the car: the ones behind it are gone
        var _n = array_length(notes), _k = 0;
        for (var _i = next; _i < _n && _k < ROAD_NOTES; _i++)
        {
            if (notes[_i].time > seconds + 6) break;
            u_note[_k * 4] = notes[_i].x;
            u_note[_k * 4 + 1] = notes[_i].time * ROAD_SPEED;
            u_note[_k * 4 + 2] = max(0.1, notes[_i].strength);
            u_note[_k * 4 + 3] = notes[_i].lane;
            _k++;
        }
        for (; _k < ROAD_NOTES; _k++) u_note[_k * 4 + 2] = 0;
        var _pos = beat_map_position(map, seconds), _z0 = 0, _dz = 1000, _bar = 1;
        if (_pos != undefined && _pos.next > _pos.previous && _pos.bpm > 0)
        {
            _z0 = _pos.previous * ROAD_SPEED;
            _dz = 60 / _pos.bpm * ROAD_SPEED;
            _bar = _pos.bar_beat;
        }
        surface_set_target(canvas);
        shader_set(_s);
        _set("u_view", _aspect, _heading, -lean * 0.14, _aspect > 1.2 ? 1.75 : 1.5);
        shader_set_uniform_f(shader_get_uniform(_s, "u_eye"), bend(_eye) + x * 0.55, 2.35 + 0.03 * pulse, _eye);
        _set("u_beat", pulse, flash, level, seconds);
        _set("u_grid", _z0, _dz, _bar, 0);
        shader_set_uniform_f_array(shader_get_uniform(_s, "u_band"), bands);
        shader_set_uniform_f_array(shader_get_uniform(_s, "u_note"), u_note);
        _set("u_car", x, _z, -lean - _heading * 0.6, 0);
        _set("u_hit", hit.x, _z + 0.4, hit.age, hit.lane);
        gpu_set_blendenable(false);
        draw_primitive_begin_texture(pr_trianglestrip, -1);
        draw_vertex_texture(0, 0, 0, 0);
        draw_vertex_texture(_pixels, 0, 1, 0);
        draw_vertex_texture(0, _ph, 0, 1);
        draw_vertex_texture(_pixels, _ph, 1, 1);
        draw_primitive_end();
        gpu_set_blendenable(true);
        shader_reset();
        surface_reset_target();
        return canvas;
    };

    static draw = function(_name, _keys)
    {
        if (wide == 0) wide = global.bt_show ? 1280 : road_best_width([360, 480, 640, 800, 960, 1280], method(self, function(_p) { return draw_canvas(_p); }));
        draw_canvas(wide);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, 0, 0, DEMO_W, DEMO_H);
        gpu_set_tex_filter(true);
        road_text(36, 22, _name, #ffffff, 1);
        road_text(36, 54, _keys, #c9a8e8, 0.72);
        road_text(DEMO_W - 36, 12, string_format(info.bpm, 1, 1), #ffd070, 0.8 + 0.06 * pulse, fa_right, fnt_bt_big);
        road_text(DEMO_W - 36, 70, "beats per minute, found by GMBeat", #c9a8e8, 0.72, fa_right);
        road_text(DEMO_W - 36, DEMO_H - 50, $"{hits} notes", #ffffff, 0.9, fa_right);
        gpu_set_tex_filter(false);
    };
    static destroy = function() { if (surface_exists(canvas)) surface_free(canvas); };
}

// ---- the film: GMBEAT_SHOW=<song>,<from>,<seconds> writes 30 pictures a second to the folder show in the save folder, silently
function RoadFilm(_what) constructor
{
    var _p = string_split(_what, ",");
    index = clamp(real(_p[0]), 0, 2);
    from = array_length(_p) > 1 ? real(_p[1]) : 0;
    length = array_length(_p) > 2 ? real(_p[2]) : 20;
    player = new DemoPlayer(index, true);
    frame = -60;                    // two seconds before it, so the car and the bands are in place
    if (directory_exists("show")) directory_destroy("show");
    directory_create("show");
    static draw = function()
    {
        if (player.map <= 0) { if (player.error != "") game_end(); return; }
        if (player.road == undefined) player.road = new RoadDrive(player.map);
        var _t = max(0, from + frame / 30);
        player.road.step(_t, 1 / 30);
        if (frame >= 0)
        {
            player.road.draw(player.song.name, "every note reaches the car in the moment it sounds");
            screen_save("show/" + string_replace_all(string_format(frame, 4, 0), " ", "0") + ".png");
        }
        frame++;
        if (frame >= length * 30) game_end();
    };
}
