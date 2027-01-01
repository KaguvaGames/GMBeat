// Bounce: a ball that lands on a tile in the moment a note sounds. The tiles stand in the sea, as high as the note is.
// Everything is worked out for every point of the picture: no models, no pictures, no marching (boxes and spheres only).
precision highp float;
varying vec2 v_uv;

uniform vec4 u_view;     // aspect, seconds, lens, evening (0 day .. 1 night)
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_ball;     // where it is, and how flat (0 round)
uniform vec4 u_beat;     // pulse of the beat, flash of the bar, loudness, seconds since the last landing
uniform vec4 u_note[24]; // x, top, half width, seconds since the ball landed on it (below 0: not yet). Half width 0: none
uniform vec4 u_trail[10];// where the ball was, and how bright that still is
uniform vec4 u_band[4];  // 16 bands: the columns far behind

const float DEEP = 0.62; // half of a tile's depth

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float band(float k)
{
    float g = floor(k / 4.0);
    float r = k - g * 4.0;
    vec4 b = g < 0.5 ? u_band[0] : (g < 1.5 ? u_band[1] : (g < 2.5 ? u_band[2] : u_band[3]));
    return r < 0.5 ? b.x : (r < 1.5 ? b.y : (r < 2.5 ? b.z : b.w));
}
float bend(float x) { return 1.3 * sin(x * 0.16) + 0.5 * sin(x * 0.41); }
vec3 tint(float h) { return 0.56 + 0.44 * cos(6.2832 * (h * vec3(1.0) + vec3(0.02, 0.36, 0.66))); }
vec3 tile_color(float top) { return tint(0.99 - clamp((top - 0.7) / 3.2, 0.0, 1.15) * 0.74); }

const vec3 SUN = vec3(0.48, 0.34, 0.81);

vec3 sky(vec3 d)
{
    float up = max(d.y, 0.0);
    float n = u_view.w;
    vec3 c = mix(mix(vec3(1.0, 0.66, 0.42), vec3(0.98, 0.36, 0.45), n), mix(vec3(0.34, 0.62, 0.95), vec3(0.13, 0.12, 0.38), n), smoothstep(0.0, 0.30, up));
    c = mix(c, mix(vec3(0.16, 0.36, 0.78), vec3(0.03, 0.04, 0.16), n), smoothstep(0.35, 1.0, up));
    float s = max(dot(d, normalize(SUN)), 0.0);
    c += vec3(1.0, 0.55, 0.25) * (0.35 * pow(s, 6.0) + 0.5 * pow(s, 60.0)) * (1.0 - 0.3 * n);
    c += vec3(1.0, 0.82, 0.55) * smoothstep(0.9978, 0.9985, s) * 1.6;
    vec2 q = d.xz / (up + 0.12);
    float m = noise(q * 0.9 + vec2(u_view.y * 0.012, 0.0)) * 0.6 + noise(q * 2.3 + 7.0) * 0.28 + noise(q * 5.1) * 0.12;
    float cl = smoothstep(0.48, 0.78, m) * smoothstep(0.02, 0.22, up);
    c = mix(c, mix(vec3(1.0, 0.88, 0.80), vec3(0.95, 0.42, 0.52), n) * (0.85 + 0.4 * pow(s, 3.0)), cl * 0.7);
    vec2 g = floor(d.xy / max(0.2, abs(d.z)) * 150.0);
    c += step(0.9968, hash(g)) * smoothstep(0.25, 0.6, up) * n * 0.8 * (0.6 + 0.4 * sin(u_view.y * 2.0 + g.x));
    return c;
}

// the nearest box or the ball. x: distance, y: which (-1 none, 0..23 a tile, 30.. a far column, 50 the ball)
vec2 trace(vec3 o, vec3 d, float far, bool back)
{
    vec2 r = vec2(far, -1.0);
    vec3 m = 1.0 / (d + vec3(0.000001));
    for (int i = 0; i < 24; i++)
    {
        vec4 n = u_note[i];
        if (n.z <= 0.0) continue;
        float top = n.y - 0.09 * exp(-max(n.w, 0.0) * 9.0) * step(0.0, n.w);
        vec3 c = vec3(n.x, top * 0.5 - 1.5, bend(n.x)) - o;
        vec3 h = vec3(n.z, top * 0.5 + 1.5, DEEP);
        vec3 a = c * m;
        vec3 b = abs(m) * h;
        vec3 t1 = a - b;
        vec3 t2 = a + b;
        float tn = max(max(t1.x, t1.y), t1.z);
        float tf = min(min(t2.x, t2.y), t2.z);
        if (tn < tf && tn > 0.001 && tn < r.x) r = vec2(tn, float(i));
    }
    if (back)
    {
        // far columns on a grid in the sea: the 16 bands. Only the row that the ray meets
        for (int i = 0; i < 16; i++)
        {
            float k = float(i);
            float cell = floor(u_eye.x / 41.6);
            float x = (k - 8.0) * 2.6 + floor((u_eye.x + 14.0) / 2.6) * 2.6;
            float id = mod(floor(x / 2.6 + 0.5), 16.0);
            float top = 0.5 + 6.5 * band(id);
            vec3 c = vec3(x, top * 0.5 - 1.5, 17.0 + 3.0 * sin(x * 1.7)) - o;
            vec3 h = vec3(0.8, top * 0.5 + 1.5, 0.8);
            vec3 a = c * m;
            vec3 b = abs(m) * h;
            vec3 t1 = a - b;
            vec3 t2 = a + b;
            float tn = max(max(t1.x, t1.y), t1.z);
            float tf = min(min(t2.x, t2.y), t2.z);
            if (tn < tf && tn > 0.001 && tn < r.x) r = vec2(tn, 30.0 + id);
        }
    }
    vec3 w = o - u_ball.xyz;
    vec3 e = vec3(1.0 / (1.0 + u_ball.w * 0.4), 1.0 / (1.0 - u_ball.w * 0.5), 1.0 / (1.0 + u_ball.w * 0.4));
    w *= e;
    vec3 q = d * e;
    float qa = dot(q, q);
    float qb = dot(w, q);
    float qc = dot(w, w) - 0.09;
    float k = qb * qb - qa * qc;
    if (k > 0.0) { float t = (-qb - sqrt(k)) / qa; if (t > 0.001 && t < r.x) r = vec2(t, 50.0); }
    return r;
}

// light of the trail, of the sparks and of fresh tiles in the air
vec3 glow(vec3 o, vec3 d, float far)
{
    vec3 c = vec3(0.0);
    for (int i = 0; i < 10; i++)
    {
        vec4 n = u_trail[i];
        if (n.w <= 0.0) continue;
        vec3 w = n.xyz - o;
        float t = clamp(dot(w, d), 0.0, far);
        vec3 e = w - d * t;
        c += vec3(1.0, 0.62, 0.25) * n.w * 0.9 * exp(-dot(e, e) * (38.0 + 60.0 * (1.0 - n.w)));
    }
    for (int i = 0; i < 24; i++)
    {
        vec4 n = u_note[i];
        if (n.z <= 0.0 || n.w < 0.0 || n.w > 0.9) continue;
        vec3 p = vec3(n.x, n.y, bend(n.x));
        vec3 w = p + vec3(0.0, 0.05, 0.0) - o;
        float t = clamp(dot(w, d), 0.0, far);
        vec3 e = w - d * t;
        vec3 l = tile_color(n.y);
        c += l * 0.55 * exp(-n.w * 6.0) * exp(-dot(e, e) * 2.2);
        // six sparks
        if (abs(dot(e, e)) < 4.0)
        for (int k = 0; k < 7; k++)
        {
            float a = float(k) * 0.9 + n.x * 7.0;
            float f = 1.5 + 1.6 * fract(a * 3.7);
            vec3 s = p + vec3(cos(a) * f * 0.55 * n.w, f * 1.25 * n.w - 4.0 * n.w * n.w, sin(a) * f * 0.55 * n.w);
            w = s - o;
            t = dot(w, d);
            if (t < 0.0 || t > far) continue;
            e = w - d * t;
            c += mix(l, vec3(1.0), 0.45) * 1.5 * smoothstep(0.9, 0.2, n.w) * exp(-dot(e, e) * 900.0);
        }
    }
    return c;
}

vec3 shade(vec3 o, vec3 d, vec2 r, bool mirror)
{
    vec3 p = o + d * r.x;
    vec3 L = normalize(SUN);
    vec3 c;
    vec3 warm = mix(vec3(1.0, 0.86, 0.68), vec3(1.0, 0.55, 0.45), u_view.w) * 1.35;
    if (r.y > 49.0)
    {
        vec3 n = normalize(p - u_ball.xyz);
        vec3 b = vec3(1.0, 0.30, 0.10);
        float li = max(dot(n, L), 0.0);
        vec3 rf = reflect(d, n);
        float fr = 0.05 + 0.95 * pow(1.0 - max(dot(-d, n), 0.0), 5.0);
        c = b * (warm * li + mix(vec3(0.35, 0.42, 0.62), vec3(0.3, 0.2, 0.45), u_view.w) * (0.6 + 0.4 * n.y)) + b * 0.45;
        c += sky(vec3(rf.x, abs(rf.y), rf.z)) * fr + pow(max(dot(rf, L), 0.0), 90.0) * warm * 1.5;
        return c;
    }
    bool far_one = r.y > 29.0;
    vec4 n4 = vec4(0.0);
    vec3 mid;
    vec3 half_;
    if (far_one)
    {
        float x = floor(p.x / 2.6 + 0.5) * 2.6;
        mid = vec3(x, 0.0, 17.0 + 3.0 * sin(x * 1.7));
        half_ = vec3(0.8, 0.5 + 6.5 * band(r.y - 30.0), 0.8);
        n4 = vec4(x, half_.y, 0.8, -1.0);
    }
    else
    {
        for (int i = 0; i < 24; i++) if (abs(float(i) - r.y) < 0.5) n4 = u_note[i];
        float top = n4.y - 0.09 * exp(-max(n4.w, 0.0) * 9.0) * step(0.0, n4.w);
        mid = vec3(n4.x, 0.0, bend(n4.x));
        half_ = vec3(n4.z, top, DEEP);
    }
    // the face, with soft edges
    vec3 q = vec3(p.x - mid.x, p.y - half_.y, p.z - mid.z);
    vec3 e = vec3(half_.x - abs(q.x), -q.y, half_.z - abs(q.z));
    float w = 0.045;
    vec3 n = vec3(sign(q.x) * smoothstep(w, 0.0, e.x), smoothstep(w, 0.0, e.y), sign(q.z) * smoothstep(w, 0.0, e.z));
    float least = min(e.x, min(e.y, e.z));
    if (e.x <= least + 0.0005) n.x = sign(q.x);
    if (e.y <= least + 0.0005) n.y = 1.0;
    if (e.z <= least + 0.0005) n.z = sign(q.z);
    n = normalize(n);
    vec3 hue = far_one ? mix(tile_color(0.7 + (r.y - 30.0) * 0.21), vec3(0.9, 0.7, 0.8), 0.25) : tile_color(n4.y);
    float hit = n4.w >= 0.0 ? exp(-n4.w * 4.5) : 0.0;
    float done = n4.w >= 0.0 ? 1.0 : 0.0;
    float cap = smoothstep(0.235, 0.225, -q.y);
    float seam = smoothstep(0.02, 0.0, abs(-q.y - 0.25));
    vec3 body = mix(vec3(0.93, 0.89, 0.87), hue, 0.16) * (1.0 - 0.6 * seam);
    vec3 b = mix(body, hue * 0.92, cap);
    float li = max(dot(n, L), 0.0);
    if (li > 0.0 && !mirror) { vec2 s = trace(p + n * 0.01, L, 30.0, false); if (s.y > -0.5) li *= 0.12; }
    float ao = 0.45 + 0.55 * clamp(p.y / 1.6, 0.0, 1.0);
    vec3 amb = mix(mix(vec3(0.50, 0.40, 0.44), vec3(0.50, 0.62, 0.86), n.y * 0.5 + 0.5), mix(vec3(0.42, 0.17, 0.32), vec3(0.26, 0.24, 0.52), n.y * 0.5 + 0.5), u_view.w);
    // the ball darkens the tile below it
    if (!far_one && n.y > 0.5)
    {
        vec3 u = u_ball.xyz - p;
        float dd = dot(u, u);
        ao *= 1.0 - 0.75 * clamp(0.09 / dd, 0.0, 1.0) * max(u.y, 0.0) / sqrt(dd);
    }
    c = b * (warm * li + amb * ao);
    c += b * hue * cap * (0.10 + 0.22 * done);
    c += (hue * 1.7 + 0.5) * hit * cap;
    c += hue * hit * 1.1 * exp(min(q.y + 0.2, 0.0) * 1.6) * (1.0 - cap);
    vec3 rf = reflect(d, n);
    float fr = 0.04 + 0.5 * pow(1.0 - max(dot(-d, n), 0.0), 5.0);
    c += sky(vec3(rf.x, abs(rf.y), rf.z)) * fr * 0.9 + pow(max(dot(rf, L), 0.0), 50.0) * warm * li * 0.5;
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
    vec3 fog = mix(vec3(1.0, 0.70, 0.52), vec3(0.72, 0.30, 0.46), u_view.w);

    vec2 r = trace(o, d, 400.0, true);
    float sea = d.y < -0.0005 ? -o.y / d.y : 1000.0;
    vec3 c;
    float dist = min(r.x, sea);
    if (sea < r.x)
    {
        vec3 p = o + d * sea;
        float t = u_view.y;
        float calm = 1.0 / (1.0 + sea * 0.05);
        vec2 g = vec2(noise(p.xz * vec2(1.3, 2.6) + vec2(t * 0.5, t * 0.3)) - 0.5, noise(p.xz * vec2(1.7, 3.1) - vec2(t * 0.4, t * 0.45) + 9.0) - 0.5) * 0.085;
        g += vec2(noise(p.xz * vec2(4.3, 8.0) + t) - 0.5, noise(p.zx * vec2(7.0, 4.0) - t) - 0.5) * 0.035;
        // rings from the feet of the tiles that were hit
        for (int i = 0; i < 24; i++)
        {
            vec4 n = u_note[i];
            if (n.z <= 0.0 || n.w < 0.0 || n.w > 1.6) continue;
            vec2 w = p.xz - vec2(n.x, bend(n.x));
            float l = length(w);
            float k = l - 0.5 - n.w * 2.4;
            g += w / max(l, 0.1) * 0.30 * sin(k * 9.0) * exp(-k * k * 7.0) * (1.0 - n.w / 1.6);
        }
        vec3 n = normalize(vec3(g.x * calm, 1.0, g.y * calm));
        vec3 rf = reflect(d, n);
        rf.y = abs(rf.y) + 0.002;
        vec2 m = trace(p + vec3(0.0, 0.002, 0.0), rf, 200.0, true);
        vec3 k = m.y > -0.5 ? mix(shade(p, rf, m, true), fog, 1.0 - exp(-m.x * 0.006)) : sky(rf);
        float fr = 0.10 + 0.90 * pow(1.0 - max(dot(-d, n), 0.0), 3.5);
        vec3 deep = mix(vec3(0.03, 0.24, 0.33), vec3(0.04, 0.05, 0.17), u_view.w);
        c = mix(deep, k, clamp(fr + 0.18, 0.0, 1.0));
        c += glow(p, rf, m.x) * 0.5;
        c = mix(c, fog, 1.0 - exp(-max(sea - 12.0, 0.0) * 0.012));
        if (sea > 300.0) c = mix(c, sky(vec3(d.x, 0.001, d.z)), smoothstep(300.0, 900.0, sea));
    }
    else if (r.y > -0.5) c = mix(shade(o, d, r, false), fog, 1.0 - exp(-max(r.x - 9.0, 0.0) * 0.022));
    else c = sky(d);
    c += glow(o, d, dist);
    vec2 q = v_uv - 0.5;
    c *= 1.0 - dot(q, q) * 0.5;
    c = c / (1.0 + max(c.r, max(c.g, c.b)) * 0.22);
    c = pow(clamp(c * 1.12, 0.0, 1.0), vec3(0.94));
    gl_FragColor = vec4(c + (hash(gl_FragCoord.xy) - 0.5) * 0.008, 1.0);
}
