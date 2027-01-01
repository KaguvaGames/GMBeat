// Three small worlds that a song drives, each with its own shader: a ball that lands on every note (shd_bt_bounce), trolls that
// take one step on every beat (shd_bt_march), and a hall full of robots that jump on every beat (shd_bt_dance).
// They use only what the beat map gives: beat_map_onsets, beat_map_beat_at, beat_map_position, beat_map_band and beat_map_level.
//
// Each world is a struct with   step(time of the song, seconds since the last step)   draw_canvas(pixels)   destroy()
// and `view`, where the camera is: the demo turns it slowly, the film sets it.

#macro BOUNCE_SPEED 4.2     // metres the ball flies for a second of song
#macro BOUNCE_TILES 24      // as in the shader
#macro MARCH_STRIDE 0.9     // metres of a troll's step, as in the shader

/// What the worlds have in common: the bands, the beat, and a picture that one shader draws
function BeatScene(_map, _shader) constructor
{
    map = _map;
    info = beat_map_info(map);
    shader = _shader;
    canvas = -1;
    wide = 0;
    aspect = 16 / 9;
    bands = array_create(16, 0);
    level = 0;
    seconds = 0;
    count = 0;              // beats so far, with the part of the one that runs: 3.5 is half way from beat 3 to beat 4
    beat = 0;
    phase = 0;
    bar_beat = 0;
    pulse = 0;
    flash = 0;
    tone = 0;               // 0 or 1: the other colours
    eye = [0, 2, -6];
    look = [0, 1, 0];
    lens = 1.9;
    fixed_view = undefined; // the film's camera: a function(scene, seconds)

    static listen = function(_t, _dt)
    {
        seconds = _t;
        for (var _i = 0; _i < 16; _i++)
        {
            var _v = beat_map_band(map, _i, _t);
            bands[_i] = _v > bands[_i] ? lerp(bands[_i], _v, 1 - exp(-_dt * 30)) : max(_v, bands[_i] - _dt * 1.3);
        }
        level = lerp(level, beat_map_level(map, _t), 1 - exp(-_dt * 8));
        count = beat_map_beat_at(map, _t);
        beat = floor(count);
        phase = count - beat;
        var _pos = beat_map_position(map, _t);
        bar_beat = _pos == undefined ? 0 : _pos.bar_beat;
        pulse = exp(-phase * 4.5);
        flash = bar_beat == 0 ? pulse : 0;
    };
    static set4 = function(_name, _a, _b, _c, _d) { shader_set_uniform_f(shader_get_uniform(shader, _name), _a, _b, _c, _d); };
    static set_list = function(_name, _list) { shader_set_uniform_f_array(shader_get_uniform(shader, _name), _list); };

    /// Draws the picture, _pixels wide, into `canvas`. With _strips it is drawn in parts: no part then keeps the graphics card busy for
    /// so long that Windows gives up on it
    static draw_canvas = function(_pixels, _strips = 1)
    {
        var _ph = max(8, round(_pixels / aspect));
        if (surface_exists(canvas) && (surface_get_width(canvas) != _pixels || surface_get_height(canvas) != _ph)) surface_free(canvas);
        if (!surface_exists(canvas)) canvas = surface_create(_pixels, _ph);
        for (var _i = 0; _i < _strips; _i++)
        {
            var _a = _i / _strips, _b = (_i + 1) / _strips;
            surface_set_target(canvas);
            shader_set(shader);
            set_list("u_band", bands);
            shader_set_uniform_f(shader_get_uniform(shader, "u_eye"), eye[0], eye[1], eye[2]);
            shader_set_uniform_f(shader_get_uniform(shader, "u_look"), look[0], look[1], look[2]);
            uniforms();
            gpu_set_blendenable(false);
            draw_primitive_begin_texture(pr_trianglestrip, -1);
            draw_vertex_texture(0, _ph * _a, 0, _a);
            draw_vertex_texture(_pixels, _ph * _a, 1, _a);
            draw_vertex_texture(0, _ph * _b, 0, _b);
            draw_vertex_texture(_pixels, _ph * _b, 1, _b);
            draw_primitive_end();
            gpu_set_blendenable(true);
            shader_reset();
            surface_reset_target();
            if (_strips > 1) surface_getpixel(canvas, 1, 1);        // waits for the card
        }
        return canvas;
    };
    /// The whole page, in the size this graphics card draws fast enough
    static draw = function()
    {
        if (wide == 0) wide = road_best_width([320, 400, 480, 640, 800, 960, 1280], method(self, function(_p) { return draw_canvas(_p); }));
        draw_canvas(wide);
        gpu_set_tex_filter(true);
        draw_surface_stretched(canvas, 0, 0, DEMO_W, DEMO_H);
        gpu_set_tex_filter(false);
    };
    static destroy = function() { if (surface_exists(canvas)) surface_free(canvas); };
}

// ---------------------------------------------------------------------------------------------------- the ball

/// The level is made from the song: one tile for every note, as far away as the note is late, as high as the note's loudest band
function BounceScene(_map) : BeatScene(_map, shd_bt_bounce) constructor
{
    tiles = [];             // { time, x, top, half }: half is half of the tile's width
    at = 0;                 // the tile the ball has left
    ball = [0, 0, 0];
    flat = 0;
    middle = 2;
    u_note = array_create(BOUNCE_TILES * 4, 0);
    u_trail = array_create(40, 0);

    static bend = function(_x) { return 1.3 * sin(_x * 0.16) + 0.5 * sin(_x * 0.41); };    // as in the shader

    static build = function()
    {
        var _notes = beat_map_onsets(map, BeatLane.All), _last = -1, _pitch = [];
        for (var _i = 0; _i < array_length(_notes); _i++)
        {
            var _t = _notes[_i].time;
            if (_notes[_i].strength < 0.06 || _t - _last < 0.1) continue;
            _last = _t;
            // the middle of the loud bands: low notes left, high notes right
            var _sum = 0.000001, _mid = 0;
            for (var _k = 2; _k < 14; _k++)
            {
                var _w = power(beat_map_band(map, _k, _t + 0.03), 4) * (1 + 0.06 * (_k - 2));
                _sum += _w;
                _mid += _w * _k;
            }
            array_push(tiles, { time: _t, x: _t * BOUNCE_SPEED, top: 0, half: 0, note: _mid / _sum });
            array_push(_pitch, _mid / _sum);
        }
        array_sort(_pitch, true);
        var _n = array_length(tiles), _y = 2;
        for (var _i = 0; _i < _n; _i++)
        {
            // as high as the note's place among all notes of the song, but never farther than the ball can jump in the time
            var _tile = tiles[_i], _before = _i > 0 ? _tile.time - tiles[_i - 1].time : 1, _after = _i < _n - 1 ? tiles[_i + 1].time - _tile.time : 1;
            var _a = 0, _b = _n;
            while (_a < _b) { var _m = (_a + _b) div 2; if (_pitch[_m] < _tile.note) _a = _m + 1; else _b = _m; }
            _y += clamp(0.7 + 3.2 * _a / _n - _y, -7 * _before, 7 * _before);
            _tile.top = _y;
            _tile.half = clamp(0.42 * BOUNCE_SPEED * min(_before, _after), 0.15, 0.6);
        }
    };
    build();

    /// The tile the ball left last, at a time of the song
    static tile_at = function(_t)
    {
        var _a = 0, _b = array_length(tiles);
        while (_a < _b) { var _m = (_a + _b) div 2; if (tiles[_m].time <= _t) _a = _m + 1; else _b = _m; }
        return max(0, _a - 1);
    };
    /// Where the ball is: [x, y, z]. It is thrown from each tile so that it comes down on the next one in the moment of its note
    static ball_at = function(_t)
    {
        var _n = array_length(tiles), _x = _t * BOUNCE_SPEED;
        if (_n < 2) return [_x, 1, bend(_x)];
        var _i = min(tile_at(_t), _n - 2), _from = tiles[_i], _to = tiles[_i + 1], _long = max(0.05, _to.time - _from.time);
        var _s = clamp(_t - _from.time, 0, _long), _g = min(26, 20.8 / (_long * _long));
        _g = max(_g, 3.7 * abs(_to.top - _from.top) / (_long * _long));      // high enough to come over the edge of a tall tile
        return [_x, 0.30 + _from.top + ((_to.top - _from.top) / _long + _g * _long / 2) * _s - _g / 2 * _s * _s, bend(_x)];
    };

    static step = function(_t, _dt)
    {
        listen(_t, _dt);
        at = tile_at(_t);
        ball = ball_at(_t);
        flat = array_length(tiles) > 0 ? 0.5 * max(0, 1 - abs(_t - tiles[at].time) / 0.06) : 0;
        var _sum = 0, _n = 0;
        for (var _i = max(0, at - 5); _i < min(array_length(tiles), at + 7); _i++) { _sum += tiles[_i].top; _n++; }
        if (_n > 0) middle = _dt > 0 ? lerp(middle, _sum / _n, 1 - exp(-_dt * 2)) : middle;
        for (var _i = 0; _i < 10; _i++)
        {
            var _b = ball_at(_t - _i * 0.022 - 0.01);
            u_trail[_i * 4] = _b[0]; u_trail[_i * 4 + 1] = _b[1]; u_trail[_i * 4 + 2] = _b[2]; u_trail[_i * 4 + 3] = 0.8 * (1 - _i / 10);
        }
        // the camera beside the row, now a little behind the ball, now a little in front
        if (fixed_view == undefined) orbit(-0.62 + 0.42 * sin(_t * 0.17), 7.2 + 0.9 * sin(_t * 0.23), 2.2, 2);
        else fixed_view(self, _t);
    };
    /// Camera: the angle round the ball, how far, how high, and how far in front of the ball it looks
    static orbit = function(_angle, _far, _high, _ahead)
    {
        eye = [ball[0] + sin(_angle) * _far, max(0.5, middle + _high), ball[2] * 0.5 - cos(_angle) * _far];
        look = [ball[0] + _ahead, middle - 0.3, ball[2] * 0.5 + 0.3];
    };
    static uniforms = function()
    {
        var _n = array_length(tiles), _from = at - 9;
        for (var _k = 0; _k < BOUNCE_TILES; _k++)
        {
            var _i = _from + _k, _ok = _i >= 0 && _i < _n;
            u_note[_k * 4] = _ok ? tiles[_i].x : 0;
            u_note[_k * 4 + 1] = _ok ? tiles[_i].top : 0;
            u_note[_k * 4 + 2] = _ok ? tiles[_i].half : 0;
            u_note[_k * 4 + 3] = _ok ? seconds - tiles[_i].time : -1;
        }
        set_list("u_note", u_note);
        set_list("u_trail", u_trail);
        set4("u_view", aspect, seconds, lens, tone);
        set4("u_ball", ball[0], ball[1], ball[2], flat);
        set4("u_beat", pulse, flash, level, 0);
    };
}

// ---------------------------------------------------------------------------------------------------- the trolls

/// One step for every beat, one step of the king for every bar. The feet come down in the moment of the beat
function MarchScene(_map) : BeatScene(_map, shd_bt_march) constructor
{
    lens = 2;
    step_part = 0;
    king = 0;
    king_part = 0;
    hop = 0;
    place = 0;              // where the gnome is, without the stops: for the camera
    bar_at = 0;
    var _first = beat_map_position(map, beat_map_beat_time(map, 0) + 0.001);
    if (_first != undefined) bar_at = (4 - _first.bar_beat) mod 4;     // the first beat that starts a bar

    static step = function(_t, _dt)
    {
        listen(_t, _dt);
        var _e = clamp((phase - 0.45) / 0.55, 0, 1);
        step_part = _e * _e * (3 - 2 * _e);
        var _bars = (count - bar_at) / 4;
        king = floor(_bars);
        _e = clamp((_bars - king - 0.55) / 0.45, 0, 1);
        king_part = _e * _e * (3 - 2 * _e);
        hop = max(0, hop - _dt * 3);
        place = (count - 0.23) * MARCH_STRIDE;
        if (fixed_view == undefined)
        {
            var _k = 0.5 + 0.5 * sin(_t * 0.13);
            _k = _k * _k * (3 - 2 * _k);
            camera(lerp(-3.0, 1.9, _k), lerp(1.3, 0.75, _k), lerp(-6.4, -3.7, _k), lerp(-3.0, -2.3, _k), lerp(1.6, 1.6, _k), lerp(0, 1.2, _k));
        }
        else fixed_view(self, _t);
    };
    static camera = function(_x, _y, _z, _lx, _ly, _lz) { eye = [place + _x, _y, _z]; look = [place + _lx, _ly, _lz]; };
    static uniforms = function()
    {
        set4("u_view", aspect, seconds, lens, tone);
        set4("u_step", beat, step_part, king, king_part);
        set4("u_beat", pulse, flash, level, 4 * hop * (1 - hop) * 0.6);
    };
}

// ---------------------------------------------------------------------------------------------------- the robots

/// They land on every beat; the beams of light turn on every beat too, the floor shows the notes
function DanceScene(_map) : BeatScene(_map, shd_bt_dance) constructor
{
    notes = beat_map_onsets(map, BeatLane.All);
    note_age = 10;
    note_strength = 0;
    next = 0;
    static step = function(_t, _dt)
    {
        if (_t < seconds - 0.5) next = 0;       // the song starts again
        listen(_t, _dt);
        note_age += _dt;
        while (next < array_length(notes) && notes[next].time <= _t)
        {
            if (notes[next].strength > 0.2) { note_age = _t - notes[next].time; note_strength = 0.4 + 0.6 * notes[next].strength; }
            next++;
        }
        if (fixed_view == undefined)
        {
            var _a = _t * 0.11;
            eye = [3.2 * sin(_a), 2.2 + 1.2 * sin(_a * 1.7), -5.6 - 1.0 * cos(_a * 1.3)];
            look = [0.6 * sin(_a * 0.7), 1.3, 4.5];
        }
        else fixed_view(self, _t);
    };
    static uniforms = function()
    {
        set4("u_view", aspect, seconds, lens, tone);
        set4("u_beat", pulse, flash, level, note_age);
        set4("u_count", beat, phase, bar_beat, note_strength);
    };
}
