#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float amount; vec2 res; float radius; };
void main() {
    vec2 p = qt_TexCoord0 * res;
    float n = fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453);
    float v = length((qt_TexCoord0 - 0.5) * vec2(1.0, 0.9));
    float vig = smoothstep(0.45, 0.85, v) * 0.22;
    float g = n * amount;
    // premultiplied: film grain over a soft lens vignette
    vec2 q = abs(p - res * 0.5) - res * 0.5 + radius;
    float inside = clamp(0.5 - (length(max(q, 0.0)) - radius), 0.0, 1.0);
    fragColor = vec4(vec3(g * 0.8), g + vig) * inside * qt_Opacity;
}
