// The march: trolls that take one step on every beat of the song, behind a gnome with a candle. Their king follows with one step on every bar.
// The northern lights are the song's 16 bands. Everything is worked out here, for every point of the picture: no models, no pictures.
precision highp float;
varying vec2 v_uv;

uniform vec4 u_view;     // aspect, seconds, lens, how wild it is (0..1)
uniform vec3 u_eye;
uniform vec3 u_look;
uniform vec4 u_step;     // steps taken so far (each beat one), of them the step that runs 0..1, bars of the king, his step 0..1
uniform vec4 u_beat;     // pulse of the beat, flash of the bar, loudness, the gnome's hop (0..1)
uniform vec4 u_band[4];

const float STRIDE = 0.9;
const float GAP = 2.25;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { return noise(p) * 0.5 + noise(p * 2.1 + 5.0) * 0.27 + noise(p * 4.3 + 9.0) * 0.14 + noise(p * 8.7) * 0.07; }
float band(float k)
{
    k = clamp(k, 0.0, 15.0);
    float g = floor(k / 4.0);
    float r = k - g * 4.0;
    vec4 b = g < 0.5 ? u_band[0] : (g < 1.5 ? u_band[1] : (g < 2.5 ? u_band[2] : u_band[3]));
    return r < 0.5 ? b.x : (r < 1.5 ? b.y : (r < 2.5 ? b.z : b.w));
}
float soft_band(float x) { float i = floor(x); float f = x - i; f = f * f * (3.0 - 2.0 * f); return mix(band(i), band(i + 1.0), f); }
float ball(vec3 p, vec3 c, vec3 r) { vec3 q = (p - c) / r; float k = length(q); return (k - 1.0) * min(r.x, min(r.y, r.z)); }
float rod(vec3 p, vec3 a, vec3 b, float r, float s) { vec3 q = p - a; vec3 d = b - a; float h = clamp(dot(q, d) / dot(d, d), 0.0, 1.0); return length(q - d * h) - mix(r, s, h); }
float soft(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

// a troll that looks to +x. n: which one, s: its steps (whole + part). Materials: 1 skin, 2 cloth, 3 eyes, 4 horn, 5 lantern, 6 iron, 7 nose
void troll(vec3 p, float n, float whole, float part)
{
    float r1 = hash(vec2(n, 3.7));
    float r2 = hash(vec2(n, 8.1));
    float odd = mod(whole + n, 2.0);
    float big = 0.86 + 0.34 * r1;
    p /= big;
    float lift = sin(part * 3.1416);
    float dip = 0.07 * (1.0 - lift) * u_beat.x + 0.05 * lift;
    float stand = odd < 0.5 ? 1.0 : -1.0;                   // which leg stands
    p.z += 0.05 * stand * lift;
    vec3 b = p;
    b.y -= dip - 0.05;
    b.x -= 0.10 * (b.y - 0.6);                              // bent forward
    float body = ball(b, vec3(0.0, 0.80, 0.0), vec3(0.40 + 0.08 * r2, 0.40, 0.40));
    body = soft(body, ball(b, vec3(0.08, 1.14, 0.0), vec3(0.30, 0.30, 0.34)), 0.18);
    float nod = 0.05 * u_beat.x;
    vec3 h = b - vec3(0.34, 1.42 - nod, 0.0);
    float head = ball(h, vec3(0.0), vec3(0.27, 0.25, 0.26));
    head = soft(head, ball(h, vec3(0.16, -0.14, 0.0), vec3(0.15, 0.10, 0.19)), 0.10);   // the jaw
    vec3 m = vec3(h.xy, abs(h.z));
    head = soft(head, rod(m, vec3(-0.02, 0.08, 0.20), vec3(-0.16, 0.22, 0.52), 0.07, 0.012), 0.06);   // the ears
    body = soft(body, head, 0.12);
    // the arms: held up in front, as somebody who must not be heard
    vec3 q = vec3(b.xy, abs(b.z));
    float side = b.z > 0.0 ? 1.0 : -1.0;
    float wave = 0.10 * lift * side * stand;
    vec3 hand = vec3(0.66 + wave, 1.02 + 0.10 * lift + wave, 0.24);
    vec3 elbow = vec3(0.30, 0.84, 0.50);
    float lamp = step(0.60, fract(n * 0.3334 + 0.1));
    if (lamp > 0.5 && side > 0.0) { hand = vec3(0.62, 1.30, 0.34); elbow = vec3(0.34, 0.98, 0.52); }
    float arm = soft(rod(q, vec3(0.08, 1.20, 0.30), elbow, 0.105, 0.085), rod(q, elbow, hand, 0.085, 0.06), 0.03);
    arm = soft(arm, length(q - hand) - 0.095, 0.05);
    body = soft(body, arm, 0.05);
    add(body, 1.0);
    // the legs: the one that stands goes back under the body, the other one comes forward through the air
    for (int i = 0; i < 2; i++)
    {
        float z = i == 0 ? 1.0 : -1.0;
        float still = z * stand;
        float e = part;
        float fx = still > 0.0 ? mix(0.45, -0.45, e) / big : mix(-0.45, 0.45, e) / big;
        float fy = still > 0.0 ? 0.0 : 0.38 * lift;
        vec3 foot = vec3(fx, 0.09 + fy, z * 0.20);
        vec3 hip = vec3(0.0, 0.66, z * 0.19);
        vec3 knee = (foot + hip) * 0.5 + vec3(0.17 + fy * 0.35, fy * 0.25, 0.02 * z);
        float leg = soft(rod(p, hip, knee, 0.15, 0.10), rod(p, knee, foot, 0.10, 0.075), 0.04);
        leg = soft(leg, rod(p, foot - vec3(0.06, 0.0, 0.0), foot + vec3(0.24, -0.02 - fy * 0.15, 0.0), 0.085, 0.075), 0.06);
        add(leg, 1.0);
    }
    float cloth = max(ball(b, vec3(0.0, 0.70, 0.0), vec3(0.455 + 0.08 * r2, 0.40, 0.45)), b.y - 0.74 - 0.03 * sin(b.x * 22.0));
    cloth = max(cloth, 0.40 - b.y + 0.05 * sin(atan(b.z, b.x) * 7.0));
    add(cloth, 2.0);
    add(ball(h, vec3(0.30, 0.00, 0.0), vec3(0.13, 0.085, 0.085)), 7.0);
    add(length(m - vec3(0.20, 0.09, 0.105)) - 0.058, 3.0);
    if (r2 < 0.5) add(rod(m, vec3(0.0, 0.20, 0.12), vec3(0.06, 0.44, 0.20), 0.05, 0.006), 4.0);
    else add(rod(h, vec3(-0.04, 0.16, 0.0), vec3(-0.24, 0.56, 0.0), 0.19, 0.01), 2.0);
    add(rod(m, vec3(0.20, -0.12, 0.10), vec3(0.24, 0.0, 0.11), 0.028, 0.006), 4.0);        // teeth
    if (lamp > 0.5)
    {
        vec3 g = b - vec3(0.62, 1.30, 0.34);
        add(rod(g, vec3(-0.10, -0.25, 0.0), vec3(0.34, 0.62, 0.0), 0.025, 0.025), 6.0);
        float sw = 0.16 * sin((whole + part) * 3.1416);
        vec3 l = g - vec3(0.34 + sw * 0.4, 0.36, 0.0);
        add(max(length(l.xz) - 0.085, abs(l.y) - 0.11), 5.0);
        add(max(length(l.xz) - 0.11, abs(abs(l.y) - 0.125) - 0.018), 6.0);
        add(rod(l, vec3(0.0, 0.14, 0.0), vec3(-sw * 0.4, 0.27, 0.0), 0.008, 0.008), 6.0);
    }
    best.x *= 1.0;
}

// the gnome in front: 11 coat, 12 hat, 13 beard and candle, 14 skin, 15 flame
void gnome(vec3 p, float whole, float part)
{
    float lift = sin(part * 3.1416);
    float odd = mod(whole, 2.0);
    float stand = odd < 0.5 ? 1.0 : -1.0;
    p.y -= 0.10 * lift + 0.9 * u_beat.w;
    vec3 b = p;
    b.x -= 0.10 * b.y;
    add(rod(b, vec3(0.0, 0.34, 0.0), vec3(0.0, 0.56, 0.0), 0.23, 0.17), 11.0);
    vec3 h = b - vec3(0.04, 0.82, 0.0);
    add(length(h) - 0.17, 14.0);
    add(length(h - vec3(0.18, -0.01, 0.0)) - 0.055, 14.0);
    add(ball(h, vec3(0.09, -0.15, 0.0), vec3(0.14, 0.20, 0.15)), 13.0);
    vec3 t = h - vec3(-0.02, 0.06, 0.0);
    float hat = soft(rod(t, vec3(0.0, 0.05, 0.0), vec3(-0.12, 0.38, 0.0), 0.185, 0.07), rod(t, vec3(-0.12, 0.38, 0.0), vec3(-0.34, 0.46 - 0.08 * u_beat.x, 0.0), 0.07, 0.02), 0.05);
    add(hat, 12.0);
    vec3 c = b - vec3(0.36, 0.62, 0.10);
    add(rod(b, vec3(0.06, 0.58, 0.14), vec3(0.34, 0.56, 0.10), 0.06, 0.05), 11.0);
    add(max(length(c.xz) - 0.03, abs(c.y) - 0.09), 13.0);
    add(ball(c, vec3(0.0, 0.16, 0.0), vec3(0.028, 0.06, 0.028)), 15.0);
    for (int i = 0; i < 2; i++)
    {
        float z = i == 0 ? 1.0 : -1.0;
        float still = z * stand;
        float fx = still > 0.0 ? mix(0.28, -0.28, part) : mix(-0.28, 0.28, part);
        float fy = still > 0.0 ? 0.0 : 0.15 * lift;
        vec3 f = vec3(fx, 0.06 + fy - 0.10 * lift * step(0.0, still), z * 0.11);
        add(rod(p, vec3(0.0, 0.3, z * 0.10), f, 0.07, 0.05), 11.0);
        add(rod(p, f, f + vec3(0.13, 0.0, 0.0), 0.06, 0.05), 6.0);
    }
}

// the king: 21 skin, 22 cloak, 23 eyes, 24 gold, 25 beard
void king(vec3 p, float whole, float part)
{
    float lift = sin(part * 3.1416);
    float odd = mod(whole, 2.0) < 0.5 ? 1.0 : -1.0;
    p.y -= 0.06 * lift - 0.05 * u_beat.y;
    p.z += 0.06 * odd * lift;
    vec3 b = p;
    b.x -= 0.16 * (b.y - 0.8);
    float body = soft(ball(b, vec3(0.0, 0.92, 0.0), vec3(0.50, 0.60, 0.48)), ball(b, vec3(0.06, 1.30, 0.0), vec3(0.42, 0.34, 0.46)), 0.2);
    add(body, 22.0);
    vec3 h = b - vec3(0.34, 1.66, 0.0);
    vec3 m = vec3(h.xy, abs(h.z));
    float head = soft(ball(h, vec3(0.0), vec3(0.28, 0.27, 0.27)), ball(h, vec3(0.16, -0.10, 0.0), vec3(0.18, 0.14, 0.2)), 0.1);
    head = soft(head, rod(m, vec3(-0.02, 0.05, 0.2), vec3(-0.14, 0.16, 0.5), 0.08, 0.015), 0.06);
    head = soft(head, ball(h, vec3(0.30, 0.02, 0.0), vec3(0.15, 0.10, 0.10)), 0.03);
    add(head, 21.0);
    add(ball(h, vec3(0.16, -0.36, 0.0), vec3(0.17, 0.34, 0.19)) + 0.02 * sin(h.y * 30.0 + h.z * 12.0), 25.0);
    add(length(m - vec3(0.21, 0.12, 0.11)) - 0.05, 23.0);
    add(rod(m, vec3(0.16, 0.20, 0.17), vec3(0.28, 0.15, 0.05), 0.030, 0.022), 25.0);
    float a = atan(h.z, h.x);
    float crown = abs(length(h.xz + vec2(0.03, 0.0)) - 0.235) - 0.022;
    crown = max(crown, abs(h.y - 0.28) - 0.07 - 0.10 * abs(fract(a * 1.2732) - 0.5));
    add(crown, 24.0);
    vec3 hand = vec3(0.72, 1.16 + 0.10 * lift, 0.42);
    vec3 q = vec3(b.xy, abs(b.z));
    float arm = soft(rod(q, vec3(0.06, 1.38, 0.38), vec3(0.38, 1.05, 0.58), 0.14, 0.11), rod(q, vec3(0.38, 1.05, 0.58), hand, 0.11, 0.09), 0.04);
    add(arm, 22.0);
    add(length(q - hand) - 0.12, 21.0);
    for (int i = 0; i < 2; i++)
    {
        float z = i == 0 ? 1.0 : -1.0;
        float still = z * odd;
        float fx = still > 0.0 ? mix(0.30, -0.30, part) : mix(-0.30, 0.30, part);
        float fy = still > 0.0 ? 0.0 : 0.22 * lift;
        vec3 f = vec3(fx, 0.10 + fy, z * 0.24);
        add(soft(rod(p, vec3(0.0, 0.7, z * 0.2), f, 0.20, 0.13), rod(p, f, f + vec3(0.26, -0.01, 0.0), 0.12, 0.10), 0.05), 21.0);
    }
}

float front() { return (u_step.x + u_step.y) * STRIDE; }     // where the gnome is
const float KING = 5.0;                                      // how big he is
float king_x() { return front() - 9.5; }

vec2 scene(vec3 p)
{
    best = vec2(60.0, 0.0);
    float x = p.x - front();
    // the row of trolls
    float away = max(abs(p.z) - 1.0, max(p.y - 2.75, x - 0.2));
    if (away > 0.5) best.x = away;
    else
    {
        float n = min(floor(x / GAP + 0.5), -1.0);
        vec3 q = vec3(x - n * GAP, p.y, p.z);
        troll(q, n, u_step.x, u_step.y);
        best.x = min(best.x * 0.86, max(GAP * 0.5 - abs(q.x), 0.0) + 0.32);
    }
    float g = length(p - vec3(front() + 0.35, 0.7 + 0.9 * u_beat.w, 0.0)) - 1.0;
    if (g > 0.4) { if (g < best.x) best = vec2(g, 0.0); }
    else gnome(vec3(x - 0.35, p.y, p.z), u_step.x, u_step.y);
    vec3 k = vec3(p.x - king_x(), p.y + 1.6, p.z - 9.0) / KING;
    float d = (length(k - vec3(0.15, 1.1, 0.0)) - 1.35);
    if (d > 0.1) { if (d * KING < best.x) best = vec2(d * KING, 0.0); }
    else
    {
        vec2 old = best;
        best = vec2(60.0, 0.0);
        king(k, u_step.z, u_step.w);
        best.x *= KING * 0.9;
        if (old.x < best.x) best = old;
    }
    return best;
}

const vec3 MOON = vec3(-0.30, 0.24, 0.92);

vec3 sky(vec3 d)
{
    float up = max(d.y, 0.0);
    float w = u_view.w;
    vec3 c = mix(mix(vec3(0.20, 0.36, 0.56), vec3(0.62, 0.22, 0.30), w), vec3(0.025, 0.05, 0.15), smoothstep(0.0, 0.55, up));
    vec3 m = normalize(MOON);
    float s = dot(d, m);
    float r = acos(clamp(s, -1.0, 1.0));
    float big = 0.235;
    vec3 a = normalize(cross(vec3(0.0, 1.0, 0.0), m));
    vec2 q = vec2(dot(d, a), dot(d, cross(m, a))) / big;
    float face = 0.86 + 0.14 * smoothstep(0.35, 0.6, fbm(q * 2.2 + 3.0)) - 0.16 * smoothstep(0.5, 0.75, fbm(q * 1.4 + 8.0));
    vec3 mc = mix(vec3(0.98, 0.96, 0.86), vec3(1.0, 0.72, 0.42), w) * face;
    c += mix(vec3(0.35, 0.5, 0.7), vec3(0.8, 0.35, 0.2), w) * (0.55 * exp(-max(r - big, 0.0) * 5.0));
    // the northern lights
    float az = atan(d.x, d.z);
    float k = (az + 1.25) * 6.2;
    float wob = fbm(vec2(az * 4.0 + u_view.y * 0.05, u_view.y * 0.07)) - 0.5;
    float lev = soft_band(clamp(k + wob * 3.0, 0.0, 14.9));
    float foot = 0.20 + 0.10 * wob + 0.03 * sin(az * 7.0);
    float tall = 0.05 + 0.34 * lev;
    float cu = smoothstep(foot - 0.02, foot + 0.02, up) * exp(-max(up - foot, 0.0) / tall * 1.5);
    float ray = 0.55 + 0.45 * noise(vec2(az * 60.0 + u_view.y * 0.6, 1.0));
    vec3 col = mix(mix(vec3(0.10, 0.95, 0.55), vec3(0.45, 0.30, 1.0), clamp((up - foot) / 0.28, 0.0, 1.0)), vec3(1.0, 0.25, 0.45), w * 0.6);
    c += col * cu * ray * (0.12 + 1.2 * lev) * smoothstep(big * 0.9, big * 1.6, r);
    vec2 g = floor(vec2(az, d.y) * 190.0);
    c += step(0.9955, hash(g)) * smoothstep(0.1, 0.4, up) * step(big, r) * (0.5 + 0.5 * sin(u_view.y * 2.0 + g.x));
    c = mix(c, mc * 1.15, smoothstep(big, big - 0.004, r));
    // mountains
    float x1 = az * 3.0;
    float h1 = 0.055 + 0.16 * abs(noise(vec2(x1 * 1.6 + 2.0, 0.0)) - 0.35) + 0.035 * noise(vec2(x1 * 7.0, 2.0)) + 0.012 * noise(vec2(x1 * 30.0, 5.0));
    float snow = smoothstep(0.35, 0.65, noise(vec2(az * 60.0 + d.y * 90.0, d.y * 70.0)) + (d.y - h1 * 0.55) * 7.0);
    vec3 mt = mix(vec3(0.10, 0.17, 0.30), vec3(0.42, 0.55, 0.74), snow * 0.8) * mix(vec3(1.0), vec3(1.3, 0.75, 0.75), w);
    c = mix(c, mix(mt, vec3(0.24, 0.38, 0.56), 0.45), smoothstep(h1 + 0.002, h1 - 0.002, d.y));
    return c;
}

// warm light of the candle and of the lanterns at a point
vec3 lamps(vec3 p, vec3 n)
{
    vec3 c = vec3(0.0);
    float x = p.x - front();
    vec3 w = vec3(front() + 0.80, 0.85 + 0.9 * u_beat.w, 0.10) - p;
    float l = dot(w, w);
    c += vec3(1.0, 0.55, 0.20) * max(dot(w, n) / sqrt(l) * 0.7 + 0.3, 0.0) * 0.55 / (0.12 + l);
    // every third troll has a lantern
    float k = floor((x / GAP + 1.0) / 3.0 + 0.5);
    for (int i = -1; i < 2; i++)
    {
        float n3 = (k + float(i)) * 3.0 - 1.0;
        if (n3 > -0.5) continue;
        float big = 0.86 + 0.34 * hash(vec2(n3, 3.7));
        w = vec3(n3 * GAP + 1.08 * big, 1.68 * big, 0.30 * big - 0.35) - vec3(x, p.y, p.z);
        l = dot(w, w);
        c += vec3(1.0, 0.50, 0.16) * max(dot(w, n) / sqrt(l) * 0.7 + 0.3, 0.0) * (1.0 + 0.9 * u_beat.x) * 0.9 / (0.15 + l);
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
    vec3 L = normalize(MOON * vec3(1.0, 1.5, 0.55));
    vec3 moon = mix(vec3(0.62, 0.80, 1.05), vec3(1.05, 0.62, 0.52), u_view.w);
    vec3 fog = mix(vec3(0.20, 0.36, 0.56), vec3(0.60, 0.24, 0.32), u_view.w);

    float ground = d.y < -0.0005 ? -o.y / d.y : 1000.0;
    // One loop for everything that asks the scene: the way of the ray, the normal, how open the place is, the shadow. Loops of their own
    // would put the scene into the program once for each, and Direct3D then needs half a minute to make the shader ready
    float job = 0.0;        // 0 the ray, 1 to 4 the normal, 5 openness, 6 the way to the moon
    float far = min(ground + 0.3, 26.0);
    float t = 0.02;
    float id = 0.0;
    float ts = 0.02;
    float lit = 1.0;
    float open_ = 1.0;
    vec3 n = vec3(0.0);
    vec3 at = o;
    bool solid_ = false;
    for (int i = 0; i < 170; i++)
    {
        vec3 k = job < 1.5 ? vec3(1.0, -1.0, -1.0) : (job < 2.5 ? vec3(-1.0, -1.0, 1.0) : (job < 3.5 ? vec3(-1.0, 1.0, -1.0) : vec3(1.0)));
        vec3 p = job < 0.5 ? o + d * t : (job < 4.5 ? at + k * 0.0035 : (job < 5.5 ? at + n * 0.15 : at + n * 0.02 + L * ts));
        vec2 r = scene(p);
        if (job < 0.5)
        {
            bool end = t > far || i > 108;
            if (r.x < 0.0012 * t + 0.0006 && t < ground) { solid_ = true; id = r.y; at = p; job = 1.0; }
            else if (end && ground < 60.0) { at = o + d * ground; n = vec3(0.0, 1.0, 0.0); job = 5.0; }
            else if (end) break;
            else t += r.x;
        }
        else if (job < 4.5) { n += k * r.x; job += 1.0; if (job > 4.5) n = normalize(n); }
        else if (job < 5.5)
        {
            open_ = clamp(0.35 + 0.65 * r.x / 0.15, 0.0, 1.0);
            if (dot(n, L) <= 0.0) break;
            job = 6.0;
        }
        else
        {
            if (r.x < 0.004) { lit = 0.0; break; }
            ts += max(r.x, 0.02);
            if (ts > (solid_ ? 5.0 : 14.0)) break;
        }
    }
    vec3 c;
    float dist = 1000.0;
    if (solid_)
    {
        vec3 p = at;
        dist = t;
        float who = min(floor((p.x - front()) / GAP + 0.5), -1.0);
        float r1 = hash(vec2(who, 21.3));
        float r2 = hash(vec2(who, 4.9));
        vec3 b = vec3(0.5);
        vec3 own = vec3(0.0);
        float gloss = 0.10;
        if (id < 1.5) { b = r1 < 0.33 ? vec3(0.30, 0.46, 0.24) : (r1 < 0.66 ? vec3(0.26, 0.42, 0.44) : vec3(0.46, 0.36, 0.30)); b *= 0.8 + 0.5 * noise(p.xy * 9.0); }
        else if (id < 2.5) { b = r2 < 0.3 ? vec3(0.62, 0.15, 0.13) : (r2 < 0.6 ? vec3(0.66, 0.42, 0.12) : vec3(0.30, 0.20, 0.50)); b *= 0.75 + 0.35 * step(0.5, fract(p.y * 9.0)); }
        else if (id < 3.5) { b = vec3(1.0, 0.85, 0.3); own = vec3(1.0, 0.78, 0.22) * (0.9 + 0.8 * u_beat.x); }
        else if (id < 4.5) { b = vec3(0.85, 0.80, 0.68); gloss = 0.3; }
        else if (id < 5.5) own = vec3(1.0, 0.62, 0.22) * (1.5 + 1.3 * u_beat.x);
        else if (id < 6.5) b = vec3(0.12, 0.10, 0.10);
        else if (id < 7.5) b = vec3(0.66, 0.36, 0.30);
        else if (id < 11.5) b = vec3(0.14, 0.34, 0.66);
        else if (id < 12.5) b = vec3(0.90, 0.12, 0.10);
        else if (id < 13.5) b = vec3(0.95, 0.93, 0.88);
        else if (id < 14.5) b = vec3(0.95, 0.62, 0.45);
        else if (id < 15.5) own = vec3(1.0, 0.75, 0.3) * 2.0;
        else if (id < 21.5) b = vec3(0.22, 0.32, 0.34);
        else if (id < 22.5) b = vec3(0.26, 0.09, 0.22) * (0.8 + 0.4 * noise(p.xy * 3.0));
        else if (id < 23.5) own = vec3(1.0, 0.45, 0.10) * (1.0 + 1.6 * u_beat.y + 0.5 * u_beat.x);
        else if (id < 24.5) { b = vec3(1.0, 0.72, 0.22); gloss = 1.0; own = vec3(0.18, 0.11, 0.02); }
        else b = vec3(0.62, 0.66, 0.72);
        float li = max(dot(n, L), 0.0);
        li *= 0.25 + 0.75 * lit;
        float ao = open_;
        float rim = pow(1.0 - max(dot(-d, n), 0.0), 2.6);
        c = b * (moon * li * 0.95 + mix(vec3(0.16, 0.22, 0.34), vec3(0.20, 0.28, 0.44), n.y) * ao + lamps(p, n) * ao);
        c += moon * rim * 0.42 * ao * max(0.25 + 0.75 * n.y + 0.5 * n.z, 0.0);
        c += moon * gloss * pow(max(dot(reflect(d, n), L), 0.0), 24.0);
        c += own;
        float deep = id > 20.0 ? 0.030 : 0.012;
        c = mix(c, fog, 1.0 - exp(-t * deep));
        if (id > 20.0) c = mix(c, fog * 1.1, smoothstep(2.0, -0.4, p.y) * 0.7);
    }
    else if (ground < 400.0)
    {
        vec3 p = o + d * ground;
        dist = ground;
        float fine = 1.0 / (1.0 + ground * 0.12);
        vec2 e = vec2(0.05, 0.0);
        float h0 = fbm(p.xz * 0.7) * 1.1;
        float hx = fbm((p.xz + e.xy) * 0.7) * 1.1;
        float hz = fbm((p.xz + e.yx) * 0.7) * 1.1;
        n = normalize(vec3((h0 - hx) * 7.0 * fine, 1.0, (h0 - hz) * 7.0 * fine));
        // footprints: they stay where the feet came down
        float fx = p.x / STRIDE;
        float cell = floor(fx + 0.5);
        float pz = mod(cell, 2.0) < 0.5 ? 0.19 : -0.19;
        vec2 w = vec2((fx - cell) * STRIDE - 0.05, p.z - pz) / vec2(0.24, 0.11);
        float print = smoothstep(1.25, 0.75, length(w)) * step(p.x, front() - 1.4);
        n = normalize(n + vec3(-w.x, 0.0, -w.y) * 0.35 * smoothstep(1.35, 1.0, length(w)) * smoothstep(0.5, 1.0, length(w)) * step(p.x, front() - 1.4));
        float li = max(dot(n, L), 0.0);
        li *= 0.10 + 0.90 * lit;
        vec3 b = vec3(0.80, 0.86, 0.95) * (1.0 - 0.35 * print);
        float ao = open_;
        c = b * (moon * li * 0.80 + vec3(0.13, 0.21, 0.36) * ao + lamps(p, n) * 0.8);
        c += step(0.985, hash(floor(p.xz * 55.0))) * li * fine * 0.7;
        c = mix(c, fog, 1.0 - exp(-max(ground - 4.0, 0.0) * 0.055));
        // the edge of the ridge: behind it is only mist
        c = mix(c, fog, smoothstep(9.0, 34.0, ground));
    }
    else c = sky(d);
    // the glow of the lanterns in the cold air
    float x0 = front();
    for (int i = 0; i < 5; i++)
    {
        float n3 = float(i) * -3.0 - 1.0;
        float big = 0.86 + 0.34 * hash(vec2(n3, 3.7));
        vec3 q = i == 4 ? vec3(x0 + 0.80, 0.88 + 0.9 * u_beat.w, 0.10) : vec3(x0 + n3 * GAP + 1.08 * big, 1.68 * big, 0.30 * big);
        vec3 w = q - o;
        float k = clamp(dot(w, d), 0.0, dist);
        vec3 e = w - d * k;
        c += vec3(1.0, 0.50, 0.16) * (i == 4 ? 0.20 : 0.34 + 0.34 * u_beat.x) * (0.5 * exp(-dot(e, e) * 5.0) + 0.5 * exp(-dot(e, e) * 40.0));
    }
    // snow in the air
    for (int i = 0; i < 4; i++)
    {
        float z = 1.5 + float(i) * 1.3;
        vec2 q = uv / u_view.z * z + vec2(o.x * 0.9, 0.0) + vec2(u_view.y * (0.35 + 1.6 * u_view.w), u_view.y * (0.55 + 0.4 * u_view.w)) + float(i) * 3.3;
        vec2 g = floor(q * 2.2);
        vec2 r = fract(q * 2.2) - 0.5 - 0.6 * (vec2(hash(g), hash(g + 7.7)) - 0.5);
        c += vec3(0.75, 0.85, 1.0) * 0.55 * smoothstep(0.045, 0.0, length(r)) * step(z, dist);
    }
    vec2 q = v_uv - 0.5;
    c *= 1.0 - dot(q, q) * 0.7;
    c = c / (1.0 + max(c.r, max(c.g, c.b)) * 0.20);
    c = pow(clamp(c * 1.12, 0.0, 1.0), vec3(0.90));
    gl_FragColor = vec4(c + (hash(gl_FragCoord.xy + u_view.y) - 0.5) * 0.010, 1.0);
}
