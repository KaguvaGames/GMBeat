// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMBeatInternal_native.h"
#include "GMBeatInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMBeat_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMBeat_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__beat_get_version()
{
    static std::string __result;
    __result = beat_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__beat_last_error()
{
    static std::string __result;
    __result = beat_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__beat_shutdown()
{
    beat_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__beat_analyse_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    // field: size, type: optional<Float64>
    std::optional<double> size = gm::wire::codec::readOptional<double>(__br);

    // field: options, type: optional<struct BeatOptions>
    std::optional<gm_structs::BeatOptions> options = gm::wire::codec::readOptional<gm_structs::BeatOptions>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = beat_analyse_buffer(buffer, offset, size, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_analyse_pcm(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Float64
    double frames = gm::wire::codec::readValue<double>(__br);

    // field: rate, type: Int32
    std::int32_t rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: Int32
    std::int32_t format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct BeatOptions>
    std::optional<gm_structs::BeatOptions> options = gm::wire::codec::readOptional<gm_structs::BeatOptions>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = beat_analyse_pcm(buffer, offset, frames, rate, channels, format, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_job_progress(double job)
{
    auto&& __result = beat_job_progress(static_cast<double>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_job_cancel(double job)
{
    auto&& __result = beat_job_cancel(static_cast<double>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_job_count()
{
    auto&& __result = beat_job_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_exists(double map)
{
    auto&& __result = beat_map_exists(static_cast<double>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_destroy(double map)
{
    auto&& __result = beat_map_destroy(static_cast<double>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_count()
{
    auto&& __result = beat_map_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_info(double map, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = beat_map_info(static_cast<double>(map));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct BeatInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__beat_map_beat_count(double map)
{
    auto&& __result = beat_map_beat_count(static_cast<double>(map));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_beat_time(double map, double index)
{
    auto&& __result = beat_map_beat_time(static_cast<double>(map), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_beat_at(double map, double time)
{
    auto&& __result = beat_map_beat_at(static_cast<double>(map), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_position(double map, double time, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = beat_map_position(static_cast<double>(map), static_cast<double>(time));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct BeatPosition>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__beat_map_onset_count(double map, double lane)
{
    auto&& __result = beat_map_onset_count(static_cast<double>(map), static_cast<std::int32_t>(lane));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_onset_time(double map, double lane, double index)
{
    auto&& __result = beat_map_onset_time(static_cast<double>(map), static_cast<std::int32_t>(lane), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_onset_strength(double map, double lane, double index)
{
    auto&& __result = beat_map_onset_strength(static_cast<double>(map), static_cast<std::int32_t>(lane), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_onset_next(double map, double lane, double time)
{
    auto&& __result = beat_map_onset_next(static_cast<double>(map), static_cast<std::int32_t>(lane), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_level(double map, double time)
{
    auto&& __result = beat_map_level(static_cast<double>(map), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_band(double map, double band, double time)
{
    auto&& __result = beat_map_band(static_cast<double>(map), static_cast<std::int32_t>(band), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_bands(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Float64
    double map = gm::wire::codec::readValue<double>(__br);

    // field: time, type: Float64
    double time = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = beat_map_bands(map, time, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_spectrum(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Float64
    double map = gm::wire::codec::readValue<double>(__br);

    // field: time, type: Float64
    double time = gm::wire::codec::readValue<double>(__br);

    // field: bins, type: Int32
    std::int32_t bins = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = beat_map_spectrum(map, time, bins, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_map_pitch(double map, double time, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = beat_map_pitch(static_cast<double>(map), static_cast<double>(time));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct BeatPitch>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__beat_map_to_json(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: map, type: Float64
    double map = gm::wire::codec::readValue<double>(__br);

    // field: levels, type: optional<Bool>
    std::optional<bool> levels = gm::wire::codec::readOptional<bool>(__br);

    static std::string __result;
    __result = beat_map_to_json(map, levels);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__beat_map_from_json(char* text)
{
    auto&& __result = beat_map_from_json(text);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__beat_map_hash(double map)
{
    static std::string __result;
    __result = beat_map_hash(static_cast<double>(map));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__beat_live_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: rate, type: Int32
    std::int32_t rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: Int32
    std::int32_t format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct BeatLiveOptions>
    std::optional<gm_structs::BeatLiveOptions> options = gm::wire::codec::readOptional<gm_structs::BeatLiveOptions>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = beat_live_create(rate, channels, format, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_live_feed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: live, type: Float64
    double live = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Float64
    double frames = gm::wire::codec::readValue<double>(__br);

    auto&& __result = beat_live_feed(live, buffer, offset, frames);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_live_state(double live, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = beat_live_state(static_cast<double>(live));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct BeatLiveState>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__beat_live_band(double live, double band)
{
    auto&& __result = beat_live_band(static_cast<double>(live), static_cast<std::int32_t>(band));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_live_bands(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: live, type: Float64
    double live = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = beat_live_bands(live, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_live_spectrum(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: live, type: Float64
    double live = gm::wire::codec::readValue<double>(__br);

    // field: bins, type: Int32
    std::int32_t bins = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = beat_live_spectrum(live, bins, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_live_pitch(double live, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = beat_live_pitch(static_cast<double>(live));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct BeatPitch>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__beat_live_reset(double live)
{
    auto&& __result = beat_live_reset(static_cast<double>(live));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__beat_live_destroy(double live)
{
    auto&& __result = beat_live_destroy(static_cast<double>(live));
    return static_cast<double>(__result);
}

