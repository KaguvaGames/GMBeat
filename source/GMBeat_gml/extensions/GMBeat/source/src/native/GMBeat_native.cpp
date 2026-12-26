// GMBeat extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). They check what they are given
// and change nothing when it is wrong. The analysis is in src/core; here are the handles, the jobs and their threads.
//
// Jobs run on up to two threads of their own. HTML5 has no threads: tools/web/bridge.js calls gmbt_pump every frame, which works
// on the jobs for a few milliseconds. Either way the callback goes through ExtensionCore's queue and comes on the game's thread.
#include "GMBeat_native.h"

#include "bt_analysis.h"
#include "bt_live.h"
#include "bt_map.h"
#include "bt_pitch.h"
#include "web.h"

#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdio>
#include <cstring>
#include <deque>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#if defined(__EMSCRIPTEN__)
#define GMBEAT_THREADS 0
#else
#define GMBEAT_THREADS 1
#endif

using gm::wire::GMBuffer;
using gm::wire::GMFunction;
using namespace beat;

#define GMBEAT_VERSION "1.0.0"

namespace
{

constexpr int kOk = 0, kNoHandle = -1, kInvalid = -2, kFailed = -3, kNoAudio = -4, kCancelled = -5;
[[maybe_unused]] constexpr int kMaxThreads = 2; // HTML5 has no threads

std::mutex errorMutex;
std::string lastError;
int fail(int code, const std::string& why)
{
    const std::lock_guard<std::mutex> lock(errorMutex);
    lastError = why;
    return code;
}
int ok()
{
    const std::lock_guard<std::mutex> lock(errorMutex);
    lastError.clear();
    return kOk;
}
bool good(double v) { return std::isfinite(v); }
double now()
{
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// One counter for maps, jobs and live analysers: a number is never two things
std::atomic<std::int64_t> counter{0};
double next() { return static_cast<double>(++counter); }

std::mutex mapMutex;
std::map<double, std::shared_ptr<const Map>> maps;
std::shared_ptr<const Map> findMap(double id)
{
    const std::lock_guard<std::mutex> lock(mapMutex);
    const auto it = maps.find(id);
    return it == maps.end() ? nullptr : it->second;
}
double addMap(std::unique_ptr<Map> m)
{
    const double id = next();
    const std::lock_guard<std::mutex> lock(mapMutex);
    maps[id] = std::shared_ptr<const Map>(std::move(m));
    return id;
}

// ------------------------------------------------------------------------------------------------ jobs

struct Job
{
    double id = 0;
    std::unique_ptr<Analyzer> analyzer;
    std::optional<GMFunction> callback;
    std::atomic<bool> cancel{false};
    std::atomic<double> progress{0};
    double started = 0;
};

class Jobs
{
public:
    double add(std::unique_ptr<Analyzer> a, std::optional<GMFunction> cb)
    {
        auto j = std::make_shared<Job>();
        j->id = next();
        j->analyzer = std::move(a);
        j->callback = std::move(cb);
        j->started = now();
        {
            const std::lock_guard<std::mutex> lock(mutex_);
            quit_ = false;
            waiting_.push_back(j);
            all_[j->id] = j;
#if GMBEAT_THREADS
            if (static_cast<int>(threads_.size()) < kMaxThreads && busy_ + static_cast<int>(waiting_.size()) > static_cast<int>(threads_.size()))
                threads_.emplace_back([this] { work(); });
#endif
        }
        wake_.notify_one();
        return j->id;
    }

    std::shared_ptr<Job> find(double id)
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        const auto it = all_.find(id);
        return it == all_.end() ? nullptr : it->second;
    }

    int count()
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        return static_cast<int>(all_.size());
    }

    // The game ends: no callback any more, threads end
    void shutdown()
    {
        std::vector<std::thread> t;
        {
            const std::lock_guard<std::mutex> lock(mutex_);
            quit_ = true;
            for (auto& j : all_)
            {
                j.second->cancel = true;
                j.second->callback.reset();
            }
            t.swap(threads_);
        }
        wake_.notify_all();
        for (auto& x : t)
            if (x.joinable())
                x.join();
        const std::lock_guard<std::mutex> lock(mutex_);
        waiting_.clear();
        all_.clear();
        busy_ = 0;
    }

    // HTML5: works on the first job for about ms milliseconds
    void pump(double ms)
    {
        const double until = now() + ms / 1000;
        while (now() < until)
        {
            std::shared_ptr<Job> j;
            {
                const std::lock_guard<std::mutex> lock(mutex_);
                if (waiting_.empty())
                    return;
                j = waiting_.front();
            }
            bool more = !j->cancel && j->analyzer->step(std::max(1.0, (until - now()) * 1000));
            j->progress = j->analyzer->progress();
            if (!more)
            {
                {
                    const std::lock_guard<std::mutex> lock(mutex_);
                    waiting_.pop_front();
                }
                finish(j);
            }
        }
    }

private:
    void work()
    {
        for (;;)
        {
            std::shared_ptr<Job> j;
            {
                std::unique_lock<std::mutex> lock(mutex_);
                wake_.wait(lock, [this] { return quit_ || !waiting_.empty(); });
                if (quit_)
                    return;
                j = waiting_.front();
                waiting_.pop_front();
                ++busy_;
            }
            while (!j->cancel && j->analyzer->step(50))
                j->progress = j->analyzer->progress();
            finish(j);
            const std::lock_guard<std::mutex> lock(mutex_);
            --busy_;
        }
    }

    void finish(const std::shared_ptr<Job>& j)
    {
        gm_structs::BeatResult r{};
        r.job = j->id;
        r.seconds = now() - j->started;
        if (j->cancel)
        {
            r.error = kCancelled;
            r.message = "cancelled";
        }
        else if (j->analyzer->failed())
        {
            r.error = kFailed;
            r.message = j->analyzer->error();
        }
        else
        {
            r.success = true;
            r.map = addMap(j->analyzer->take());
        }
        std::optional<GMFunction> cb;
        {
            const std::lock_guard<std::mutex> lock(mutex_);
            all_.erase(j->id);
            cb = j->callback;
            j->analyzer.reset();
        }
        if (cb)
            cb->call(r);
    }

    std::mutex mutex_;
    std::condition_variable wake_;
    std::deque<std::shared_ptr<Job>> waiting_;
    std::map<double, std::shared_ptr<Job>> all_;
    std::vector<std::thread> threads_;
    int busy_ = 0;
    bool quit_ = false;
};

Jobs& jobs()
{
    static Jobs j;
    return j;
}

int options(const std::optional<gm_structs::BeatOptions>& in, Options& o)
{
    if (!in)
        return kOk;
    o.minBpm = in->min_bpm.value_or(o.minBpm);
    o.maxBpm = in->max_bpm.value_or(o.maxBpm);
    o.keepAudio = in->keep_audio.value_or(o.keepAudio);
    o.pitch = in->pitch.value_or(o.pitch);
    o.bands = in->bands.value_or(o.bands);
    o.sensitivity = in->sensitivity.value_or(o.sensitivity);
    if (!good(o.minBpm) || !good(o.maxBpm) || o.minBpm < 30 || o.maxBpm > 300 || o.maxBpm < o.minBpm * 1.5)
        return fail(kInvalid, "min_bpm and max_bpm: 30 to 300, max_bpm at least 1.5 times min_bpm");
    if (o.bands < 1 || o.bands > 64)
        return fail(kInvalid, "bands: 1 to 64");
    if (!good(o.sensitivity) || o.sensitivity < 0.25 || o.sensitivity > 4)
        return fail(kInvalid, "sensitivity: 0.25 to 4");
    return kOk;
}

const unsigned char* readPart(const GMBuffer& b, double from, double count)
{
    const double length = static_cast<double>(b.length());
    if (!good(from) || !good(count) || from < 0 || count < 0 || from + count > length || std::floor(from) != from || std::floor(count) != count)
        return nullptr;
    const unsigned char* p = static_cast<const unsigned char*>(static_cast<const void*>(b.data())) + static_cast<std::size_t>(from);
    webReading(p, static_cast<std::size_t>(count));
    return p;
}

// Where n floats go in a buffer. nullptr = not there
unsigned char* floatsAt(const GMBuffer& b, std::optional<double> offset, int n)
{
    const double from = offset.value_or(0), length = static_cast<double>(b.length());
    if (!good(from) || from < 0 || std::floor(from) != from || from + 4.0 * n > length)
        return nullptr;
    return static_cast<unsigned char*>(b.data()) + static_cast<std::size_t>(from);
}
void putFloats(unsigned char* at, const float* v, int n)
{
    std::memcpy(at, v, static_cast<std::size_t>(n) * 4);
    webWritten(at, static_cast<std::size_t>(n) * 4);
}

gm_structs::BeatPitch pitchOf(const Pitch& p)
{
    gm_structs::BeatPitch r{};
    if (p.hz > 0)
    {
        r.hz = p.hz;
        r.midi = midiOf(p.hz);
        r.cents = (r.midi - std::floor(r.midi + 0.5)) * 100;
        r.note = noteName(r.midi);
        r.confidence = p.confidence;
    }
    return r;
}

double beatAtTime(const Map& m, double t)
{
    if (m.beats.empty())
        return -1;
    const double period = m.periodUs > 0 ? m.periodUs / 1e6 : 0.5;
    const int i = m.beatAt(t);
    const double b0 = m.beats.front() / 1000.0;
    if (i < 0)
        return (t - b0) / period;
    const double bi = m.beats[static_cast<std::size_t>(i)] / 1000.0;
    if (static_cast<std::size_t>(i) + 1 < m.beats.size())
    {
        const double bn = m.beats[static_cast<std::size_t>(i) + 1] / 1000.0;
        return i + (bn > bi ? (t - bi) / (bn - bi) : 0);
    }
    return i + (t - bi) / period;
}

// ------------------------------------------------------------------------------------------------ live

struct LiveSlot
{
    std::unique_ptr<Live> live;
    std::optional<GMFunction> callback;
    int rate = 0, channels = 0, format = 0;
};
std::map<double, LiveSlot> lives;
LiveSlot* findLive(double id)
{
    const auto it = lives.find(id);
    return it == lives.end() ? nullptr : &it->second;
}

} // namespace

#if defined(__EMSCRIPTEN__)
extern "C" __attribute__((used, visibility("default"))) void gmbt_pump(double ms) { jobs().pump(ms); }
#endif

// ------------------------------------------------------------------------------------------------ general

std::string beat_get_version() { return GMBEAT_VERSION; }
std::string beat_last_error()
{
    const std::lock_guard<std::mutex> lock(errorMutex);
    return lastError;
}

void beat_shutdown()
{
    jobs().shutdown();
    lives.clear();
    const std::lock_guard<std::mutex> lock(mapMutex);
    maps.clear();
}

// ------------------------------------------------------------------------------------------------ analysing

double beat_analyse_buffer(GMBuffer buffer, std::optional<double> offset, std::optional<double> size,
                           const std::optional<gm_structs::BeatOptions>& opts, const std::optional<GMFunction>& callback)
{
    Options o;
    if (const int e = options(opts, o))
        return e;
    const double from = offset.value_or(0), count = size.value_or(static_cast<double>(buffer.length()) - from);
    const unsigned char* p = readPart(buffer, from, count);
    if (!p)
        return fail(kInvalid, "offset and size go beyond the buffer");
    if (count < 16)
        return fail(kInvalid, "that is too short for a sound file");
    auto d = std::make_unique<Decoder>();
    const std::string why = d->openFile(std::vector<unsigned char>(p, p + static_cast<std::size_t>(count)));
    if (!why.empty())
        return fail(kFailed, why);
    const double id = jobs().add(std::make_unique<Analyzer>(std::move(d), o), callback);
    ok();
    return id;
}

double beat_analyse_pcm(GMBuffer buffer, double offset, double frames, std::int32_t rate, std::int32_t channels, std::int32_t format,
                        const std::optional<gm_structs::BeatOptions>& opts, const std::optional<GMFunction>& callback)
{
    Options o;
    if (const int e = options(opts, o))
        return e;
    if (format != 0 && format != 1)
        return fail(kInvalid, "format: a BeatFormat");
    if (rate < 8000 || rate > 192000)
        return fail(kInvalid, "rate: 8000 to 192000");
    if (channels < 1 || channels > 8)
        return fail(kInvalid, "channels: 1 to 8");
    if (!good(frames) || frames < 1)
        return fail(kInvalid, "frames: at least 1");
    const double bytes = frames * channels * (format == 0 ? 2 : 4);
    const unsigned char* p = readPart(buffer, offset, bytes);
    if (!p)
        return fail(kInvalid, "offset and frames go beyond the buffer");
    auto d = std::make_unique<Decoder>();
    const std::string why = d->openPcm(std::vector<unsigned char>(p, p + static_cast<std::size_t>(bytes)), rate, channels, format);
    if (!why.empty())
        return fail(kFailed, why);
    const double id = jobs().add(std::make_unique<Analyzer>(std::move(d), o), callback);
    ok();
    return id;
}

double beat_job_progress(double job)
{
    const auto j = jobs().find(job);
    return j ? static_cast<double>(j->progress) : -1;
}

std::int32_t beat_job_cancel(double job)
{
    const auto j = jobs().find(job);
    if (!j)
        return fail(kNoHandle, "no job has that number (any more)");
    j->cancel = true;
    return ok();
}

std::int32_t beat_job_count() { return jobs().count(); }

// ------------------------------------------------------------------------------------------------ maps

bool beat_map_exists(double map) { return findMap(map) != nullptr; }

std::int32_t beat_map_destroy(double map)
{
    const std::lock_guard<std::mutex> lock(mapMutex);
    if (maps.erase(map) == 0)
        return fail(kNoHandle, "no map has that number (any more)");
    return ok();
}

std::int32_t beat_map_count()
{
    const std::lock_guard<std::mutex> lock(mapMutex);
    return static_cast<std::int32_t>(maps.size());
}

std::optional<gm_structs::BeatInfo> beat_map_info(double map)
{
    const auto m = findMap(map);
    if (!m)
        return std::nullopt;
    gm_structs::BeatInfo r{};
    r.duration = m->durationMs / 1000.0;
    r.bpm = m->bpmMilli / 1000.0;
    r.confidence = m->confidence / 1000.0;
    r.grid_fit = m->gridFit / 1000.0;
    r.period = m->periodUs / 1e6;
    r.offset = m->offsetUs / 1e6;
    r.downbeat = m->downbeat;
    r.beats = static_cast<std::int32_t>(m->beats.size());
    r.onsets = static_cast<std::int32_t>(m->onsets[kAll].size());
    r.bands = m->bands;
    r.has_audio = !m->pcm.empty();
    r.has_pitch = !m->pitchHz.empty();
    r.kind = m->kind;
    r.source_rate = m->sourceRate;
    r.source_channels = m->sourceChannels;
    r.hash = m->hash();
    return r;
}

std::int32_t beat_map_beat_count(double map)
{
    const auto m = findMap(map);
    return m ? static_cast<std::int32_t>(m->beats.size()) : 0;
}

double beat_map_beat_time(double map, std::int32_t index)
{
    const auto m = findMap(map);
    if (!m || index < 0 || static_cast<std::size_t>(index) >= m->beats.size())
        return -1;
    return m->beats[static_cast<std::size_t>(index)] / 1000.0;
}

double beat_map_beat_at(double map, double time)
{
    const auto m = findMap(map);
    return m && good(time) ? beatAtTime(*m, time) : -1;
}

std::optional<gm_structs::BeatPosition> beat_map_position(double map, double time)
{
    const auto m = findMap(map);
    if (!m || !good(time))
        return std::nullopt;
    gm_structs::BeatPosition r{};
    const int i = m->beatAt(time);
    const double period = m->periodUs > 0 ? m->periodUs / 1e6 : 0;
    r.beat = i;
    if (m->beats.empty())
    {
        r.beat = -1;
        r.previous = r.next = -1;
        return r;
    }
    const double f = beatAtTime(*m, time);
    r.phase = f - std::floor(f);
    const int whole = static_cast<int>(std::floor(f));
    r.bar_beat = ((whole - m->downbeat) % 4 + 4) % 4;
    if (i < 0)
    {
        r.previous = m->beats.front() / 1000.0 - period;
        r.next = m->beats.front() / 1000.0;
        r.bpm = m->bpmMilli / 1000.0;
    }
    else
    {
        r.previous = m->beats[static_cast<std::size_t>(i)] / 1000.0;
        r.next = static_cast<std::size_t>(i) + 1 < m->beats.size() ? m->beats[static_cast<std::size_t>(i) + 1] / 1000.0 : r.previous + period;
        r.bpm = m->bpmAt(i);
    }
    return r;
}

std::int32_t beat_map_onset_count(double map, std::int32_t lane)
{
    const auto m = findMap(map);
    return m && lane >= 0 && lane < kLanes ? static_cast<std::int32_t>(m->onsets[lane].size()) : 0;
}

double beat_map_onset_time(double map, std::int32_t lane, std::int32_t index)
{
    const auto m = findMap(map);
    if (!m || lane < 0 || lane >= kLanes || index < 0 || static_cast<std::size_t>(index) >= m->onsets[lane].size())
        return -1;
    return m->onsets[lane][static_cast<std::size_t>(index)].ms / 1000.0;
}

double beat_map_onset_strength(double map, std::int32_t lane, std::int32_t index)
{
    const auto m = findMap(map);
    if (!m || lane < 0 || lane >= kLanes || index < 0 || static_cast<std::size_t>(index) >= m->onsets[lane].size())
        return 0;
    return m->onsets[lane][static_cast<std::size_t>(index)].strength / 1000.0;
}

std::int32_t beat_map_onset_next(double map, std::int32_t lane, double time)
{
    const auto m = findMap(map);
    if (!m || lane < 0 || lane >= kLanes || !good(time))
        return 0;
    return m->onsetNext(lane, time);
}

double beat_map_level(double map, double time)
{
    const auto m = findMap(map);
    return m && good(time) ? m->level(time) : 0;
}

double beat_map_band(double map, std::int32_t band, double time)
{
    const auto m = findMap(map);
    return m && good(time) ? m->band(time, band) : 0;
}

std::int32_t beat_map_bands(double map, double time, GMBuffer buffer, std::optional<double> offset)
{
    const auto m = findMap(map);
    if (!m)
        return fail(kNoHandle, "no map has that number (any more)");
    if (!good(time))
        return fail(kInvalid, "time must be a number");
    unsigned char* at = floatsAt(buffer, offset, m->bands);
    if (!at)
        return fail(kInvalid, "the buffer is too short for that many floats");
    std::vector<float> v(static_cast<std::size_t>(m->bands));
    for (int b = 0; b < m->bands; ++b)
        v[static_cast<std::size_t>(b)] = static_cast<float>(m->band(time, b));
    putFloats(at, v.data(), m->bands);
    ok();
    return m->bands;
}

std::int32_t beat_map_spectrum(double map, double time, std::int32_t bins, GMBuffer buffer, std::optional<double> offset)
{
    const auto m = findMap(map);
    if (!m)
        return fail(kNoHandle, "no map has that number (any more)");
    if (bins < 1 || bins > 512 || !good(time))
        return fail(kInvalid, "bins: 1 to 512");
    if (m->pcm.empty())
        return fail(kNoAudio, "the map has no samples: BeatOptions.keep_audio");
    unsigned char* at = floatsAt(buffer, offset, bins);
    if (!at)
        return fail(kInvalid, "the buffer is too short for that many floats");
    std::vector<float> v(static_cast<std::size_t>(bins));
    spectrum(m->pcm.data(), m->pcm.size(), static_cast<std::int64_t>(std::floor(time * kRate)), bins, v.data());
    putFloats(at, v.data(), bins);
    ok();
    return bins;
}

std::optional<gm_structs::BeatPitch> beat_map_pitch(double map, double time)
{
    const auto m = findMap(map);
    if (!m || !good(time))
        return std::nullopt;
    if (!m->pitchHz.empty())
        return pitchOf(m->pitchAt(time));
    if (m->pcm.size() < static_cast<std::size_t>(kPitchSpan))
        return pitchOf(Pitch{});
    std::int64_t s = static_cast<std::int64_t>(std::floor(time * kRate)) - kPitchSpan / 2;
    s = std::max<std::int64_t>(0, std::min<std::int64_t>(s, static_cast<std::int64_t>(m->pcm.size()) - kPitchSpan));
    return pitchOf(yin(m->pcm.data() + s, kPitchSpan));
}

std::string beat_map_to_json(double map, std::optional<bool> levels)
{
    const auto m = findMap(map);
    if (!m)
    {
        fail(kNoHandle, "no map has that number (any more)");
        return "";
    }
    ok();
    return m->json(levels.value_or(false));
}

double beat_map_from_json(std::string_view text)
{
    auto m = std::make_unique<Map>();
    std::string why;
    if (!Map::fromJson(std::string(text), *m, why))
        return fail(kFailed, "not a beat map: " + why);
    const double id = addMap(std::move(m));
    ok();
    return id;
}

std::string beat_map_hash(double map)
{
    const auto m = findMap(map);
    return m ? m->hash() : "";
}

// ------------------------------------------------------------------------------------------------ live

double beat_live_create(std::int32_t rate, std::int32_t channels, std::int32_t format, const std::optional<gm_structs::BeatLiveOptions>& opts,
                        const std::optional<GMFunction>& callback)
{
    if (format != 0 && format != 1)
        return fail(kInvalid, "format: a BeatFormat");
    if (rate < 8000 || rate > 192000)
        return fail(kInvalid, "rate: 8000 to 192000");
    if (channels < 1 || channels > 8)
        return fail(kInvalid, "channels: 1 to 8");
    double minBpm = 70, maxBpm = 180, sens = 1;
    int bands = 16;
    if (opts)
    {
        minBpm = opts->min_bpm.value_or(minBpm);
        maxBpm = opts->max_bpm.value_or(maxBpm);
        bands = opts->bands.value_or(bands);
        sens = opts->sensitivity.value_or(sens);
    }
    if (!good(minBpm) || !good(maxBpm) || minBpm < 30 || maxBpm > 300 || maxBpm < minBpm * 1.5)
        return fail(kInvalid, "min_bpm and max_bpm: 30 to 300, max_bpm at least 1.5 times min_bpm");
    if (bands < 1 || bands > 64)
        return fail(kInvalid, "bands: 1 to 64");
    if (!good(sens) || sens < 0.25 || sens > 4)
        return fail(kInvalid, "sensitivity: 0.25 to 4");
    const double id = next();
    LiveSlot& s = lives[id];
    s.live = std::make_unique<Live>(rate, channels, format, bands, minBpm, maxBpm, sens);
    s.callback = callback;
    s.rate = rate;
    s.channels = channels;
    s.format = format;
    ok();
    return id;
}

std::int32_t beat_live_feed(double live, GMBuffer buffer, double offset, double frames)
{
    LiveSlot* s = findLive(live);
    if (!s)
        return fail(kNoHandle, "no live analyser has that number (any more)");
    if (!good(frames) || frames < 0 || frames > 192000.0 * 60)
        return fail(kInvalid, "frames: 0 to a minute");
    const double bytes = frames * s->channels * (s->format == 0 ? 2 : 4);
    const unsigned char* p = readPart(buffer, offset, bytes);
    if (!p)
        return fail(kInvalid, "offset and frames go beyond the buffer");
    const int n = s->live->feed(p, static_cast<std::size_t>(frames));
    if (s->callback)
    {
        for (const LiveOnset& o : s->live->recent())
        {
            gm_structs::BeatLiveEvent e{};
            e.type = gm_enums::BeatLiveEventType::Onset;
            e.lane = o.lane;
            e.strength = o.strength;
            e.time = o.time;
            e.live = live;
            s->callback->call(e);
        }
        const LiveState& st = s->live->state();
        for (int b = 0; b < st.newBeats; ++b)
        {
            gm_structs::BeatLiveEvent e{};
            e.type = gm_enums::BeatLiveEventType::Beat;
            e.count = st.beats - st.newBeats + b + 1;
            e.value = st.bpm;
            e.strength = st.confidence;
            e.time = st.time;
            e.live = live;
            s->callback->call(e);
        }
    }
    ok();
    return n;
}

std::optional<gm_structs::BeatLiveState> beat_live_state(double live)
{
    LiveSlot* s = findLive(live);
    if (!s)
        return std::nullopt;
    const LiveState& st = s->live->state();
    gm_structs::BeatLiveState r{};
    r.time = st.time;
    r.bpm = st.bpm;
    r.confidence = st.confidence;
    r.beats = st.beats;
    r.phase = st.phase;
    r.onsets = st.onsets;
    r.level = st.level;
    r.last_onset = st.onsets > 0 ? st.last.time : -1;
    return r;
}

double beat_live_band(double live, std::int32_t band)
{
    LiveSlot* s = findLive(live);
    return s ? s->live->band(band) : 0;
}

std::int32_t beat_live_bands(double live, GMBuffer buffer, std::optional<double> offset)
{
    LiveSlot* s = findLive(live);
    if (!s)
        return fail(kNoHandle, "no live analyser has that number (any more)");
    const int n = s->live->bands();
    unsigned char* at = floatsAt(buffer, offset, n);
    if (!at)
        return fail(kInvalid, "the buffer is too short for that many floats");
    std::vector<float> v(static_cast<std::size_t>(n));
    for (int b = 0; b < n; ++b)
        v[static_cast<std::size_t>(b)] = static_cast<float>(s->live->band(b));
    putFloats(at, v.data(), n);
    ok();
    return n;
}

std::int32_t beat_live_spectrum(double live, std::int32_t bins, GMBuffer buffer, std::optional<double> offset)
{
    LiveSlot* s = findLive(live);
    if (!s)
        return fail(kNoHandle, "no live analyser has that number (any more)");
    if (bins < 1 || bins > 512)
        return fail(kInvalid, "bins: 1 to 512");
    unsigned char* at = floatsAt(buffer, offset, bins);
    if (!at)
        return fail(kInvalid, "the buffer is too short for that many floats");
    std::vector<float> v(static_cast<std::size_t>(bins));
    s->live->spectrumNow(bins, v.data());
    putFloats(at, v.data(), bins);
    ok();
    return bins;
}

std::optional<gm_structs::BeatPitch> beat_live_pitch(double live)
{
    LiveSlot* s = findLive(live);
    if (!s)
        return std::nullopt;
    return pitchOf(s->live->pitchNow());
}

std::int32_t beat_live_reset(double live)
{
    LiveSlot* s = findLive(live);
    if (!s)
        return fail(kNoHandle, "no live analyser has that number (any more)");
    s->live->reset();
    return ok();
}

std::int32_t beat_live_destroy(double live)
{
    if (lives.erase(live) == 0)
        return fail(kNoHandle, "no live analyser has that number (any more)");
    return ok();
}
