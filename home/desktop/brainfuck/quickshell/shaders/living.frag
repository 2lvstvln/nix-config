#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float time; float mode; float aspect; vec4 base; vec4 c1; vec4 c2; };
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 h2(vec2 p) { return vec2(h1(p), h1(p + 19.19)); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
float seg(vec2 p, vec2 a, vec2 b, out float t) { vec2 pa = p - a, ba = b - a; t = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * t); }
vec2 node(vec2 id) { vec2 r = h2(id); return id + 0.5 + 0.32 * vec2(sin(time * (0.2 + r.x * 0.3) + r.y * 6.28), cos(time * (0.2 + r.y * 0.3) + r.x * 6.28)); }
void main() {
    vec2 uv = qt_TexCoord0 * vec2(aspect, 1.0);
    vec3 col = base.rgb * (1.15 - 0.45 * qt_TexCoord0.y);
    if (mode < 0.5) {
        vec2 p = uv * 6.0, id = floor(p);
        for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) {
            vec2 c = id + vec2(x, y), a = node(c);
            float d = length(p - a);
            col += c1.rgb * (0.0016 / (d * d + 0.006)) * (0.6 + 0.4 * sin(time + h1(c) * 6.28));
            for (int k = 0; k < 2; k++) {
                vec2 o = c + (k == 0 ? vec2(1, 0) : vec2(h1(c) > 0.5 ? 1 : -1, 1));
                vec2 b = node(o); float t; float s = seg(p, a, b, t);
                float fade = smoothstep(1.7, 0.7, length(a - b));
                col += c1.rgb * smoothstep(0.022, 0.0, s) * 0.22 * fade;
                float pulse = fract(time * 0.25 + h1(c + float(k)) * 7.0);
                col += c2.rgb * smoothstep(0.045, 0.0, s) * exp(-pow((t - pulse) * 14.0, 2.0)) * fade * step(0.6, h1(c + 3.1));
            }
        }
    } else if (mode < 1.5) {
        vec2 p = uv * 18.0, id = floor(p), f = fract(p) - 0.5;
        float horiz = step(0.5, h1(vec2(floor(id.x / 4.0), id.y)));
        float line = smoothstep(0.06, 0.03, abs(horiz > 0.5 ? f.y : f.x));
        float on = step(0.35, h1(id * 0.37));
        col += c1.rgb * line * on * 0.13;
        float flow = fract((horiz > 0.5 ? p.x : p.y) * 0.08 - time * 0.3 + h1(vec2(horiz > 0.5 ? id.y : id.x, 3.0)));
        col += c2.rgb * line * on * smoothstep(0.9, 1.0, flow) * 0.8;
        col += c1.rgb * smoothstep(0.17, 0.13, length(f)) * smoothstep(0.07, 0.1, length(f)) * step(0.86, h1(id)) * 0.45;
    } else if (mode > 2.5) {
        vec2 p = uv * 11.0 + vec2(noise(uv * 3.0), noise(uv * 3.0 + 7.0)) * 1.6;
        vec2 id = floor(p); float d1 = 8.0, d2 = 8.0; vec2 who = id;
        for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) {
            vec2 c = id + vec2(x, y), o = c + 0.5 + 0.34 * sin(time * 0.25 + h2(c) * 6.28);
            float d = length(p - o);
            if (d < d1) { d2 = d1; d1 = d; who = c; } else if (d < d2) d2 = d;
        }
        float wall = smoothstep(0.11, 0.0, d2 - d1);
        float nucleus = smoothstep(0.24, 0.17, d1 + (noise(p * 7.0) - 0.5) * 0.07) * step(0.25, h1(who));
        vec3 eosin = vec3(0.52, 0.20, 0.27), haem = vec3(0.24, 0.17, 0.42);
        col = mix(col, eosin, 0.13 + 0.11 * h1(who + 2.0) + 0.07 * noise(p * 9.0));
        col = mix(col, vec3(0.86, 0.62, 0.62), wall * 0.17);
        col = mix(col, haem, nucleus * (0.42 + 0.2 * noise(p * 14.0)));
    } else {
        float n = noise(uv * 2.4 + vec2(time * 0.025, 0.0)) * 0.65 + noise(uv * 5.0 - vec2(0.0, time * 0.02)) * 0.35;
        float v = n * 16.0, iso = 1.0 - smoothstep(0.0, 1.6, abs(fract(v - 0.5) - 0.5) / fwidth(v));
        col = mix(col, c1.rgb, iso * 0.28);
    }
    col *= 1.0 - 0.55 * smoothstep(0.35, 1.05, length(qt_TexCoord0 - 0.5));
    col += (h1(qt_TexCoord0 * 911.0) - 0.5) * 0.018;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
