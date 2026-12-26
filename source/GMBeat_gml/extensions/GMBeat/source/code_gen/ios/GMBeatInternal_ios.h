// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMBeatInternal : NSObject
- (char*)__EXT_NATIVE__beat_get_version;
- (char*)__EXT_NATIVE__beat_last_error;
- (double)__EXT_NATIVE__beat_shutdown;
- (double)__EXT_NATIVE__beat_analyse_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_analyse_pcm:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_job_progress:(double)job;
- (double)__EXT_NATIVE__beat_job_cancel:(double)job;
- (double)__EXT_NATIVE__beat_job_count;
- (double)__EXT_NATIVE__beat_map_exists:(double)map;
- (double)__EXT_NATIVE__beat_map_destroy:(double)map;
- (double)__EXT_NATIVE__beat_map_count;
- (double)__EXT_NATIVE__beat_map_info:(double)map arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__beat_map_beat_count:(double)map;
- (double)__EXT_NATIVE__beat_map_beat_time:(double)map arg1:(double)index;
- (double)__EXT_NATIVE__beat_map_beat_at:(double)map arg1:(double)time;
- (double)__EXT_NATIVE__beat_map_position:(double)map arg1:(double)time arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__beat_map_onset_count:(double)map arg1:(double)lane;
- (double)__EXT_NATIVE__beat_map_onset_time:(double)map arg1:(double)lane arg2:(double)index;
- (double)__EXT_NATIVE__beat_map_onset_strength:(double)map arg1:(double)lane arg2:(double)index;
- (double)__EXT_NATIVE__beat_map_onset_next:(double)map arg1:(double)lane arg2:(double)time;
- (double)__EXT_NATIVE__beat_map_level:(double)map arg1:(double)time;
- (double)__EXT_NATIVE__beat_map_band:(double)map arg1:(double)band arg2:(double)time;
- (double)__EXT_NATIVE__beat_map_bands:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_map_spectrum:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_map_pitch:(double)map arg1:(double)time arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__beat_map_to_json:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_map_from_json:(char*)text;
- (char*)__EXT_NATIVE__beat_map_hash:(double)map;
- (double)__EXT_NATIVE__beat_live_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_live_feed:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_live_state:(double)live arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__beat_live_band:(double)live arg1:(double)band;
- (double)__EXT_NATIVE__beat_live_bands:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_live_spectrum:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__beat_live_pitch:(double)live arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__beat_live_reset:(double)live;
- (double)__EXT_NATIVE__beat_live_destroy:(double)live;
- (double)__EXT_NATIVE__GMBeat_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMBeat_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

