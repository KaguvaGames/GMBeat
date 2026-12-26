// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMBeat_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMBeat_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__beat_get_version();
GMEXPORT char* __EXT_NATIVE__beat_last_error();
GMEXPORT double __EXT_NATIVE__beat_shutdown();
GMEXPORT double __EXT_NATIVE__beat_analyse_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_analyse_pcm(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_job_progress(double job);
GMEXPORT double __EXT_NATIVE__beat_job_cancel(double job);
GMEXPORT double __EXT_NATIVE__beat_job_count();
GMEXPORT double __EXT_NATIVE__beat_map_exists(double map);
GMEXPORT double __EXT_NATIVE__beat_map_destroy(double map);
GMEXPORT double __EXT_NATIVE__beat_map_count();
GMEXPORT double __EXT_NATIVE__beat_map_info(double map, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_map_beat_count(double map);
GMEXPORT double __EXT_NATIVE__beat_map_beat_time(double map, double index);
GMEXPORT double __EXT_NATIVE__beat_map_beat_at(double map, double time);
GMEXPORT double __EXT_NATIVE__beat_map_position(double map, double time, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_map_onset_count(double map, double lane);
GMEXPORT double __EXT_NATIVE__beat_map_onset_time(double map, double lane, double index);
GMEXPORT double __EXT_NATIVE__beat_map_onset_strength(double map, double lane, double index);
GMEXPORT double __EXT_NATIVE__beat_map_onset_next(double map, double lane, double time);
GMEXPORT double __EXT_NATIVE__beat_map_level(double map, double time);
GMEXPORT double __EXT_NATIVE__beat_map_band(double map, double band, double time);
GMEXPORT double __EXT_NATIVE__beat_map_bands(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_map_spectrum(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_map_pitch(double map, double time, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__beat_map_to_json(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_map_from_json(char* text);
GMEXPORT char* __EXT_NATIVE__beat_map_hash(double map);
GMEXPORT double __EXT_NATIVE__beat_live_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_live_feed(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_live_state(double live, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_live_band(double live, double band);
GMEXPORT double __EXT_NATIVE__beat_live_bands(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_live_spectrum(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_live_pitch(double live, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__beat_live_reset(double live);
GMEXPORT double __EXT_NATIVE__beat_live_destroy(double live);

