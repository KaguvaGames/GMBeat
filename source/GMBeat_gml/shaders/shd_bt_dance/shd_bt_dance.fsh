// The dance: a hall full of robots that land on every beat of the song. The wall behind them shows its 16 bands, the floor its notes.
// Everything is worked out here, for every point of the picture: no models, no pictures.
precision highp float;
varying vec2 v_uv;

uniform vec4 u_view;     // aspect, seconds, lens, which colours (0..1)
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_beat;     // pulse of the beat, flash of the bar, loudness, seconds since the last note
uniform vec4 u_count;    // beats so far, part of the beat 0..1, which beat of the bar, how strong the last note was
uniform vec4 u_band[4];

const float CELL = 1.75;
const float WALL = 15.0;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float band(float k)
{
    k = clamp(k, 0.0, 15.0);
    float g = floor(k / 4.0);
    float r = k - g * 4.0;
    vec4 b = g < 0.5 ? u_band[0] : (g < 1.5 ? u_band[1] : (g < 2.5 ? u_band[2] : u_band[3]));
    return r < 0.5 ? b.x : (r < 1.5 ? b.y : (r < 2.5 ? b.z : b.w));
}
vec3 tint(float h) { return 0.55 + 0.45 * cos(6.2832 * (h + vec3(0.0, 0.33, 0.67))); }
float ball(vec3 p, vec3 c, vec3 r) { vec3 q = (p - c) / r; return (length(q) - 1.0) * min(r.x, min(r.y, r.z)); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float soft(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

// how high the robot of a cell is now, and how flat it is as it lands
vec2 hop(vec2 id)
{
    float r = hash(id + 3.1);
    float f = u_count.y;
    float high = (0.20 + 0.34 * r) * (0.55 + 0.6 * u_beat.z);
    float way = r > 0.86 ? 0.0 : 1.0;                       // some only swing
    float late = 0.05 * hash(id + 9.0);
    f = fract(f - late + 1.0);
    return vec2(way * high * 4.0 * f * (1.0 - f), exp(-f * 9.0) * (0.5 + 0.5 * way));
}

// 1 body, 2 face, 3 eyes, 4 dark, 5 chest light, 6 ears (headphones)
void robot(vec3 p, vec2 id)
{
    float r1 = hash(id + 1.7);
    float r2 = hash(id + 5.3);
    vec2 h = hop(id);
    float b = u_count.x + u_count.y;
    float side = mod(u_count.x + floor(r1 * 2.0), 2.0) < 0.5 ? 1.0 : -1.0;
    float e = smoothstep(0.0, 0.55, u_count.y);
    float swing = side * mix(-1.0, 1.0, e);
    p.y -= h.x;
    vec3 f = p;                                             // the feet stay straight
    p.y += 0.10 * h.y;
    p.y /= 1.0 - 0.14 * h.y;
    p.xz = turn(swing * (0.16 + 0.34 * step(0.86, hash(id + 3.1)))) * p.xz;
    p.x += swing * 0.05 * p.y;
    float body = box(p - vec3(0.0, 0.62, 0.0), vec3(0.30 - 0.05 * (0.62 - p.y), 0.27, 0.22), 0.13);
    add(body, 1.0);
    vec3 q = p - vec3(0.0, 1.22 + 0.03 * h.x, 0.0);
    q.xy = turn(-swing * 0.12) * q.xy;
    float form = r2 < 0.5 ? box(q, vec3(0.38, 0.28, 0.29), 0.15) : ball(q, vec3(0.0), vec3(0.40, 0.33, 0.33));
    add(form, 1.0);
    float face = r2 < 0.5 ? box(q - vec3(0.0, 0.0, -0.20), vec3(0.30, 0.19, 0.12), 0.10) : ball(q, vec3(0.0, 0.0, -0.10), vec3(0.315, 0.215, 0.255));
    add(face, 2.0);
    add(rod(p, vec3(0.0, 0.85, 0.0), vec3(0.0, 1.0, 0.0), 0.10), 4.0);
    vec3 m = vec3(abs(q.x), q.yz);
    add(max(length((m - vec3(0.42, 0.0, 0.0)).yz) - 0.15, abs(m.x - 0.42) - 0.055) - 0.02, 6.0);
    if (r1 < 0.45) add(max(abs(length(q.xy) - 0.43) - 0.025, max(abs(q.z) - 0.05, -q.y)), 6.0);
    else { add(rod(q, vec3(0.0, 0.25, 0.0), vec3(-swing * 0.05, 0.50, 0.0), 0.018), 4.0); add(length(q - vec3(-swing * 0.05, 0.53, 0.0)) - 0.06, 5.0); }
    add(length(p - vec3(0.0, 0.66, -0.20)) - 0.075, 5.0);
    // arms: up on the strong beats, or swinging
    float up = r2 > 0.35 ? 0.5 + 0.5 * cos(3.14159 * (b + floor(r1 * 2.0))) : 0.25;
    up = up * up * (3.0 - 2.0 * up);
    for (int i = 0; i < 2; i++)
    {
        float s = i == 0 ? 1.0 : -1.0;
        vec3 a = vec3(s * 0.33, 0.80, 0.0);
        float u = clamp(up + s * swing * 0.25, 0.0, 1.0);
        vec3 w = a + vec3(s * (0.22 + 0.04 * u), mix(-0.20, 0.10, u), -0.06);
        vec3 k = w + vec3(s * mix(-0.02, 0.02, u), mix(-0.14, 0.34, u), mix(-0.20, -0.05, u));
        add(soft(rod(p, a, w, 0.055), rod(p, w, k, 0.055), 0.02), 4.0);
        add(length(p - k) - 0.095, 1.0);
        vec3 t = vec3(s * 0.15, 0.06 - 0.5 * h.x * 0.25, 0.0);
        add(rod(f, vec3(s * 0.14, 0.42, 0.0), t, 0.07), 4.0);
        add(box(f - t - vec3(0.0, 0.0, -0.06), vec3(0.11, 0.065, 0.17), 0.055), 1.0);
    }
}

vec2 scene(vec3 p)
{
    best = vec2(WALL - p.z, 20.0);
    if (p.y > 2.5) { add(p.y - 2.2, 0.0); return best; }
    vec2 g = p.xz / CELL;
    vec2 id = floor(g + 0.5);
    id.y = clamp(id.y, -1.0, 6.0);
    vec2 q = p.xz - id * CELL;
    vec2 old = best;
    best = vec2(60.0, 0.0);
    robot(vec3(q.x, p.y, q.y), id);
    best.x = min(best.x * 0.88, max(CELL * 0.5 - (abs(q.y) > CELL * 0.5 ? abs(q.x) : max(abs(q.x), abs(q.y))), 0.0) + 0.16);
    if (old.x < best.x) best = old;
    return best;
}

vec3 wall(vec3 p)
{
    // a wall of lamps: the 16 bands, from the middle to both sides
    vec2 g = vec2(p.x * 1.55, p.y * 2.3);
    vec2 w = fract(g) - 0.5;
    vec2 i = floor(g);
    float k = floor(abs(i.x + 0.5) / 2.0);
    float lev = band(k) * 17.0;
    float on = step(i.y, lev) * step(k, 15.0);
    float lamp = smoothstep(0.46, 0.34, max(abs(w.x), abs(w.y)));
    float peak = smoothstep(1.6, 0.0, abs(i.y - lev));
    vec3 c = mix(tint(0.56 - i.y * 0.018), tint(0.90 + i.y * 0.03), u_view.w);
    vec3 r = c * lamp * (0.035 + on * (0.75 + 0.5 * u_beat.x)) + vec3(1.0) * lamp * peak * on * 0.5;
    // behind them rings that run outwards from every strong beat
    float l = length(p.xy - vec2(0.0, 3.4));
    r += c.brg * 0.35 * lamp * smoothstep(0.9, 0.0, abs(l - 22.0 * u_count.y)) * (1.0 - u_count.y) * (1.0 - on);
    return r * (0.9 + 0.5 * u_beat.y);
}

vec3 floor_light(vec2 p)
{
    vec2 g = p / (CELL * 0.5) + 0.5;
    vec2 i = floor(g);
    vec2 w = abs(fract(g) - 0.5);
    float lamp = smoothstep(0.47, 0.41, max(w.x, w.y));
    float r = hash(i + floor(u_count.x) * 0.37);
    float l = length(i * CELL * 0.5 - vec2(0.0, 2.0));
    float wave = smoothstep(2.2, 0.0, abs(l - 1.0 - 15.0 * u_beat.w)) * exp(-u_beat.w * 2.6) * u_count.w;
    float on = step(0.60, r) * (0.30 + 0.7 * u_beat.x);
    vec3 c = mix(tint(0.22 + 0.30 * hash(i) + 0.04 * u_count.z), tint(0.80 + 0.28 * hash(i) + 0.05 * u_count.z), u_view.w);
    return c * lamp * (0.05 + 0.55 * on + 1.3 * wave) + c * 0.02;
}

// beams from the ceiling: they turn to a new place on every bar
vec3 beams(vec3 o, vec3 d, float far)
{
    vec3 c = vec3(0.0);
    for (int i = 0; i < 6; i++)
    {
        float k = float(i) - 2.5;
        float a = sin((u_count.x + smoothstep(0.0, 0.7, u_count.y)) * 0.7854 + k * 1.3);
        vec3 p = vec3(k * 3.6, 9.0, 12.5);
        vec3 v = normalize(vec3(a * 0.55, -1.0, -0.62 + 0.25 * cos(k * 2.0 + u_count.x * 0.5)));
        // the nearest points of the two lines
        vec3 w = o - p;
        float b = dot(d, v);
        float q = 1.0 - b * b;
        float t = clamp((b * dot(v, w) - dot(d, w)) / max(q, 0.001), 0.0, far);
        float s = max(dot(o + d * t - p, v), 0.0);
        float l = length(o + d * t - p - v * s);
        float r = 0.05 + s * 0.085;
        vec3 l3 = mix(tint(0.20 + 0.07 * float(i)), tint(0.86 + 0.07 * float(i)), u_view.w);
        c += l3 * smoothstep(r, r * 0.25, l) * 0.30 / (0.6 + 0.16 * s) * (0.45 + 0.9 * u_beat.x) * step(s, 11.0) / max(sqrt(q), 0.35);
    }
    return c;
}

void main()
{
    vec2 uv = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    vec3 f = normalize(u_look - u_eye);
    vec3 s = normalize(cross(vec3(0.0, 1.0, 0.0), f));
    vec3 u = cross(f, s);
    vec3 d = normalize(f * u_view.z + s * uv.x + u * uv.y);
    vec3 o = u_eye;
    vec3 key = normalize(vec3(-0.45, 0.75, -0.62));
    vec3 back = mix(vec3(0.20, 0.55, 1.0), vec3(1.0, 0.30, 0.60), u_view.w);
    vec3 fog = mix(vec3(0.035, 0.05, 0.14), vec3(0.11, 0.03, 0.10), u_view.w);

    vec3 c = vec3(0.0);
    float weight = 1.0;
    float job = 0.0;        // 0 the ray, 1 to 4 the normal, 5 openness. One loop, or the shader takes half a minute to get ready
    float t = 0.02;
    float id = 0.0;
    float done = 0.0;       // 0 the picture itself, 1 what the floor mirrors
    float first = 60.0;
    vec3 n = vec3(0.0);
    vec3 at = o;
    vec3 ro = o;
    vec3 rd = d;
    float ground = rd.y < -0.0005 ? -ro.y / rd.y : 1000.0;
    for (int i = 0; i < 190; i++)
    {
        vec3 k = job < 1.5 ? vec3(1.0, -1.0, -1.0) : (job < 2.5 ? vec3(-1.0, -1.0, 1.0) : (job < 3.5 ? vec3(-1.0, 1.0, -1.0) : vec3(1.0)));
        vec3 p = job < 0.5 ? ro + rd * t : (job < 4.5 ? at + k * 0.003 : at + n * 0.14);
        vec2 r = scene(p);
        if (job < 0.5)
        {
            if (t > ground && done < 0.5)
            {
                // the floor: its lamps, the shade below the robots, and the way goes on to what it mirrors
                p = ro + rd * ground;
                first = ground;
                vec2 cell = floor(p.xz / CELL + 0.5);
                cell.y = clamp(cell.y, -1.0, 6.0);
                vec2 q = p.xz - cell * CELL;
                float up = hop(cell).x;
                float shade = 1.0 - 0.8 * exp(-dot(q, q) * mix(9.0, 4.0, clamp(up * 2.0, 0.0, 1.0))) * exp(-up * 2.0);
                float mist = exp(-ground * 0.045);
                c += mix(fog, floor_light(p.xz) * shade + vec3(0.012, 0.012, 0.02), mist);
                weight = mist * (0.16 + 0.60 * pow(1.0 - max(-rd.y, 0.0), 4.0));
                done = 1.0;
                ro = p + vec3(0.0, 0.004, 0.0);
                rd = normalize(vec3(rd.x, -rd.y, rd.z) + 0.006 * vec3(sin(p.x * 31.0), 0.0, sin(p.z * 27.0)));
                ground = 1000.0;
                t = 0.03;
                continue;
            }
            if (r.x < 0.0013 * t + 0.0006)
            {
                id = r.y;
                at = p;
                if (id > 19.0)
                {
                    if (done < 0.5) first = t;
                    c += weight * mix(fog, wall(p), exp(-t * 0.012));
                    break;
                }
                job = 1.0;
                n = vec3(0.0);
            }
            else t += r.x;
            if (t > 80.0) { c += weight * fog; break; }
        }
        else if (job < 4.5) { n += k * r.x; job += 1.0; if (job > 4.5) n = normalize(n); }
        else
        {
            float ao = clamp(0.3 + 0.7 * r.x / 0.14, 0.0, 1.0);
            vec2 cell = floor(at.xz / CELL + 0.5);
            cell.y = clamp(cell.y, -1.0, 6.0);
            float r1 = hash(cell + 11.0);
            vec3 own = vec3(0.0);
            vec3 b = mix(tint(r1), vec3(0.95, 0.93, 0.9), r1 > 0.72 ? 0.85 : 0.18);
            vec3 eye = mix(vec3(0.30, 0.95, 1.0), vec3(1.0, 0.85, 0.35), step(0.5, hash(cell + 2.0)));
            float gloss = 0.35;
            if (abs(id - 2.0) < 0.5)
            {
                b = vec3(0.015, 0.02, 0.04);
                gloss = 0.9;
                // the eyes, drawn on the face: they smile as it lands
                float swing = (mod(u_count.x + floor(hash(cell + 1.7) * 2.0), 2.0) < 0.5 ? 1.0 : -1.0) * mix(-1.0, 1.0, smoothstep(0.0, 0.55, u_count.y));
                vec2 h = hop(cell);
                vec2 q = vec2(at.x - cell.x * CELL, at.y - h.x);
                q.x += swing * 0.05 * q.y - swing * 0.06;
                q.y = (q.y + 0.10 * h.y) / (1.0 - 0.14 * h.y) - 1.23;
                q.x = abs(q.x) - 0.13;
                float open_ = max(0.0, 1.0 - 1.6 * u_beat.x);
                float eye_d = mix(length(vec2(abs(length(q + vec2(0.0, 0.05)) - 0.075), min(q.y + 0.03, 0.0))), length(q * vec2(1.25, 1.0)) - 0.045, step(0.4, open_));
                own = eye * 1.7 * smoothstep(0.022, 0.006, eye_d);
                own += eye * 0.25 * exp(-max(eye_d, 0.0) * 22.0);
            }
            else if (abs(id - 4.0) < 0.5) b = vec3(0.10, 0.11, 0.14);
            else if (abs(id - 5.0) < 0.5) own = eye * (0.25 + 1.5 * u_beat.x);
            else if (abs(id - 6.0) < 0.5) { b = vec3(0.16, 0.16, 0.19); own = eye * 0.5 * u_beat.x * smoothstep(0.4, 0.9, abs(n.x)); }
            float li = max(dot(n, key), 0.0);
            vec3 v = floor_light(at.xz);
            vec3 l = vec3(1.0, 0.90, 0.80) * li * (0.85 + 0.25 * u_beat.y);
            l += vec3(0.10, 0.11, 0.20) * (0.5 + 0.5 * n.y);
            l += v * 1.2 * max(-n.y * 0.6 + 0.5, 0.0) * exp(-at.y * 1.2);
            l += back * max(n.z * 0.8 + 0.2 * n.y, 0.0) * (0.7 + 1.2 * u_beat.x);
            vec3 x = b * l * ao + own;
            float rim = pow(1.0 - max(dot(-rd, n), 0.0), 3.0);
            x += back * rim * (0.35 + 0.75 * u_beat.x) * ao * (0.4 + 0.6 * max(n.y, 0.0));
            x += gloss * pow(max(dot(reflect(rd, n), key), 0.0), 30.0) * vec3(1.0, 0.95, 0.9) * 0.9;
            x += gloss * 0.30 * back * smoothstep(0.1, 0.9, reflect(rd, n).z);
            c += weight * mix(fog, x, exp(-t * 0.040));
            if (done < 0.5) first = t;
            break;
        }
    }
    if (ground < first) first = ground;
    c += beams(o, d, first);
    c += back * 0.05 * u_beat.y;
    vec2 q = v_uv - 0.5;
    c *= 1.0 - dot(q, q) * 0.7;
    c = c / (1.0 + max(c.r, max(c.g, c.b)) * 0.25);
    c = pow(clamp(c * 1.34, 0.0, 1.0), vec3(0.84));
    gl_FragColor = vec4(c + (hash(gl_FragCoord.xy + u_view.y) - 0.5) * 0.010, 1.0);
}
