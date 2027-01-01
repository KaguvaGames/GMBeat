// Night drive: a city that is the song's equaliser, a road with a line on every beat, and the notes on it.
// Everything is drawn here, there are no models or pictures. The buildings are marched, the rest is computed.
varying vec2 v_uv;

uniform vec4 u_view;     // aspect, heading, roll, field of view
uniform vec3 u_eye;
uniform vec4 u_beat;     // pulse of the beat, flash of the bar, loudness, seconds
uniform vec4 u_grid;     // z of a beat, distance of two beats, which beat of the bar, 0
uniform vec4 u_band[4];  // 16 bands
uniform vec4 u_note[24]; // x, z, strength (0 = none), lane
uniform vec4 u_car;      // x, z, lean, 0
uniform vec4 u_hit;      // x, z, age 0..1, lane
uniform vec4 u_tone;     // turns the colours of the whole picture: 0 as they are, 1 a third of the way round (0, 0, 0 after it)

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float bend(float z) { return 7.0 * sin(z * 0.011) + 2.2 * sin(z * 0.027); }
vec3 lane_color(float l) { return l < 0.5 ? vec3(1.0, 0.45, 0.12) : (l < 1.5 ? vec3(0.25, 1.0, 0.55) : vec3(0.2, 0.7, 1.0)); }

float band(float k)
{
    float g = floor(k / 4.0);
    float r = k - g * 4.0;
    vec4 b = g < 0.5 ? u_band[0] : (g < 1.5 ? u_band[1] : (g < 2.5 ? u_band[2] : u_band[3]));
    return r < 0.5 ? b.x : (r < 1.5 ? b.y : (r < 2.5 ? b.z : b.w));
}

// the city: two rows of towers on each side. x: distance, y: the tower's height, z: its band
vec3 city(vec3 p)
{
    float x = p.x - bend(p.z);
    float side = x < 0.0 ? 0.0 : 1.0;
    float ax = abs(x);
    float row = ax > 13.5 ? 1.0 : 0.0;
    float size = row > 0.5 ? 7.0 : 5.0;
    float id = floor(p.z / size);
    float lz = p.z - (id + 0.5) * size;
    float h1 = hash(vec2(id, side * 7.0 + row * 3.0 + 1.0));
    float k = floor(h1 * 15.99);
    float tall = (row > 0.5 ? 9.0 : 2.2) + h1 * (row > 0.5 ? 6.0 : 1.5) + band(k) * (row > 0.5 ? 9.0 : 7.5);
    vec3 d = vec3(abs(ax - (row > 0.5 ? 18.0 : 10.0)) - (row > 0.5 ? 2.8 : 2.0), p.y - tall, abs(lz) - size * 0.5 + 0.55);
    float s = length(max(d, 0.0)) + min(max(d.x, max(d.y, d.z)), 0.0);
    s = min(s, size * 0.5 - abs(lz) + 0.3);
    if (row < 0.5) s = min(s, abs(13.5 - ax) + 0.3);
    return vec3(s, tall, k);
}

float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }

// the car, seen from behind. x: distance, y: which part
vec2 car(vec3 p)
{
    float c = cos(u_car.z);
    float s = sin(u_car.z);
    p.xz = vec2(c * p.x - s * p.z, s * p.x + c * p.z);
    vec3 q = vec3(abs(p.x), p.y, p.z);
    vec3 b = q - vec3(0.0, 0.42, 0.0);
    b.x += max(0.0, b.y) * 0.35;
    float body = box(b, vec3(0.92, 0.2, 1.9), 0.12);
    vec3 t = q - vec3(0.0, 0.76, -0.15);
    t.x += t.y * 0.55;
    t.z *= 1.0 + max(0.0, t.y) * 1.6;
    float top = box(t, vec3(0.66, 0.2, 0.95), 0.12);
    vec2 r = vec2(body, 1.0);
    if (top < r.x) r = vec2(top, 2.0);
    float wing = min(box(q - vec3(0.0, 0.93, -1.75), vec3(0.88, 0.025, 0.17), 0.02), box(q - vec3(0.62, 0.78, -1.75), vec3(0.03, 0.15, 0.1), 0.01));
    if (wing < r.x) r = vec2(wing, 1.0);
    vec3 w = q - vec3(0.82, 0.31, p.z > 0.0 ? 1.2 : -1.2);
    float wheel = max(length(w.yz) - 0.31, abs(w.x) - 0.13);
    if (wheel < r.x) r = vec2(wheel, 3.0);
    return r;
}

vec3 sky(vec3 d)
{
    float up = max(d.y, 0.0);
    vec3 c = mix(vec3(0.95, 0.22, 0.45), vec3(0.16, 0.05, 0.33), smoothstep(0.0, 0.22, up));
    c = mix(c, vec3(0.015, 0.01, 0.06), smoothstep(0.15, 0.6, up));
    vec2 a = vec2(d.x / max(d.z, 0.05), d.y / max(d.z, 0.05));
    // the sun, with its stripes, a little bigger on every beat
    vec2 s = a - vec2(0.0, 0.17);
    float r = length(s);
    float big = 0.2 + 0.014 * u_beat.x;
    float disc = smoothstep(big, big - 0.004, r);
    float gap = fract(s.y * 26.0 - u_beat.w * 0.25);
    float cut = smoothstep(0.0, 0.1, s.y) * 1.2 + 0.12 - s.y * 0.8;
    disc *= mix(smoothstep(0.0, 0.08, gap - max(0.0, 0.5 - (s.y + big) * 1.4)), 1.0, step(0.06, s.y));
    vec3 sun = mix(vec3(1.0, 0.16, 0.5), vec3(1.0, 0.85, 0.3), clamp((s.y + big) / (2.0 * big), 0.0, 1.0));
    c += vec3(1.0, 0.25, 0.45) * (0.32 + 0.2 * u_beat.x) * exp(-max(r - big, 0.0) * 7.0);
    c = mix(c, sun * 1.35, disc * step(0.0, d.z));
    // hills in front of it
    float hx = a.x * 6.0;
    float hill = 0.035 + 0.03 * sin(hx * 1.3 + 1.0) + 0.022 * sin(hx * 3.1) + 0.012 * sin(hx * 7.7 + 2.0) + 0.05 * smoothstep(0.1, 0.9, abs(a.x));
    float in_hill = smoothstep(0.002, -0.002, a.y - hill);
    vec3 hc = vec3(0.05, 0.015, 0.12) + vec3(0.5, 0.1, 0.6) * exp(-abs(a.y - hill) * 160.0);
    c = mix(c, hc, in_hill * step(0.0, d.z));
    vec2 g = floor(d.xy * 190.0);
    c += vec3(0.8, 0.9, 1.0) * step(0.9965, hash(g)) * smoothstep(0.25, 0.5, up) * (0.5 + 0.5 * sin(u_beat.w * 2.0 + g.x));
    return c;
}

// the glow of the notes, the last hit and the car's lights, for any ray up to a distance
vec3 lights(vec3 o, vec3 d, float far)
{
    vec3 c = vec3(0.0);
    for (int i = 0; i < 24; i++)
    {
        vec4 n = u_note[i];
        if (n.z <= 0.0) continue;
        vec3 w = vec3(n.x + bend(n.y), 0.75, n.y) - o;
        float t = clamp(dot(w, d), 0.0, far);
        if (t < 0.1) continue;
        vec3 e = abs(w - d * t);
        // a gem: a diamond with a bright middle
        float a = u_beat.w * 2.5 + n.y;
        float m = e.x * (1.25 + 0.4 * sin(a)) + e.y + e.z;
        float size = 0.34 + 0.2 * n.z;
        vec3 l = lane_color(n.w);
        c += (l * 1.4 + 0.5) * smoothstep(size, size - 0.05 - t * 0.002, m) * (0.65 + 0.5 * smoothstep(size * 0.7, 0.0, m));
        c += l * 0.05 * (0.5 + n.z) / (0.05 + dot(e, e) * 2.2) * smoothstep(110.0, 50.0, t);
    }
    if (u_hit.z < 1.0)
    {
        vec3 w = vec3(u_hit.x + bend(u_hit.y), 0.7, u_hit.y) - o;
        float t = clamp(dot(w, d), 0.0, far);
        float r = length(w - d * t);
        float ring = 0.3 + u_hit.z * 1.6;
        c += lane_color(u_hit.w) * (1.0 - u_hit.z) * (1.3 * exp(-abs(r - ring) * 9.0) + 0.9 * exp(-r * 2.2));
    }
    return c;
}

vec3 tower_color(vec3 p, vec3 n, vec3 info)
{
    float x = p.x - bend(p.z);
    float u = abs(n.x) > 0.5 ? p.z : x;
    vec3 low = vec3(0.1, 0.75, 1.0);
    vec3 mid = vec3(0.85, 0.2, 1.0);
    vec3 high = vec3(1.0, 0.55, 0.15);
    float f = clamp(p.y / 14.0, 0.0, 1.0);
    vec3 neon = f < 0.45 ? mix(low, mid, f / 0.45) : mix(mid, high, (f - 0.45) / 0.55);
    if (n.y > 0.5) return neon * 0.5;
    vec2 g = vec2(u * 1.7, p.y * 1.9);
    vec2 w = abs(fract(g) - 0.5);
    float pane = smoothstep(0.36, 0.3, w.x) * smoothstep(0.3, 0.24, w.y);
    float on = step(0.42, hash(floor(g) + info.z * 3.7));
    vec3 c = vec3(0.012, 0.01, 0.035) + neon * pane * (0.05 + on * (0.28 + 0.9 * band(info.z)));
    c += neon * 2.2 * smoothstep(0.22, 0.0, info.y - p.y);                     // the top: the level of the band
    c += neon * 0.8 * exp(-(info.y - p.y) * 1.4);
    return c;
}

// where a ray goes in the city and the sky
vec3 far_scene(vec3 o, vec3 d, int steps, out float dist)
{
    float t = 0.05;
    vec3 info = vec3(0.0);
    float hit = 0.0;
    for (int i = 0; i < 80; i++)
    {
        if (i >= steps) break;
        vec3 p = o + d * t;
        info = city(p);
        if (info.x < 0.0018 * t + 0.004) { hit = 1.0; break; }
        t += info.x * 0.92;
        if (t > 130.0 || (p.y > 26.0 && d.y > 0.0)) break;
    }
    dist = 100000.0;
    vec3 c = sky(d);
    if (hit > 0.5)
    {
        dist = t;
        vec3 p = o + d * t;
        float e = 0.02;
        vec3 n = normalize(vec3(city(p + vec3(e, 0.0, 0.0)).x - info.x, city(p + vec3(0.0, e, 0.0)).x - info.x, city(p + vec3(0.0, 0.0, e)).x - info.x));
        vec3 k = tower_color(p, n, info);
        c = mix(k, vec3(0.42, 0.08, 0.32), 1.0 - exp(-t * 0.013));
    }
    return c;
}

vec3 ground(vec3 p, float t, vec3 d)
{
    float x = p.x - bend(p.z);
    float ax = abs(x);
    float soft = 0.012 + t * 0.0035;
    float dim = exp(-t * 0.012);
    vec3 c;
    float beat = (p.z - u_grid.x) / u_grid.y;
    float near = abs(fract(beat + 0.5) - 0.5) * u_grid.y;
    float nr = floor(beat + 0.5) + u_grid.z;
    float bar = abs(nr - 4.0 * floor(nr / 4.0 + 0.1)) < 0.5 ? 1.0 : 0.0;
    if (ax < 4.9)
    {
        c = vec3(0.018, 0.016, 0.035) * (0.8 + 0.4 * hash(floor(p.xz * 30.0)));
        c += vec3(0.5, 0.35, 0.9) * smoothstep(0.03 + soft, 0.0, abs(ax - 1.5)) * step(0.45, fract(p.z * 0.25)) * 0.8;
        c += mix(vec3(0.25, 0.35, 0.9), vec3(1.0, 0.35, 0.75), bar) * smoothstep(0.05 + bar * 0.09 + soft * 2.0, 0.0, near) * (0.4 + 0.9 * bar) * dim;
        c += vec3(1.0, 0.2, 0.65) * (0.9 + 1.4 * u_beat.x) * smoothstep(0.1 + soft, 0.0, abs(ax - 4.7));
    }
    else
    {
        vec2 g = abs(fract(vec2(x, p.z) * 0.5) - 0.5) * 2.0;
        float line = max(smoothstep(0.05 + soft, 0.0, g.x), smoothstep(0.05 + soft * 1.5, 0.0, g.y));
        c = vec3(0.012, 0.006, 0.03) + vec3(0.45, 0.08, 0.7) * line * (0.35 + 0.5 * u_beat.z) * dim;
    }
    c += vec3(1.0, 0.2, 0.65) * (0.05 + 0.08 * u_beat.x) * exp(-abs(ax - 4.7) * 1.3);
    return c;
}

void main()
{
    vec2 uv = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    float cr = cos(u_view.z);
    float sr = sin(u_view.z);
    uv = vec2(cr * uv.x - sr * uv.y, sr * uv.x + cr * uv.y);
    vec3 d = normalize(vec3(uv.x, uv.y - 0.12, u_view.w));
    vec3 o = u_eye;
    float ch = cos(u_view.y);
    float sh = sin(u_view.y);
    vec3 dw = vec3(ch * d.x + sh * d.z, d.y, -sh * d.x + ch * d.z);

    // the car first: it is close
    vec3 at = vec3(u_car.x + bend(u_car.y), 0.0, u_car.y);
    float tc = 1.0;
    float part = 0.0;
    vec3 oc = o - at;
    float near = dot(-oc, dw);
    if (length(oc + dw * near) < 2.4)
    {
        tc = max(near - 2.6, 0.1);
        for (int i = 0; i < 48; i++)
        {
            vec2 r = car(oc + dw * tc);
            if (r.x < 0.004) { part = r.y; break; }
            tc += r.x * 0.8;
            if (tc > near + 3.0) break;
        }
    }
    vec3 c;
    float dist = 200.0;
    if (part > 0.5)
    {
        vec3 p = oc + dw * tc;
        vec2 e = vec2(0.01, 0.0);
        float here = car(p).x;
        vec3 n = normalize(vec3(car(p + e.xyy).x - here, car(p + e.yxy).x - here, car(p + e.yyx).x - here));
        vec3 rf = reflect(dw, n);
        float shine = pow(1.0 - max(dot(-dw, n), 0.0), 3.0);
        vec3 paint = part < 1.5 ? vec3(0.1, 0.02, 0.16) : (part < 2.5 ? vec3(0.01, 0.01, 0.03) : vec3(0.01));
        c = paint * (0.4 + 0.6 * n.y);
        c += sky(vec3(rf.x, abs(rf.y), abs(rf.z))) * (part > 2.5 ? 0.02 : 0.12 + 0.6 * shine);
        c += vec3(1.0, 0.2, 0.65) * max(0.0, abs(n.x) - 0.3) * 0.35 * (0.5 + u_beat.x);
        float cx = cos(u_car.z);
        float sx = sin(u_car.z);
        vec3 l = vec3(cx * p.x - sx * p.z, p.y, sx * p.x + cx * p.z);
        if (l.z < -1.7 && part < 1.5 && l.y < 0.7)
        {
            float bar = smoothstep(0.05, 0.02, abs(l.y - 0.47)) * smoothstep(0.86, 0.8, abs(l.x));
            c = mix(c, vec3(1.0, 0.07, 0.12) * (1.5 + 1.6 * u_beat.x), bar);
        }
        if (part > 2.5) { vec2 w = vec2(l.y - 0.31, l.z - (l.z > 0.0 ? 1.2 : -1.2)); c += vec3(0.15, 0.7, 1.0) * smoothstep(0.03, 0.0, abs(length(w) - 0.22)); }
        dist = tc;
    }
    else if (dw.y < -0.0005 && -o.y / dw.y < 3000.0)
    {
        float t = -o.y / dw.y;
        float back;
        // a tower can stand in front of the ground
        vec3 city_c = far_scene(o, dw, 60, back);
        if (back < t) { c = city_c; dist = back; }
        else
        {
            vec3 p = o + dw * t;
            c = ground(p, t, dw);
            dist = t;
            float x = abs(p.x - bend(p.z));
            float wet = x < 4.9 ? 0.6 : 0.22;
            vec2 q = p.xz * vec2(2.1, 0.9);
            float calm = 0.013 / (1.0 + t * 0.06);
            vec3 n = normalize(vec3(calm * (sin(q.x * 3.1 + sin(q.y * 2.3) * 1.7) + 0.6 * sin(q.x * 9.7 + q.y * 5.0)), 1.0, calm * 2.0 * (sin(q.y * 4.3 + sin(q.x * 2.9) * 1.9) + 0.6 * sin(q.y * 13.0 - q.x * 7.0))));
            vec3 r = reflect(dw, n);
            r.y = abs(r.y) + 0.001;
            float fres = 0.25 + 0.75 * pow(1.0 - r.y, 4.0);
            float nothing;
            vec3 m = far_scene(p + vec3(0.0, 0.02, 0.0), r, 36, nothing) + lights(p, r, nothing);
            c += m * wet * fres;
            // under the car: its shadow and a pink glow
            vec2 u = (p.xz - at.xz) / vec2(1.05, 2.1);
            float under = dot(u, u);
            c *= mix(0.15, 1.0, smoothstep(0.6, 1.2, under));
            c += vec3(1.0, 0.1, 0.55) * 0.55 * exp(-abs(under - 1.1) * 3.2) * (0.6 + 0.8 * u_beat.x);
            float back_light = p.z - at.z + 2.0;
            c += vec3(1.0, 0.05, 0.1) * 0.5 * exp(min(back_light, 0.0) * 1.1) * smoothstep(0.5, -0.4, back_light) * smoothstep(1.4, 0.0, abs(p.x - at.x));
            c = mix(c, vec3(0.42, 0.08, 0.32), 1.0 - exp(-t * 0.009));
        }
    }
    else c = far_scene(o, dw, 80, dist);

    c += lights(o, dw, dist);
    c += vec3(0.35, 0.1, 0.3) * u_beat.y * 0.16;
    c = mix(c, c.bgr * vec3(0.55, 0.95, 1.05) + c.g * vec3(0.10, 0.25, 0.0), u_tone.x);
    vec2 q = v_uv - 0.5;
    c *= 1.0 - dot(q, q) * 0.75;
    c = c / (1.0 + max(c.r, max(c.g, c.b)) * 0.28);
    c = pow(clamp(c * 1.15, 0.0, 1.0), vec3(0.88));
    gl_FragColor = vec4(c + (hash(gl_FragCoord.xy + u_beat.w) - 0.5) * 0.012, 1.0);
}
