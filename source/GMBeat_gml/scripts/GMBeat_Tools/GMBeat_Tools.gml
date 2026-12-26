// GMBeat: what is easier in GML than in C++. The functions of the extension itself are in GMBeat_API.

/// @func beat_analyse_file(filename, [options], [callback])
/// @desc Analyses an included file or a saved one (WAV, FLAC, MP3, OGG). Returns a job number, or a BeatError (beat_last_error)
/// @param {String} _filename
/// @param {Struct.BeatOptions} [_options]
/// @param {Function} [_callback] callback(BeatResult)
function beat_analyse_file(_filename, _options = undefined, _callback = undefined)
{
    var _b = file_exists(_filename) ? buffer_load(_filename) : -1;
    // Linux and iPhone: the runner writes included files in small letters
    if (_b < 0 && file_exists(string_lower(_filename))) _b = buffer_load(string_lower(_filename));
    if (_b < 0) _b = buffer_create(1, buffer_fixed, 1); // fails with a clear message
    var _job = beat_analyse_buffer(_b, 0, buffer_get_size(_b), _options, _callback);
    buffer_delete(_b);
    return _job;
}

/// @func beat_map_beats(map)
/// @desc All beat times of a map, in seconds
function beat_map_beats(_map)
{
    var _n = beat_map_beat_count(_map), _a = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _a[_i] = beat_map_beat_time(_map, _i);
    return _a;
}

/// @func beat_map_onsets(map, lane, [from], [to])
/// @desc Onsets of one lane between two times as an array of { time, strength }: the notes of a rhythm game
function beat_map_onsets(_map, _lane, _from = 0, _to = infinity)
{
    var _a = [], _n = beat_map_onset_count(_map, _lane);
    for (var _i = beat_map_onset_next(_map, _lane, _from); _i < _n; _i++)
    {
        var _t = beat_map_onset_time(_map, _lane, _i);
        if (_t > _to) break;
        array_push(_a, { time: _t, strength: beat_map_onset_strength(_map, _lane, _i) });
    }
    return _a;
}

/// @func beat_map_save(map, filename, [levels])
/// @desc Writes beat_map_to_json into a file. Returns true if it worked
function beat_map_save(_map, _filename, _levels = false)
{
    var _text = beat_map_to_json(_map, _levels);
    if (_text == "") return false;
    var _b = buffer_create(string_byte_length(_text), buffer_fixed, 1);
    buffer_write(_b, buffer_text, _text);
    buffer_save(_b, _filename);
    buffer_delete(_b);
    return true;
}

/// @func beat_map_load(filename)
/// @desc A map from beat_map_save. Returns its number, or a BeatError
function beat_map_load(_filename)
{
    if (!file_exists(_filename)) return beat_map_from_json("");
    var _b = buffer_load(_filename);
    var _text = buffer_read(_b, buffer_text);
    buffer_delete(_b);
    return beat_map_from_json(_text);
}

/// @func BeatPulse(map)
/// @desc Follows a playing song: call .update(seconds) each step with the song's position (audio_sound_get_track_position).
/// .beat is true in the step a beat passed, .bar in the step a bar started, .pulse goes from 1 on a beat down to 0
function BeatPulse(_map) constructor
{
    map = _map;
    last = -1;
    beat = false;
    bar = false;
    pulse = 0;
    position = undefined;
    static update = function(_seconds)
    {
        position = beat_map_position(map, _seconds);
        beat = false;
        bar = false;
        if (position == undefined) return;
        if (position.beat != last && position.beat >= 0)
        {
            beat = last >= 0 || position.phase < 0.25; // not when it starts in the middle of a beat
            bar = beat && position.bar_beat == 0;
            last = position.beat;
        }
        pulse = position.beat >= 0 ? power(1 - position.phase, 3) : 0;
    };
}

/// @func beat_options(fields)
/// @desc A BeatOptions from a plain struct: beat_analyse_file(file, beat_options({ max_bpm: 200, pitch: true }))
function beat_options(_fields)
{
    var _o = new BeatOptions(), _names = struct_get_names(_fields);
    for (var _i = 0; _i < array_length(_names); _i++) _o[$ _names[_i]] = _fields[$ _names[_i]];
    return _o;
}

/// @func beat_live_options(fields)
/// @desc A BeatLiveOptions from a plain struct
function beat_live_options(_fields)
{
    var _o = new BeatLiveOptions(), _names = struct_get_names(_fields);
    for (var _i = 0; _i < array_length(_names); _i++) _o[$ _names[_i]] = _fields[$ _names[_i]];
    return _o;
}
