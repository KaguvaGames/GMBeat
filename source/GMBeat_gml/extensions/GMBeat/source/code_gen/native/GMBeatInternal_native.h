// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class BeatError : std::int32_t
    {
        Ok = 0,
        NoHandle = -1,
        InvalidArgument = -2,
        Failed = -3,
        NoAudio = -4,
        Cancelled = -5
    };

    enum class BeatFormat : std::int32_t
    {
        Int16 = 0,
        Float32 = 1
    };

    enum class BeatLane : std::int32_t
    {
        Low = 0,
        Mid = 1,
        High = 2,
        All = 3
    };

    enum class BeatLiveEventType : std::int32_t
    {
        Onset = 0,
        Beat = 1
    };

}


namespace gm_structs
{
    struct BeatOptions;
    struct BeatResult;
    struct BeatInfo;
    struct BeatPosition;
    struct BeatPitch;
    struct BeatLiveOptions;
    struct BeatLiveEvent;
    struct BeatLiveState;

    struct BeatOptions
    {
        std::optional<double> min_bpm;
        std::optional<double> max_bpm;
        std::optional<bool> keep_audio;
        std::optional<bool> pitch;
        std::optional<std::int32_t> bands;
        std::optional<double> sensitivity;
    };

    struct BeatResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        double map;
        double job;
        double seconds;
    };

    struct BeatInfo
    {
        double duration;
        double bpm;
        double confidence;
        double grid_fit;
        double period;
        double offset;
        std::int32_t downbeat;
        std::int32_t beats;
        std::int32_t onsets;
        std::int32_t bands;
        bool has_audio;
        bool has_pitch;
        std::string kind;
        std::int32_t source_rate;
        std::int32_t source_channels;
        std::string hash;
    };

    struct BeatPosition
    {
        std::int32_t beat;
        double phase;
        std::int32_t bar_beat;
        double previous;
        double next;
        double bpm;
    };

    struct BeatPitch
    {
        double hz;
        double midi;
        double cents;
        std::string note;
        double confidence;
    };

    struct BeatLiveOptions
    {
        std::optional<double> min_bpm;
        std::optional<double> max_bpm;
        std::optional<std::int32_t> bands;
        std::optional<double> sensitivity;
    };

    struct BeatLiveEvent
    {
        gm_enums::BeatLiveEventType type;
        std::int32_t lane;
        double strength;
        double time;
        std::int32_t count;
        double value;
        double live;
    };

    struct BeatLiveState
    {
        double time;
        double bpm;
        double confidence;
        std::int32_t beats;
        double phase;
        std::int32_t onsets;
        double level;
        double last_onset;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::BeatOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.min_bpm);
        gm::wire::codec::writeValue(_buf, obj.max_bpm);
        gm::wire::codec::writeValue(_buf, obj.keep_audio);
        gm::wire::codec::writeValue(_buf, obj.pitch);
        gm::wire::codec::writeValue(_buf, obj.bands);
        gm::wire::codec::writeValue(_buf, obj.sensitivity);
    }

    template<>
    inline gm_structs::BeatOptions readValue<gm_structs::BeatOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatOptions obj;
        obj.min_bpm = gm::wire::codec::readOptional<double>(_buf);
        obj.max_bpm = gm::wire::codec::readOptional<double>(_buf);
        obj.keep_audio = gm::wire::codec::readOptional<bool>(_buf);
        obj.pitch = gm::wire::codec::readOptional<bool>(_buf);
        obj.bands = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.sensitivity = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatResult>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.map);
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.seconds);
    }

    template<>
    inline gm_structs::BeatResult readValue<gm_structs::BeatResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.map = gm::wire::codec::readValue<double>(_buf);
        obj.job = gm::wire::codec::readValue<double>(_buf);
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.duration);
        gm::wire::codec::writeValue(_buf, obj.bpm);
        gm::wire::codec::writeValue(_buf, obj.confidence);
        gm::wire::codec::writeValue(_buf, obj.grid_fit);
        gm::wire::codec::writeValue(_buf, obj.period);
        gm::wire::codec::writeValue(_buf, obj.offset);
        gm::wire::codec::writeValue(_buf, obj.downbeat);
        gm::wire::codec::writeValue(_buf, obj.beats);
        gm::wire::codec::writeValue(_buf, obj.onsets);
        gm::wire::codec::writeValue(_buf, obj.bands);
        gm::wire::codec::writeValue(_buf, obj.has_audio);
        gm::wire::codec::writeValue(_buf, obj.has_pitch);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.source_rate);
        gm::wire::codec::writeValue(_buf, obj.source_channels);
        gm::wire::codec::writeValue(_buf, obj.hash);
    }

    template<>
    inline gm_structs::BeatInfo readValue<gm_structs::BeatInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatInfo obj;
        obj.duration = gm::wire::codec::readValue<double>(_buf);
        obj.bpm = gm::wire::codec::readValue<double>(_buf);
        obj.confidence = gm::wire::codec::readValue<double>(_buf);
        obj.grid_fit = gm::wire::codec::readValue<double>(_buf);
        obj.period = gm::wire::codec::readValue<double>(_buf);
        obj.offset = gm::wire::codec::readValue<double>(_buf);
        obj.downbeat = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.beats = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.onsets = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bands = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.has_audio = gm::wire::codec::readValue<bool>(_buf);
        obj.has_pitch = gm::wire::codec::readValue<bool>(_buf);
        obj.kind = gm::wire::codec::readValue<std::string>(_buf);
        obj.source_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.source_channels = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.hash = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatPosition>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatPosition& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.beat);
        gm::wire::codec::writeValue(_buf, obj.phase);
        gm::wire::codec::writeValue(_buf, obj.bar_beat);
        gm::wire::codec::writeValue(_buf, obj.previous);
        gm::wire::codec::writeValue(_buf, obj.next);
        gm::wire::codec::writeValue(_buf, obj.bpm);
    }

    template<>
    inline gm_structs::BeatPosition readValue<gm_structs::BeatPosition>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatPosition obj;
        obj.beat = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.phase = gm::wire::codec::readValue<double>(_buf);
        obj.bar_beat = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.previous = gm::wire::codec::readValue<double>(_buf);
        obj.next = gm::wire::codec::readValue<double>(_buf);
        obj.bpm = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatPitch>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatPitch& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.hz);
        gm::wire::codec::writeValue(_buf, obj.midi);
        gm::wire::codec::writeValue(_buf, obj.cents);
        gm::wire::codec::writeValue(_buf, obj.note);
        gm::wire::codec::writeValue(_buf, obj.confidence);
    }

    template<>
    inline gm_structs::BeatPitch readValue<gm_structs::BeatPitch>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatPitch obj;
        obj.hz = gm::wire::codec::readValue<double>(_buf);
        obj.midi = gm::wire::codec::readValue<double>(_buf);
        obj.cents = gm::wire::codec::readValue<double>(_buf);
        obj.note = gm::wire::codec::readValue<std::string>(_buf);
        obj.confidence = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatLiveOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatLiveOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.min_bpm);
        gm::wire::codec::writeValue(_buf, obj.max_bpm);
        gm::wire::codec::writeValue(_buf, obj.bands);
        gm::wire::codec::writeValue(_buf, obj.sensitivity);
    }

    template<>
    inline gm_structs::BeatLiveOptions readValue<gm_structs::BeatLiveOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatLiveOptions obj;
        obj.min_bpm = gm::wire::codec::readOptional<double>(_buf);
        obj.max_bpm = gm::wire::codec::readOptional<double>(_buf);
        obj.bands = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.sensitivity = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatLiveEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatLiveEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.lane);
        gm::wire::codec::writeValue(_buf, obj.strength);
        gm::wire::codec::writeValue(_buf, obj.time);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.value);
        gm::wire::codec::writeValue(_buf, obj.live);
    }

    template<>
    inline gm_structs::BeatLiveEvent readValue<gm_structs::BeatLiveEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatLiveEvent obj;
        obj.type = gm::wire::codec::readValue<gm_enums::BeatLiveEventType>(_buf);
        obj.lane = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.strength = gm::wire::codec::readValue<double>(_buf);
        obj.time = gm::wire::codec::readValue<double>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.value = gm::wire::codec::readValue<double>(_buf);
        obj.live = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::BeatLiveState>(gm::byteio::IByteWriter& _buf, const gm_structs::BeatLiveState& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.time);
        gm::wire::codec::writeValue(_buf, obj.bpm);
        gm::wire::codec::writeValue(_buf, obj.confidence);
        gm::wire::codec::writeValue(_buf, obj.beats);
        gm::wire::codec::writeValue(_buf, obj.phase);
        gm::wire::codec::writeValue(_buf, obj.onsets);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.last_onset);
    }

    template<>
    inline gm_structs::BeatLiveState readValue<gm_structs::BeatLiveState>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::BeatLiveState obj;
        obj.time = gm::wire::codec::readValue<double>(_buf);
        obj.bpm = gm::wire::codec::readValue<double>(_buf);
        obj.confidence = gm::wire::codec::readValue<double>(_buf);
        obj.beats = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.phase = gm::wire::codec::readValue<double>(_buf);
        obj.onsets = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.level = gm::wire::codec::readValue<double>(_buf);
        obj.last_onset = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::BeatOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatPosition>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatPitch>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatLiveOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatLiveEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::BeatLiveState>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

}

std::string beat_get_version();
std::string beat_last_error();
void beat_shutdown();
double beat_analyse_buffer(gm::wire::GMBuffer buffer, std::optional<double> offset, std::optional<double> size, const std::optional<gm_structs::BeatOptions>& options, const std::optional<gm::wire::GMFunction>& callback);
double beat_analyse_pcm(gm::wire::GMBuffer buffer, double offset, double frames, std::int32_t rate, std::int32_t channels, std::int32_t format, const std::optional<gm_structs::BeatOptions>& options, const std::optional<gm::wire::GMFunction>& callback);
double beat_job_progress(double job);
std::int32_t beat_job_cancel(double job);
std::int32_t beat_job_count();
bool beat_map_exists(double map);
std::int32_t beat_map_destroy(double map);
std::int32_t beat_map_count();
std::optional<gm_structs::BeatInfo> beat_map_info(double map);
std::int32_t beat_map_beat_count(double map);
double beat_map_beat_time(double map, std::int32_t index);
double beat_map_beat_at(double map, double time);
std::optional<gm_structs::BeatPosition> beat_map_position(double map, double time);
std::int32_t beat_map_onset_count(double map, std::int32_t lane);
double beat_map_onset_time(double map, std::int32_t lane, std::int32_t index);
double beat_map_onset_strength(double map, std::int32_t lane, std::int32_t index);
std::int32_t beat_map_onset_next(double map, std::int32_t lane, double time);
double beat_map_level(double map, double time);
double beat_map_band(double map, std::int32_t band, double time);
std::int32_t beat_map_bands(double map, double time, gm::wire::GMBuffer buffer, std::optional<double> offset);
std::int32_t beat_map_spectrum(double map, double time, std::int32_t bins, gm::wire::GMBuffer buffer, std::optional<double> offset);
std::optional<gm_structs::BeatPitch> beat_map_pitch(double map, double time);
std::string beat_map_to_json(double map, std::optional<bool> levels);
double beat_map_from_json(std::string_view text);
std::string beat_map_hash(double map);
double beat_live_create(std::int32_t rate, std::int32_t channels, std::int32_t format, const std::optional<gm_structs::BeatLiveOptions>& options, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t beat_live_feed(double live, gm::wire::GMBuffer buffer, double offset, double frames);
std::optional<gm_structs::BeatLiveState> beat_live_state(double live);
double beat_live_band(double live, std::int32_t band);
std::int32_t beat_live_bands(double live, gm::wire::GMBuffer buffer, std::optional<double> offset);
std::int32_t beat_live_spectrum(double live, std::int32_t bins, gm::wire::GMBuffer buffer, std::optional<double> offset);
std::optional<gm_structs::BeatPitch> beat_live_pitch(double live);
std::int32_t beat_live_reset(double live);
std::int32_t beat_live_destroy(double live);
