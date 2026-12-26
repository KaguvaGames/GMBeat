/**
 * @function_partial beat_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial beat_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial beat_shutdown
 * @function_end
 */

/**
 * @function_partial beat_analyse_buffer
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @param {Real} [size]
 * @param {Struct.BeatOptions} [options]
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_analyse_pcm
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} rate
 * @param {Real} channels
 * @param {Real} format
 * @param {Struct.BeatOptions} [options]
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_job_progress
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_job_cancel
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_job_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_exists
 * @param {Real} map
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial beat_map_destroy
 * @param {Real} map
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_info
 * @param {Real} map
 * @returns {Struct.BeatInfo}
 * @function_end
 */

/**
 * @function_partial beat_map_beat_count
 * @param {Real} map
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_beat_time
 * @param {Real} map
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_beat_at
 * @param {Real} map
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_position
 * @param {Real} map
 * @param {Real} time
 * @returns {Struct.BeatPosition}
 * @function_end
 */

/**
 * @function_partial beat_map_onset_count
 * @param {Real} map
 * @param {Real} lane
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_onset_time
 * @param {Real} map
 * @param {Real} lane
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_onset_strength
 * @param {Real} map
 * @param {Real} lane
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_onset_next
 * @param {Real} map
 * @param {Real} lane
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_level
 * @param {Real} map
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_band
 * @param {Real} map
 * @param {Real} band
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_bands
 * @param {Real} map
 * @param {Real} time
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_spectrum
 * @param {Real} map
 * @param {Real} time
 * @param {Real} bins
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_pitch
 * @param {Real} map
 * @param {Real} time
 * @returns {Struct.BeatPitch}
 * @function_end
 */

/**
 * @function_partial beat_map_to_json
 * @param {Real} map
 * @param {Bool} [levels]
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial beat_map_from_json
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_map_hash
 * @param {Real} map
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial beat_live_create
 * @param {Real} rate
 * @param {Real} channels
 * @param {Real} format
 * @param {Struct.BeatLiveOptions} [options]
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_live_feed
 * @param {Real} live
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} frames
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_live_state
 * @param {Real} live
 * @returns {Struct.BeatLiveState}
 * @function_end
 */

/**
 * @function_partial beat_live_band
 * @param {Real} live
 * @param {Real} band
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_live_bands
 * @param {Real} live
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_live_spectrum
 * @param {Real} live
 * @param {Real} bins
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_live_pitch
 * @param {Real} live
 * @returns {Struct.BeatPitch}
 * @function_end
 */

/**
 * @function_partial beat_live_reset
 * @param {Real} live
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial beat_live_destroy
 * @param {Real} live
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial BeatOptions
 * @member {Real} [min_bpm]
 * @member {Real} [max_bpm]
 * @member {Bool} [keep_audio]
 * @member {Bool} [pitch]
 * @member {Real} [bands]
 * @member {Real} [sensitivity]
 * @struct_end
 */

/**
 * @struct_partial BeatResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} map
 * @member {Real} job
 * @member {Real} seconds
 * @struct_end
 */

/**
 * @struct_partial BeatInfo
 * @member {Real} duration
 * @member {Real} bpm
 * @member {Real} confidence
 * @member {Real} grid_fit
 * @member {Real} period
 * @member {Real} offset
 * @member {Real} downbeat
 * @member {Real} beats
 * @member {Real} onsets
 * @member {Real} bands
 * @member {Bool} has_audio
 * @member {Bool} has_pitch
 * @member {String} kind
 * @member {Real} source_rate
 * @member {Real} source_channels
 * @member {String} hash
 * @struct_end
 */

/**
 * @struct_partial BeatPosition
 * @member {Real} beat
 * @member {Real} phase
 * @member {Real} bar_beat
 * @member {Real} previous
 * @member {Real} next
 * @member {Real} bpm
 * @struct_end
 */

/**
 * @struct_partial BeatPitch
 * @member {Real} hz
 * @member {Real} midi
 * @member {Real} cents
 * @member {String} note
 * @member {Real} confidence
 * @struct_end
 */

/**
 * @struct_partial BeatLiveOptions
 * @member {Real} [min_bpm]
 * @member {Real} [max_bpm]
 * @member {Real} [bands]
 * @member {Real} [sensitivity]
 * @struct_end
 */

/**
 * @struct_partial BeatLiveEvent
 * @member {Enum.BeatLiveEventType} type
 * @member {Real} lane
 * @member {Real} strength
 * @member {Real} time
 * @member {Real} count
 * @member {Real} value
 * @member {Real} live
 * @struct_end
 */

/**
 * @struct_partial BeatLiveState
 * @member {Real} time
 * @member {Real} bpm
 * @member {Real} confidence
 * @member {Real} beats
 * @member {Real} phase
 * @member {Real} onsets
 * @member {Real} level
 * @member {Real} last_onset
 * @struct_end
 */

/**
 * @enum_partial BeatError
 * @member Ok
 * @member NoHandle
 * @member InvalidArgument
 * @member Failed
 * @member NoAudio
 * @member Cancelled
 * @enum_end
 */

/**
 * @enum_partial BeatFormat
 * @member Int16
 * @member Float32
 * @enum_end
 */

/**
 * @enum_partial BeatLane
 * @member Low
 * @member Mid
 * @member High
 * @member All
 * @enum_end
 */

/**
 * @enum_partial BeatLiveEventType
 * @member Onset
 * @member Beat
 * @enum_end
 */

