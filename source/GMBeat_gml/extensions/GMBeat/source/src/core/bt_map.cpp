#include "bt_map.h"
#include "bt_math.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <map>
#include <memory>

namespace beat
{

namespace
{

const char* kLaneNames[kLanes] = {"low", "mid", "high", "all"};
const char* kB64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

void num(std::string& s, std::int64_t v)
{
    char b[32];
    std::snprintf(b, sizeof b, "%lld", static_cast<long long>(v));
    s += b;
}

std::string base64(const std::vector<std::uint8_t>& v)
{
    std::string o;
    o.reserve((v.size() + 2) / 3 * 4);
    for (std::size_t i = 0; i < v.size(); i += 3)
    {
        const unsigned a = v[i], b = i + 1 < v.size() ? v[i + 1] : 0, c = i + 2 < v.size() ? v[i + 2] : 0;
        const unsigned t = (a << 16) | (b << 8) | c;
        o += kB64[(t >> 18) & 63];
        o += kB64[(t >> 12) & 63];
        o += i + 1 < v.size() ? kB64[(t >> 6) & 63] : '=';
        o += i + 2 < v.size() ? kB64[t & 63] : '=';
    }
    return o;
}

bool unbase64(const std::string& s, std::vector<std::uint8_t>& out)
{
    out.clear();
    unsigned acc = 0;
    int bits = 0;
    for (char ch : s)
    {
        if (ch == '=')
            break;
        const char* p = std::strchr(kB64, ch);
        if (!p || ch == 0)
            return false;
        acc = (acc << 6) | static_cast<unsigned>(p - kB64);
        bits += 6;
        if (bits >= 8)
        {
            bits -= 8;
            out.push_back(static_cast<std::uint8_t>((acc >> bits) & 255));
        }
    }
    return true;
}

// ---- a small JSON reader: enough for maps (objects, arrays, numbers, strings, true/false/null)
struct Value
{
    enum Kind { Null, Bool, Number, String, Array, Object } kind = Null;
    double number = 0;
    std::string text;
    std::vector<Value> items;
    std::map<std::string, Value> fields;
    const Value* get(const char* k) const
    {
        auto it = fields.find(k);
        return it == fields.end() ? nullptr : &it->second;
    }
};

struct Reader
{
    const char* p;
    const char* end;
    int depth = 0;
    void ws()
    {
        while (p < end && (*p == ' ' || *p == '\n' || *p == '\r' || *p == '\t'))
            ++p;
    }
    bool value(Value& v)
    {
        ws();
        if (p >= end || ++depth > 32)
            return false;
        bool ok = false;
        if (*p == '{')
        {
            v.kind = Value::Object;
            ++p;
            ws();
            if (p < end && *p == '}')
            {
                ++p;
                ok = true;
            }
            else
                for (;;)
                {
                    Value k;
                    ws();
                    if (!string(k))
                        break;
                    ws();
                    if (p >= end || *p != ':')
                        break;
                    ++p;
                    if (!value(v.fields[k.text]))
                        break;
                    ws();
                    if (p < end && *p == ',')
                    {
                        ++p;
                        continue;
                    }
                    if (p < end && *p == '}')
                    {
                        ++p;
                        ok = true;
                    }
                    break;
                }
        }
        else if (*p == '[')
        {
            v.kind = Value::Array;
            ++p;
            ws();
            if (p < end && *p == ']')
            {
                ++p;
                ok = true;
            }
            else
                for (;;)
                {
                    v.items.emplace_back();
                    if (!value(v.items.back()))
                        break;
                    ws();
                    if (p < end && *p == ',')
                    {
                        ++p;
                        continue;
                    }
                    if (p < end && *p == ']')
                    {
                        ++p;
                        ok = true;
                    }
                    break;
                }
        }
        else if (*p == '"')
            ok = string(v);
        else if (end - p >= 4 && std::memcmp(p, "true", 4) == 0)
        {
            v.kind = Value::Bool;
            v.number = 1;
            p += 4;
            ok = true;
        }
        else if (end - p >= 5 && std::memcmp(p, "false", 5) == 0)
        {
            v.kind = Value::Bool;
            p += 5;
            ok = true;
        }
        else if (end - p >= 4 && std::memcmp(p, "null", 4) == 0)
        {
            p += 4;
            ok = true;
        }
        else
            ok = number(v);
        --depth;
        return ok;
    }
    bool string(Value& v)
    {
        if (p >= end || *p != '"')
            return false;
        ++p;
        v.kind = Value::String;
        while (p < end && *p != '"')
        {
            if (*p == '\\' && p + 1 < end)
            {
                ++p;
                const char c = *p;
                v.text += c == 'n' ? '\n' : c == 't' ? '\t' : c == 'r' ? '\r' : c;
                if (c == 'u')
                    p += 4; // not used by maps: skipped
            }
            else
                v.text += *p;
            ++p;
        }
        if (p >= end)
            return false;
        ++p;
        return true;
    }
    // integers and plain decimals only, read exactly (no strtod: the locale could change the point)
    bool number(Value& v)
    {
        bool neg = false;
        if (p < end && *p == '-')
        {
            neg = true;
            ++p;
        }
        if (p >= end || *p < '0' || *p > '9')
            return false;
        double whole = 0;
        while (p < end && *p >= '0' && *p <= '9')
            whole = whole * 10 + (*p++ - '0');
        double frac = 0, scale = 1;
        if (p < end && *p == '.')
        {
            ++p;
            while (p < end && *p >= '0' && *p <= '9')
            {
                frac = frac * 10 + (*p++ - '0');
                scale *= 10;
            }
        }
        if (p < end && (*p == 'e' || *p == 'E'))
            return false;
        v.kind = Value::Number;
        v.number = (whole + frac / scale) * (neg ? -1 : 1);
        return true;
    }
};

bool asInt(const Value* v, std::int32_t& out, double lo, double hi)
{
    if (!v || v->kind != Value::Number || v->number < lo || v->number > hi)
        return false;
    out = static_cast<std::int32_t>(dm::round(v->number));
    return true;
}

double lerpTable(const std::vector<std::uint8_t>& t, int stride, int col, double rate, double time)
{
    if (t.empty() || stride <= 0 || rate <= 0)
        return 0;
    const std::size_t frames = t.size() / static_cast<std::size_t>(stride);
    double f = time * rate;
    if (!(f > 0))
        f = 0;
    std::size_t i = static_cast<std::size_t>(f);
    if (i >= frames - 1)
        return t[(frames - 1) * static_cast<std::size_t>(stride) + static_cast<std::size_t>(col)] / 255.0;
    const double a = t[i * static_cast<std::size_t>(stride) + static_cast<std::size_t>(col)];
    const double b = t[(i + 1) * static_cast<std::size_t>(stride) + static_cast<std::size_t>(col)];
    return (a + (b - a) * (f - static_cast<double>(i))) / 255.0;
}

} // namespace

std::uint32_t fnv32(const std::int16_t* x, std::size_t n)
{
    std::uint32_t h = 2166136261u;
    for (std::size_t i = 0; i < n; ++i)
    {
        const std::uint16_t v = static_cast<std::uint16_t>(x[i]);
        h = (h ^ (v & 255u)) * 16777619u;
        h = (h ^ (v >> 8)) * 16777619u;
    }
    return h;
}

std::string Map::json(bool withLevels) const
{
    std::string s;
    s.reserve(256 + beats.size() * 7 + (onsets[0].size() + onsets[1].size() + onsets[2].size() + onsets[3].size()) * 12);
    s += "{\"gmbeat\":1,\"duration_ms\":";
    num(s, durationMs);
    s += ",\"bpm_milli\":";
    num(s, bpmMilli);
    s += ",\"confidence\":";
    num(s, confidence);
    s += ",\"grid_fit\":";
    num(s, gridFit);
    s += ",\"period_us\":";
    num(s, periodUs);
    s += ",\"offset_us\":";
    num(s, offsetUs);
    s += ",\"downbeat\":";
    num(s, downbeat);
    s += ",\"bar_confidence\":";
    num(s, barConfidence);
    s += ",\"source\":{\"kind\":\"" + kind + "\",\"rate\":";
    num(s, sourceRate);
    s += ",\"channels\":";
    num(s, sourceChannels);
    s += ",\"pcm_hash\":";
    num(s, pcmHash);
    s += "},\"beats\":[";
    for (std::size_t i = 0; i < beats.size(); ++i)
    {
        if (i)
            s += ',';
        num(s, beats[i]);
    }
    s += "],\"onsets\":{";
    for (int l = 0; l < kLanes; ++l)
    {
        if (l)
            s += ',';
        s += '"';
        s += kLaneNames[l];
        s += "\":[";
        for (std::size_t i = 0; i < onsets[l].size(); ++i)
        {
            if (i)
                s += ',';
            s += '[';
            num(s, onsets[l][i].ms);
            s += ',';
            num(s, onsets[l][i].strength);
            s += ']';
        }
        s += ']';
    }
    s += '}';
    if (!pitchHz.empty())
    {
        s += ",\"pitch\":{\"hop\":";
        num(s, pitchHop);
        s += ",\"decihertz\":[";
        for (std::size_t i = 0; i < pitchHz.size(); ++i)
        {
            if (i)
                s += ',';
            num(s, dm::round(static_cast<double>(pitchHz[i]) * 10));
        }
        s += "],\"confidence\":\"" + base64(pitchConf) + "\"}";
    }
    if (withLevels && bands > 0 && !levels.empty())
    {
        s += ",\"levels\":{\"bands\":";
        num(s, bands);
        s += ",\"hop\":";
        num(s, levelHop);
        s += ",\"bands_data\":\"" + base64(levels) + "\",\"loudness_data\":\"" + base64(loudness) + "\"}";
    }
    s += '}';
    return s;
}

std::string Map::hash() const
{
    const std::string j = json(false);
    std::uint64_t h = 14695981039346656037ull;
    for (unsigned char c : j)
        h = (h ^ c) * 1099511628211ull;
    char b[24];
    std::snprintf(b, sizeof b, "%016llx", static_cast<unsigned long long>(h));
    return b;
}

bool Map::fromJson(const std::string& text, Map& out, std::string& why)
{
    Value root;
    Reader r{text.data(), text.data() + text.size()};
    if (!r.value(root) || root.kind != Value::Object)
    {
        why = "not JSON";
        return false;
    }
    const Value* tag = root.get("gmbeat");
    if (!tag || tag->kind != Value::Number || tag->number != 1)
    {
        why = "not a GMBeat map (no \"gmbeat\":1)";
        return false;
    }
    Map m;
    const double big = 2147483647.0;
    if (!asInt(root.get("duration_ms"), m.durationMs, 0, big) || !asInt(root.get("bpm_milli"), m.bpmMilli, 0, 1e7) ||
        !asInt(root.get("confidence"), m.confidence, 0, 1000) || !asInt(root.get("period_us"), m.periodUs, 0, big) ||
        !asInt(root.get("offset_us"), m.offsetUs, -big, big))
    {
        why = "a field is missing or out of range (duration_ms, bpm_milli, confidence, period_us, offset_us)";
        return false;
    }
    asInt(root.get("grid_fit"), m.gridFit, 0, 1000);
    asInt(root.get("downbeat"), m.downbeat, 0, 3);
    asInt(root.get("bar_confidence"), m.barConfidence, 0, 1000);
    if (const Value* src = root.get("source"))
    {
        if (const Value* k = src->get("kind"))
            m.kind = k->text;
        asInt(src->get("rate"), m.sourceRate, 0, 1e7);
        asInt(src->get("channels"), m.sourceChannels, 0, 1000);
        if (const Value* h = src->get("pcm_hash"); h && h->kind == Value::Number && h->number >= 0 && h->number <= 4294967295.0)
            m.pcmHash = static_cast<std::uint32_t>(h->number);
    }
    const Value* b = root.get("beats");
    if (!b || b->kind != Value::Array)
    {
        why = "no \"beats\" list";
        return false;
    }
    std::int32_t prev = -1;
    for (const Value& v : b->items)
    {
        std::int32_t ms;
        if (!asInt(&v, ms, 0, big) || ms < prev)
        {
            why = "beats must be whole milliseconds, in order";
            return false;
        }
        m.beats.push_back(prev = ms);
    }
    if (const Value* o = root.get("onsets"))
        for (int l = 0; l < kLanes; ++l)
            if (const Value* lane = o->get(kLaneNames[l]))
            {
                prev = -1;
                for (const Value& v : lane->items)
                {
                    Onset on;
                    if (v.kind != Value::Array || v.items.size() != 2 || !asInt(&v.items[0], on.ms, 0, big) || !asInt(&v.items[1], on.strength, 0, 1000) ||
                        on.ms < prev)
                    {
                        why = "onsets are [ms, strength] pairs, in order";
                        return false;
                    }
                    prev = on.ms;
                    m.onsets[l].push_back(on);
                }
            }
    if (const Value* p = root.get("pitch"))
    {
        std::int32_t rate = 0;
        const Value* d = p->get("decihertz");
        const Value* c = p->get("confidence");
        if (!asInt(p->get("hop"), rate, 1, 1e6) || !d || d->kind != Value::Array || !c || !unbase64(c->text, m.pitchConf) ||
            m.pitchConf.size() != d->items.size())
        {
            why = "\"pitch\" is damaged";
            return false;
        }
        m.pitchHop = rate;
        for (const Value& v : d->items)
            m.pitchHz.push_back(static_cast<float>(v.number / 10));
    }
    if (const Value* lv = root.get("levels"))
    {
        std::int32_t bands = 0, rate = 0;
        const Value* bd = lv->get("bands_data");
        const Value* ld = lv->get("loudness_data");
        if (!asInt(lv->get("bands"), bands, 1, 64) || !asInt(lv->get("hop"), rate, 1, 1e6) || !bd || !ld ||
            !unbase64(bd->text, m.levels) || !unbase64(ld->text, m.loudness) ||
            m.levels.size() != m.loudness.size() * static_cast<std::size_t>(bands))
        {
            why = "\"levels\" is damaged";
            return false;
        }
        m.bands = bands;
        m.levelHop = rate;
    }
    out = std::move(m);
    return true;
}

int Map::beatAt(double t) const
{
    const double ms = t * 1000;
    auto it = std::upper_bound(beats.begin(), beats.end(), ms, [](double v, std::int32_t b) { return v < b; });
    return static_cast<int>(it - beats.begin()) - 1;
}

double Map::bpmAt(int i) const
{
    if (beats.size() < 2)
        return bpmMilli / 1000.0;
    const int n = static_cast<int>(beats.size());
    const int a = std::max(0, std::min(n - 2, i - 2));
    const int b = std::min(n - 1, a + 4);
    const double span = beats[static_cast<std::size_t>(b)] - beats[static_cast<std::size_t>(a)];
    return span > 0 ? 60000.0 * (b - a) / span : bpmMilli / 1000.0;
}

int Map::onsetNext(int lane, double t) const
{
    const std::vector<Onset>& o = onsets[lane];
    const double ms = t * 1000;
    auto it = std::lower_bound(o.begin(), o.end(), ms, [](const Onset& a, double v) { return a.ms < v; });
    return static_cast<int>(it - o.begin());
}

double Map::level(double t) const { return lerpTable(loudness, 1, 0, levelRate(), t); }
double Map::band(double t, int b) const { return b < 0 || b >= bands ? 0 : lerpTable(levels, bands, b, levelRate(), t); }

Pitch Map::pitchAt(double t) const
{
    Pitch p;
    if (pitchHz.empty() || pitchHop <= 0 || !(t >= 0))
        return p;
    const std::size_t i = static_cast<std::size_t>(dm::round(t * pitchRate()));
    if (i >= pitchHz.size())
        return p;
    p.hz = pitchHz[i];
    p.confidence = pitchConf[i] / 255.0;
    return p;
}

} // namespace beat
