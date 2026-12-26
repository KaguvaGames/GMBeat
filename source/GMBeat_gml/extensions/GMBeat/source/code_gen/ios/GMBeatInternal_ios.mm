// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMBeatInternal_ios.h"
#import "native/GMBeatInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMBeatInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMBeatInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__beat_get_version
{
    return __EXT_NATIVE__beat_get_version();
}
- (char*)__EXT_NATIVE__beat_last_error
{
    return __EXT_NATIVE__beat_last_error();
}
- (double)__EXT_NATIVE__beat_shutdown
{
    return __EXT_NATIVE__beat_shutdown();
}
- (double)__EXT_NATIVE__beat_analyse_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_analyse_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_analyse_pcm:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_analyse_pcm(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_job_progress:(double)job
{
    return __EXT_NATIVE__beat_job_progress(job);
}
- (double)__EXT_NATIVE__beat_job_cancel:(double)job
{
    return __EXT_NATIVE__beat_job_cancel(job);
}
- (double)__EXT_NATIVE__beat_job_count
{
    return __EXT_NATIVE__beat_job_count();
}
- (double)__EXT_NATIVE__beat_map_exists:(double)map
{
    return __EXT_NATIVE__beat_map_exists(map);
}
- (double)__EXT_NATIVE__beat_map_destroy:(double)map
{
    return __EXT_NATIVE__beat_map_destroy(map);
}
- (double)__EXT_NATIVE__beat_map_count
{
    return __EXT_NATIVE__beat_map_count();
}
- (double)__EXT_NATIVE__beat_map_info:(double)map arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__beat_map_info(map, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__beat_map_beat_count:(double)map
{
    return __EXT_NATIVE__beat_map_beat_count(map);
}
- (double)__EXT_NATIVE__beat_map_beat_time:(double)map arg1:(double)index
{
    return __EXT_NATIVE__beat_map_beat_time(map, index);
}
- (double)__EXT_NATIVE__beat_map_beat_at:(double)map arg1:(double)time
{
    return __EXT_NATIVE__beat_map_beat_at(map, time);
}
- (double)__EXT_NATIVE__beat_map_position:(double)map arg1:(double)time arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__beat_map_position(map, time, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__beat_map_onset_count:(double)map arg1:(double)lane
{
    return __EXT_NATIVE__beat_map_onset_count(map, lane);
}
- (double)__EXT_NATIVE__beat_map_onset_time:(double)map arg1:(double)lane arg2:(double)index
{
    return __EXT_NATIVE__beat_map_onset_time(map, lane, index);
}
- (double)__EXT_NATIVE__beat_map_onset_strength:(double)map arg1:(double)lane arg2:(double)index
{
    return __EXT_NATIVE__beat_map_onset_strength(map, lane, index);
}
- (double)__EXT_NATIVE__beat_map_onset_next:(double)map arg1:(double)lane arg2:(double)time
{
    return __EXT_NATIVE__beat_map_onset_next(map, lane, time);
}
- (double)__EXT_NATIVE__beat_map_level:(double)map arg1:(double)time
{
    return __EXT_NATIVE__beat_map_level(map, time);
}
- (double)__EXT_NATIVE__beat_map_band:(double)map arg1:(double)band arg2:(double)time
{
    return __EXT_NATIVE__beat_map_band(map, band, time);
}
- (double)__EXT_NATIVE__beat_map_bands:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_map_bands(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_map_spectrum:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_map_spectrum(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_map_pitch:(double)map arg1:(double)time arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__beat_map_pitch(map, time, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__beat_map_to_json:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_map_to_json(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_map_from_json:(char*)text
{
    return __EXT_NATIVE__beat_map_from_json(text);
}
- (char*)__EXT_NATIVE__beat_map_hash:(double)map
{
    return __EXT_NATIVE__beat_map_hash(map);
}
- (double)__EXT_NATIVE__beat_live_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_live_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_live_feed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_live_feed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_live_state:(double)live arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__beat_live_state(live, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__beat_live_band:(double)live arg1:(double)band
{
    return __EXT_NATIVE__beat_live_band(live, band);
}
- (double)__EXT_NATIVE__beat_live_bands:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_live_bands(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_live_spectrum:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__beat_live_spectrum(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__beat_live_pitch:(double)live arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__beat_live_pitch(live, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__beat_live_reset:(double)live
{
    return __EXT_NATIVE__beat_live_reset(live);
}
- (double)__EXT_NATIVE__beat_live_destroy:(double)live
{
    return __EXT_NATIVE__beat_live_destroy(live);
}
- (double)__EXT_NATIVE__GMBeat_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMBeat_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMBeat_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMBeat_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

