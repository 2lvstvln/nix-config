#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float p; float aspect; vec4 edge; };
layout(binding = 1) uniform sampler2D fromTex;
layout(binding = 2) uniform sampler2D toTex;
float h1(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 v) { vec2 i = floor(v), f = fract(v); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void main() {
    vec2 uv = qt_TexCoord0, d = (uv - 0.5) * vec2(aspect, 1.0);
    float r = length(d) + (noise(uv * vec2(aspect, 1.0) * 7.0) - 0.5) * 0.16;
    float R = p * (length(vec2(aspect, 1.0)) * 0.5 + 0.2) - 0.09;
    float inside = smoothstep(R + 0.012, R - 0.012, r);
    float ring = exp(-pow((r - R) * 20.0, 2.0)) * sin(p * 3.14159);
    vec2 push = normalize(d + 0.0001) * ring * 0.03;
    vec3 c = mix(texture(fromTex, uv - push).rgb, texture(toTex, uv - push * 0.5).rgb, inside);
    fragColor = vec4(c + edge.rgb * ring * 0.55, 1.0) * qt_Opacity;
}
