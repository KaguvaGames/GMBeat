package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMBeatBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMBeatInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMBeat_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMBeat_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMBeat_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMBeat_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__beat_get_version()
    {
        return __EXT_JNI__beat_get_version();
    }
    public String __EXT_NATIVE__beat_last_error()
    {
        return __EXT_JNI__beat_last_error();
    }
    public double __EXT_NATIVE__beat_shutdown()
    {
        return __EXT_JNI__beat_shutdown();
    }
    public double __EXT_NATIVE__beat_analyse_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_analyse_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_analyse_pcm(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_analyse_pcm(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_job_progress(double job)
    {
        return __EXT_JNI__beat_job_progress(job);
    }
    public double __EXT_NATIVE__beat_job_cancel(double job)
    {
        return __EXT_JNI__beat_job_cancel(job);
    }
    public double __EXT_NATIVE__beat_job_count()
    {
        return __EXT_JNI__beat_job_count();
    }
    public double __EXT_NATIVE__beat_map_exists(double map)
    {
        return __EXT_JNI__beat_map_exists(map);
    }
    public double __EXT_NATIVE__beat_map_destroy(double map)
    {
        return __EXT_JNI__beat_map_destroy(map);
    }
    public double __EXT_NATIVE__beat_map_count()
    {
        return __EXT_JNI__beat_map_count();
    }
    public double __EXT_NATIVE__beat_map_info(double map, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__beat_map_info(map, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__beat_map_beat_count(double map)
    {
        return __EXT_JNI__beat_map_beat_count(map);
    }
    public double __EXT_NATIVE__beat_map_beat_time(double map, double index)
    {
        return __EXT_JNI__beat_map_beat_time(map, index);
    }
    public double __EXT_NATIVE__beat_map_beat_at(double map, double time)
    {
        return __EXT_JNI__beat_map_beat_at(map, time);
    }
    public double __EXT_NATIVE__beat_map_position(double map, double time, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__beat_map_position(map, time, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__beat_map_onset_count(double map, double lane)
    {
        return __EXT_JNI__beat_map_onset_count(map, lane);
    }
    public double __EXT_NATIVE__beat_map_onset_time(double map, double lane, double index)
    {
        return __EXT_JNI__beat_map_onset_time(map, lane, index);
    }
    public double __EXT_NATIVE__beat_map_onset_strength(double map, double lane, double index)
    {
        return __EXT_JNI__beat_map_onset_strength(map, lane, index);
    }
    public double __EXT_NATIVE__beat_map_onset_next(double map, double lane, double time)
    {
        return __EXT_JNI__beat_map_onset_next(map, lane, time);
    }
    public double __EXT_NATIVE__beat_map_level(double map, double time)
    {
        return __EXT_JNI__beat_map_level(map, time);
    }
    public double __EXT_NATIVE__beat_map_band(double map, double band, double time)
    {
        return __EXT_JNI__beat_map_band(map, band, time);
    }
    public double __EXT_NATIVE__beat_map_bands(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_map_bands(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_map_spectrum(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_map_spectrum(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_map_pitch(double map, double time, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__beat_map_pitch(map, time, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__beat_map_to_json(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_map_to_json(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_map_from_json(String text)
    {
        return __EXT_JNI__beat_map_from_json(text);
    }
    public String __EXT_NATIVE__beat_map_hash(double map)
    {
        return __EXT_JNI__beat_map_hash(map);
    }
    public double __EXT_NATIVE__beat_live_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_live_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_live_feed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_live_feed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_live_state(double live, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__beat_live_state(live, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__beat_live_band(double live, double band)
    {
        return __EXT_JNI__beat_live_band(live, band);
    }
    public double __EXT_NATIVE__beat_live_bands(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_live_bands(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_live_spectrum(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__beat_live_spectrum(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__beat_live_pitch(double live, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__beat_live_pitch(live, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__beat_live_reset(double live)
    {
        return __EXT_JNI__beat_live_reset(live);
    }
    public double __EXT_NATIVE__beat_live_destroy(double live)
    {
        return __EXT_JNI__beat_live_destroy(live);
    }
}