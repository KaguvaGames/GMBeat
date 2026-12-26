// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum BeatError
{
    Ok = 0,
    NoHandle = -1,
    InvalidArgument = -2,
    Failed = -3,
    NoAudio = -4,
    Cancelled = -5
}

enum BeatFormat
{
    Int16 = 0,
    Float32 = 1
}

enum BeatLane
{
    Low = 0,
    Mid = 1,
    High = 2,
    All = 3
}

enum BeatLiveEventType
{
    Onset = 0,
    Beat = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.BeatOptions}
 */
function BeatOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2574311845;

    self.min_bpm = undefined;
    self.max_bpm = undefined;
    self.keep_audio = undefined;
    self.pitch = undefined;
    self.bands = undefined;
    self.sensitivity = undefined;

}

/**
 * @returns {Struct.BeatResult}
 */
function BeatResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2938785060;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.map = undefined;
    self.job = undefined;
    self.seconds = undefined;

}

/**
 * @returns {Struct.BeatInfo}
 */
function BeatInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3113174533;

    self.duration = undefined;
    self.bpm = undefined;
    self.confidence = undefined;
    self.grid_fit = undefined;
    self.period = undefined;
    self.offset = undefined;
    self.downbeat = undefined;
    self.beats = undefined;
    self.onsets = undefined;
    self.bands = undefined;
    self.has_audio = undefined;
    self.has_pitch = undefined;
    self.kind = undefined;
    self.source_rate = undefined;
    self.source_channels = undefined;
    self.hash = undefined;

}

/**
 * @returns {Struct.BeatPosition}
 */
function BeatPosition() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2740944138;

    self.beat = undefined;
    self.phase = undefined;
    self.bar_beat = undefined;
    self.previous = undefined;
    self.next = undefined;
    self.bpm = undefined;

}

/**
 * @returns {Struct.BeatPitch}
 */
function BeatPitch() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 559314865;

    self.hz = undefined;
    self.midi = undefined;
    self.cents = undefined;
    self.note = undefined;
    self.confidence = undefined;

}

/**
 * @returns {Struct.BeatLiveOptions}
 */
function BeatLiveOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 407639147;

    self.min_bpm = undefined;
    self.max_bpm = undefined;
    self.bands = undefined;
    self.sensitivity = undefined;

}

/**
 * @returns {Struct.BeatLiveEvent}
 */
function BeatLiveEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4238400333;

    self.type = undefined;
    self.lane = undefined;
    self.strength = undefined;
    self.time = undefined;
    self.count = undefined;
    self.value = undefined;
    self.live = undefined;

}

/**
 * @returns {Struct.BeatLiveState}
 */
function BeatLiveState() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4018098080;

    self.time = undefined;
    self.bpm = undefined;
    self.confidence = undefined;
    self.beats = undefined;
    self.phase = undefined;
    self.onsets = undefined;
    self.level = undefined;
    self.last_onset = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __BeatOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: min_bpm, type: optional<Float64>
        if (is_undefined(self.min_bpm))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_bpm)) show_error($"{_where} :: self.min_bpm expected number", true);
            buffer_write(_buffer, buffer_f64, self.min_bpm);
        }

        // field: max_bpm, type: optional<Float64>
        if (is_undefined(self.max_bpm))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_bpm)) show_error($"{_where} :: self.max_bpm expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_bpm);
        }

        // field: keep_audio, type: optional<Bool>
        if (is_undefined(self.keep_audio))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.keep_audio)) show_error($"{_where} :: self.keep_audio expected bool", true);
            buffer_write(_buffer, buffer_bool, self.keep_audio);
        }

        // field: pitch, type: optional<Bool>
        if (is_undefined(self.pitch))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.pitch)) show_error($"{_where} :: self.pitch expected bool", true);
            buffer_write(_buffer, buffer_bool, self.pitch);
        }

        // field: bands, type: optional<Int32>
        if (is_undefined(self.bands))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bands)) show_error($"{_where} :: self.bands expected number", true);
            buffer_write(_buffer, buffer_s32, self.bands);
        }

        // field: sensitivity, type: optional<Float64>
        if (is_undefined(self.sensitivity))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sensitivity)) show_error($"{_where} :: self.sensitivity expected number", true);
            buffer_write(_buffer, buffer_f64, self.sensitivity);
        }

    }
}

/**
 * @func __BeatOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatOptions}
 * @ignore
 */
function __BeatOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatOptions();
    with (_inst)
    {
        // field: min_bpm, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_bpm = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.min_bpm = undefined;
        }

        // field: max_bpm, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_bpm = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_bpm = undefined;
        }

        // field: keep_audio, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.keep_audio = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.keep_audio = undefined;
        }

        // field: pitch, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.pitch = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.pitch = undefined;
        }

        // field: bands, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bands = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.bands = undefined;
        }

        // field: sensitivity, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sensitivity = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sensitivity = undefined;
        }

    }

    return _inst;
}

/**
 * @func __BeatResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: map, type: Float64
        if (!is_numeric(self.map)) show_error($"{_where} :: self.map expected number", true);
        buffer_write(_buffer, buffer_f64, self.map);

        // field: job, type: Float64
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_f64, self.job);

        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

    }
}

/**
 * @func __BeatResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatResult}
 * @ignore
 */
function __BeatResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: map, type: Float64
        self.map = buffer_read(_buffer, buffer_f64);

        // field: job, type: Float64
        self.job = buffer_read(_buffer, buffer_f64);

        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __BeatInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: duration, type: Float64
        if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
        buffer_write(_buffer, buffer_f64, self.duration);

        // field: bpm, type: Float64
        if (!is_numeric(self.bpm)) show_error($"{_where} :: self.bpm expected number", true);
        buffer_write(_buffer, buffer_f64, self.bpm);

        // field: confidence, type: Float64
        if (!is_numeric(self.confidence)) show_error($"{_where} :: self.confidence expected number", true);
        buffer_write(_buffer, buffer_f64, self.confidence);

        // field: grid_fit, type: Float64
        if (!is_numeric(self.grid_fit)) show_error($"{_where} :: self.grid_fit expected number", true);
        buffer_write(_buffer, buffer_f64, self.grid_fit);

        // field: period, type: Float64
        if (!is_numeric(self.period)) show_error($"{_where} :: self.period expected number", true);
        buffer_write(_buffer, buffer_f64, self.period);

        // field: offset, type: Float64
        if (!is_numeric(self.offset)) show_error($"{_where} :: self.offset expected number", true);
        buffer_write(_buffer, buffer_f64, self.offset);

        // field: downbeat, type: Int32
        if (!is_numeric(self.downbeat)) show_error($"{_where} :: self.downbeat expected number", true);
        buffer_write(_buffer, buffer_s32, self.downbeat);

        // field: beats, type: Int32
        if (!is_numeric(self.beats)) show_error($"{_where} :: self.beats expected number", true);
        buffer_write(_buffer, buffer_s32, self.beats);

        // field: onsets, type: Int32
        if (!is_numeric(self.onsets)) show_error($"{_where} :: self.onsets expected number", true);
        buffer_write(_buffer, buffer_s32, self.onsets);

        // field: bands, type: Int32
        if (!is_numeric(self.bands)) show_error($"{_where} :: self.bands expected number", true);
        buffer_write(_buffer, buffer_s32, self.bands);

        // field: has_audio, type: Bool
        if (!is_bool(self.has_audio)) show_error($"{_where} :: self.has_audio expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_audio);

        // field: has_pitch, type: Bool
        if (!is_bool(self.has_pitch)) show_error($"{_where} :: self.has_pitch expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_pitch);

        // field: kind, type: String
        if (!is_string(self.kind)) show_error($"{_where} :: self.kind expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.kind));
        buffer_write(_buffer, buffer_string, self.kind);

        // field: source_rate, type: Int32
        if (!is_numeric(self.source_rate)) show_error($"{_where} :: self.source_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.source_rate);

        // field: source_channels, type: Int32
        if (!is_numeric(self.source_channels)) show_error($"{_where} :: self.source_channels expected number", true);
        buffer_write(_buffer, buffer_s32, self.source_channels);

        // field: hash, type: String
        if (!is_string(self.hash)) show_error($"{_where} :: self.hash expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.hash));
        buffer_write(_buffer, buffer_string, self.hash);

    }
}

/**
 * @func __BeatInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatInfo}
 * @ignore
 */
function __BeatInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatInfo();
    with (_inst)
    {
        // field: duration, type: Float64
        self.duration = buffer_read(_buffer, buffer_f64);

        // field: bpm, type: Float64
        self.bpm = buffer_read(_buffer, buffer_f64);

        // field: confidence, type: Float64
        self.confidence = buffer_read(_buffer, buffer_f64);

        // field: grid_fit, type: Float64
        self.grid_fit = buffer_read(_buffer, buffer_f64);

        // field: period, type: Float64
        self.period = buffer_read(_buffer, buffer_f64);

        // field: offset, type: Float64
        self.offset = buffer_read(_buffer, buffer_f64);

        // field: downbeat, type: Int32
        self.downbeat = buffer_read(_buffer, buffer_s32);

        // field: beats, type: Int32
        self.beats = buffer_read(_buffer, buffer_s32);

        // field: onsets, type: Int32
        self.onsets = buffer_read(_buffer, buffer_s32);

        // field: bands, type: Int32
        self.bands = buffer_read(_buffer, buffer_s32);

        // field: has_audio, type: Bool
        self.has_audio = bool(buffer_read(_buffer, buffer_bool));

        // field: has_pitch, type: Bool
        self.has_pitch = bool(buffer_read(_buffer, buffer_bool));

        // field: kind, type: String
        buffer_read(_buffer, buffer_u32);
        self.kind = buffer_read(_buffer, buffer_string);

        // field: source_rate, type: Int32
        self.source_rate = buffer_read(_buffer, buffer_s32);

        // field: source_channels, type: Int32
        self.source_channels = buffer_read(_buffer, buffer_s32);

        // field: hash, type: String
        buffer_read(_buffer, buffer_u32);
        self.hash = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __BeatPosition_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatPosition} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatPosition_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: beat, type: Int32
        if (!is_numeric(self.beat)) show_error($"{_where} :: self.beat expected number", true);
        buffer_write(_buffer, buffer_s32, self.beat);

        // field: phase, type: Float64
        if (!is_numeric(self.phase)) show_error($"{_where} :: self.phase expected number", true);
        buffer_write(_buffer, buffer_f64, self.phase);

        // field: bar_beat, type: Int32
        if (!is_numeric(self.bar_beat)) show_error($"{_where} :: self.bar_beat expected number", true);
        buffer_write(_buffer, buffer_s32, self.bar_beat);

        // field: previous, type: Float64
        if (!is_numeric(self.previous)) show_error($"{_where} :: self.previous expected number", true);
        buffer_write(_buffer, buffer_f64, self.previous);

        // field: next, type: Float64
        if (!is_numeric(self.next)) show_error($"{_where} :: self.next expected number", true);
        buffer_write(_buffer, buffer_f64, self.next);

        // field: bpm, type: Float64
        if (!is_numeric(self.bpm)) show_error($"{_where} :: self.bpm expected number", true);
        buffer_write(_buffer, buffer_f64, self.bpm);

    }
}

/**
 * @func __BeatPosition_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatPosition}
 * @ignore
 */
function __BeatPosition_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatPosition();
    with (_inst)
    {
        // field: beat, type: Int32
        self.beat = buffer_read(_buffer, buffer_s32);

        // field: phase, type: Float64
        self.phase = buffer_read(_buffer, buffer_f64);

        // field: bar_beat, type: Int32
        self.bar_beat = buffer_read(_buffer, buffer_s32);

        // field: previous, type: Float64
        self.previous = buffer_read(_buffer, buffer_f64);

        // field: next, type: Float64
        self.next = buffer_read(_buffer, buffer_f64);

        // field: bpm, type: Float64
        self.bpm = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __BeatPitch_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatPitch} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatPitch_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: hz, type: Float64
        if (!is_numeric(self.hz)) show_error($"{_where} :: self.hz expected number", true);
        buffer_write(_buffer, buffer_f64, self.hz);

        // field: midi, type: Float64
        if (!is_numeric(self.midi)) show_error($"{_where} :: self.midi expected number", true);
        buffer_write(_buffer, buffer_f64, self.midi);

        // field: cents, type: Float64
        if (!is_numeric(self.cents)) show_error($"{_where} :: self.cents expected number", true);
        buffer_write(_buffer, buffer_f64, self.cents);

        // field: note, type: String
        if (!is_string(self.note)) show_error($"{_where} :: self.note expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.note));
        buffer_write(_buffer, buffer_string, self.note);

        // field: confidence, type: Float64
        if (!is_numeric(self.confidence)) show_error($"{_where} :: self.confidence expected number", true);
        buffer_write(_buffer, buffer_f64, self.confidence);

    }
}

/**
 * @func __BeatPitch_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatPitch}
 * @ignore
 */
function __BeatPitch_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatPitch();
    with (_inst)
    {
        // field: hz, type: Float64
        self.hz = buffer_read(_buffer, buffer_f64);

        // field: midi, type: Float64
        self.midi = buffer_read(_buffer, buffer_f64);

        // field: cents, type: Float64
        self.cents = buffer_read(_buffer, buffer_f64);

        // field: note, type: String
        buffer_read(_buffer, buffer_u32);
        self.note = buffer_read(_buffer, buffer_string);

        // field: confidence, type: Float64
        self.confidence = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __BeatLiveOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatLiveOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatLiveOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: min_bpm, type: optional<Float64>
        if (is_undefined(self.min_bpm))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_bpm)) show_error($"{_where} :: self.min_bpm expected number", true);
            buffer_write(_buffer, buffer_f64, self.min_bpm);
        }

        // field: max_bpm, type: optional<Float64>
        if (is_undefined(self.max_bpm))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_bpm)) show_error($"{_where} :: self.max_bpm expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_bpm);
        }

        // field: bands, type: optional<Int32>
        if (is_undefined(self.bands))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bands)) show_error($"{_where} :: self.bands expected number", true);
            buffer_write(_buffer, buffer_s32, self.bands);
        }

        // field: sensitivity, type: optional<Float64>
        if (is_undefined(self.sensitivity))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sensitivity)) show_error($"{_where} :: self.sensitivity expected number", true);
            buffer_write(_buffer, buffer_f64, self.sensitivity);
        }

    }
}

/**
 * @func __BeatLiveOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatLiveOptions}
 * @ignore
 */
function __BeatLiveOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatLiveOptions();
    with (_inst)
    {
        // field: min_bpm, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_bpm = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.min_bpm = undefined;
        }

        // field: max_bpm, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_bpm = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_bpm = undefined;
        }

        // field: bands, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bands = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.bands = undefined;
        }

        // field: sensitivity, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sensitivity = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.sensitivity = undefined;
        }

    }

    return _inst;
}

/**
 * @func __BeatLiveEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatLiveEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatLiveEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum BeatLiveEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: lane, type: Int32
        if (!is_numeric(self.lane)) show_error($"{_where} :: self.lane expected number", true);
        buffer_write(_buffer, buffer_s32, self.lane);

        // field: strength, type: Float64
        if (!is_numeric(self.strength)) show_error($"{_where} :: self.strength expected number", true);
        buffer_write(_buffer, buffer_f64, self.strength);

        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: value, type: Float64
        if (!is_numeric(self.value)) show_error($"{_where} :: self.value expected number", true);
        buffer_write(_buffer, buffer_f64, self.value);

        // field: live, type: Float64
        if (!is_numeric(self.live)) show_error($"{_where} :: self.live expected number", true);
        buffer_write(_buffer, buffer_f64, self.live);

    }
}

/**
 * @func __BeatLiveEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatLiveEvent}
 * @ignore
 */
function __BeatLiveEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatLiveEvent();
    with (_inst)
    {
        // field: type, type: enum BeatLiveEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: lane, type: Int32
        self.lane = buffer_read(_buffer, buffer_s32);

        // field: strength, type: Float64
        self.strength = buffer_read(_buffer, buffer_f64);

        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: value, type: Float64
        self.value = buffer_read(_buffer, buffer_f64);

        // field: live, type: Float64
        self.live = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __BeatLiveState_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.BeatLiveState} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __BeatLiveState_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

        // field: bpm, type: Float64
        if (!is_numeric(self.bpm)) show_error($"{_where} :: self.bpm expected number", true);
        buffer_write(_buffer, buffer_f64, self.bpm);

        // field: confidence, type: Float64
        if (!is_numeric(self.confidence)) show_error($"{_where} :: self.confidence expected number", true);
        buffer_write(_buffer, buffer_f64, self.confidence);

        // field: beats, type: Int32
        if (!is_numeric(self.beats)) show_error($"{_where} :: self.beats expected number", true);
        buffer_write(_buffer, buffer_s32, self.beats);

        // field: phase, type: Float64
        if (!is_numeric(self.phase)) show_error($"{_where} :: self.phase expected number", true);
        buffer_write(_buffer, buffer_f64, self.phase);

        // field: onsets, type: Int32
        if (!is_numeric(self.onsets)) show_error($"{_where} :: self.onsets expected number", true);
        buffer_write(_buffer, buffer_s32, self.onsets);

        // field: level, type: Float64
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_f64, self.level);

        // field: last_onset, type: Float64
        if (!is_numeric(self.last_onset)) show_error($"{_where} :: self.last_onset expected number", true);
        buffer_write(_buffer, buffer_f64, self.last_onset);

    }
}

/**
 * @func __BeatLiveState_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.BeatLiveState}
 * @ignore
 */
function __BeatLiveState_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new BeatLiveState();
    with (_inst)
    {
        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

        // field: bpm, type: Float64
        self.bpm = buffer_read(_buffer, buffer_f64);

        // field: confidence, type: Float64
        self.confidence = buffer_read(_buffer, buffer_f64);

        // field: beats, type: Int32
        self.beats = buffer_read(_buffer, buffer_s32);

        // field: phase, type: Float64
        self.phase = buffer_read(_buffer, buffer_f64);

        // field: onsets, type: Int32
        self.onsets = buffer_read(_buffer, buffer_s32);

        // field: level, type: Float64
        self.level = buffer_read(_buffer, buffer_f64);

        // field: last_onset, type: Float64
        self.last_onset = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function beat_get_version (no wrapper is required)


// Skipping function beat_last_error (no wrapper is required)


// Skipping function beat_shutdown (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.BeatOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function beat_analyse_buffer(_buffer, _offset, _size, _options, _callback)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMBeat_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    // param: _size, type: optional<Float64>
    if (is_undefined(_size))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _size);
    }

    // param: _options, type: optional<struct BeatOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2574311845) show_error($"{_GMFUNCTION_} :: _options expected BeatOptions", true);
        __BeatOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_analyse_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _rate
 * @param {Real} _channels
 * @param {Real} _format
 * @param {Struct.BeatOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function beat_analyse_pcm(_buffer, _offset, _frames, _rate, _channels, _format, _options, _callback)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMBeat_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Float64
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frames);

    // param: _rate, type: Int32
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _format, type: Int32
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _options, type: optional<struct BeatOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2574311845) show_error($"{_GMFUNCTION_} :: _options expected BeatOptions", true);
        __BeatOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_analyse_pcm(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function beat_job_progress (no wrapper is required)


// Skipping function beat_job_cancel (no wrapper is required)


// Skipping function beat_job_count (no wrapper is required)


// Skipping function beat_map_exists (no wrapper is required)


// Skipping function beat_map_destroy (no wrapper is required)


// Skipping function beat_map_count (no wrapper is required)


/**
 * @param {Real} _map
 * @returns {Struct.BeatInfo}
 */
function beat_map_info(_map)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __beat_map_info(_map, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __BeatInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function beat_map_beat_count (no wrapper is required)


// Skipping function beat_map_beat_time (no wrapper is required)


// Skipping function beat_map_beat_at (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Real} _time
 * @returns {Struct.BeatPosition}
 */
function beat_map_position(_map, _time)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __beat_map_position(_map, _time, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __BeatPosition_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function beat_map_onset_count (no wrapper is required)


// Skipping function beat_map_onset_time (no wrapper is required)


// Skipping function beat_map_onset_strength (no wrapper is required)


// Skipping function beat_map_onset_next (no wrapper is required)


// Skipping function beat_map_level (no wrapper is required)


// Skipping function beat_map_band (no wrapper is required)


/**
 * @param {Real} _map
 * @param {Real} _time
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function beat_map_bands(_map, _time, _buffer, _offset)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Float64
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _map);

    // param: _time, type: Float64
    if (!is_numeric(_time)) show_error($"{_GMFUNCTION_} :: _time expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _time);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_map_bands(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @param {Real} _time
 * @param {Real} _bins
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function beat_map_spectrum(_map, _time, _bins, _buffer, _offset)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Float64
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _map);

    // param: _time, type: Float64
    if (!is_numeric(_time)) show_error($"{_GMFUNCTION_} :: _time expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _time);

    // param: _bins, type: Int32
    if (!is_numeric(_bins)) show_error($"{_GMFUNCTION_} :: _bins expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _bins);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_map_spectrum(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _map
 * @param {Real} _time
 * @returns {Struct.BeatPitch}
 */
function beat_map_pitch(_map, _time)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __beat_map_pitch(_map, _time, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __BeatPitch_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _map
 * @param {Bool} _levels
 * @returns {String}
 */
function beat_map_to_json(_map, _levels)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _map, type: Float64
    if (!is_numeric(_map)) show_error($"{_GMFUNCTION_} :: _map expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _map);

    // param: _levels, type: optional<Bool>
    if (is_undefined(_levels))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_bool(_levels)) show_error($"{_GMFUNCTION_} :: _levels expected bool", true);
        buffer_write(__args_buffer__, buffer_bool, _levels);
    }

    var __return_value__ = __beat_map_to_json(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function beat_map_from_json (no wrapper is required)


// Skipping function beat_map_hash (no wrapper is required)


/**
 * @param {Real} _rate
 * @param {Real} _channels
 * @param {Real} _format
 * @param {Struct.BeatLiveOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function beat_live_create(_rate, _channels, _format, _options, _callback)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMBeat_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _rate, type: Int32
    if (!is_numeric(_rate)) show_error($"{_GMFUNCTION_} :: _rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _format, type: Int32
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _options, type: optional<struct BeatLiveOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 407639147) show_error($"{_GMFUNCTION_} :: _options expected BeatLiveOptions", true);
        __BeatLiveOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __beat_live_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _live
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _frames
 * @returns {Real}
 */
function beat_live_feed(_live, _buffer, _offset, _frames)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _live, type: Float64
    if (!is_numeric(_live)) show_error($"{_GMFUNCTION_} :: _live expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _live);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Float64
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frames);

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_live_feed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _live
 * @returns {Struct.BeatLiveState}
 */
function beat_live_state(_live)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __beat_live_state(_live, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __BeatLiveState_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function beat_live_band (no wrapper is required)


/**
 * @param {Real} _live
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function beat_live_bands(_live, _buffer, _offset)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _live, type: Float64
    if (!is_numeric(_live)) show_error($"{_GMFUNCTION_} :: _live expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _live);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_live_bands(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _live
 * @param {Real} _bins
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function beat_live_spectrum(_live, _bins, _buffer, _offset)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _live, type: Float64
    if (!is_numeric(_live)) show_error($"{_GMFUNCTION_} :: _live expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _live);

    // param: _bins, type: Int32
    if (!is_numeric(_bins)) show_error($"{_GMFUNCTION_} :: _bins expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _bins);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    __GMBeat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __beat_live_spectrum(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _live
 * @returns {Struct.BeatPitch}
 */
function beat_live_pitch(_live)
{
    var __available__ = __GMBeat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __beat_live_pitch(_live, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __BeatPitch_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function beat_live_reset (no wrapper is required)


// Skipping function beat_live_destroy (no wrapper is required)


/// @ignore
function __GMBeat_get_decoders()
{
    static __decoders__ = [
        __BeatOptions_decode,
        __BeatResult_decode,
        __BeatInfo_decode,
        __BeatPosition_decode,
        __BeatPitch_decode,
        __BeatLiveOptions_decode,
        __BeatLiveEvent_decode,
        __BeatLiveState_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMBeat_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMBeat_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMBeat_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMBeat_is_available()
{
    static __available__ = extension_exists("GMBeat");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export BeatError, BeatFormat, BeatLane, BeatLiveEventType, BeatOptions, BeatResult, BeatInfo, BeatPosition, BeatPitch, BeatLiveOptions, BeatLiveEvent, BeatLiveState, beat_analyse_buffer, beat_analyse_pcm, beat_map_info, beat_map_position, beat_map_bands, beat_map_spectrum, beat_map_pitch, beat_map_to_json, beat_live_create, beat_live_feed, beat_live_state, beat_live_bands, beat_live_spectrum, beat_live_pitch
