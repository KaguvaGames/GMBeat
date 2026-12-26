package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMBeatBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMBeat");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMBeat_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMBeat_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__beat_get_version();
    public static native String __EXT_JNI__beat_last_error();
    public static native double __EXT_JNI__beat_shutdown();
    public static native double __EXT_JNI__beat_analyse_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_analyse_pcm(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_job_progress(double job);
    public static native double __EXT_JNI__beat_job_cancel(double job);
    public static native double __EXT_JNI__beat_job_count();
    public static native double __EXT_JNI__beat_map_exists(double map);
    public static native double __EXT_JNI__beat_map_destroy(double map);
    public static native double __EXT_JNI__beat_map_count();
    public static native double __EXT_JNI__beat_map_info(double map, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__beat_map_beat_count(double map);
    public static native double __EXT_JNI__beat_map_beat_time(double map, double index);
    public static native double __EXT_JNI__beat_map_beat_at(double map, double time);
    public static native double __EXT_JNI__beat_map_position(double map, double time, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__beat_map_onset_count(double map, double lane);
    public static native double __EXT_JNI__beat_map_onset_time(double map, double lane, double index);
    public static native double __EXT_JNI__beat_map_onset_strength(double map, double lane, double index);
    public static native double __EXT_JNI__beat_map_onset_next(double map, double lane, double time);
    public static native double __EXT_JNI__beat_map_level(double map, double time);
    public static native double __EXT_JNI__beat_map_band(double map, double band, double time);
    public static native double __EXT_JNI__beat_map_bands(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_map_spectrum(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_map_pitch(double map, double time, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__beat_map_to_json(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_map_from_json(String text);
    public static native String __EXT_JNI__beat_map_hash(double map);
    public static native double __EXT_JNI__beat_live_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_live_feed(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_live_state(double live, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__beat_live_band(double live, double band);
    public static native double __EXT_JNI__beat_live_bands(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_live_spectrum(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__beat_live_pitch(double live, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__beat_live_reset(double live);
    public static native double __EXT_JNI__beat_live_destroy(double live);
}