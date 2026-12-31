VARYING vec3 vP;
VARYING vec3 vW;

float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float vn(vec3 p) {
    vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
               mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { return 0.55 * vn(p) + 0.3 * vn(p * 2.3) + 0.15 * vn(p * 5.1); }
// thin branching lines, used for surface vessels
float veins(vec3 p) { float a = 1.0 - abs(fbm(p) * 2.0 - 1.0); return smoothstep(0.9, 0.99, a); }
// surface height, per tissue type; the gradient becomes the bump
float height(vec3 p, int t) {
    if (t == 0) return fbm(p * 1.3) * 0.5 - smoothstep(0.76, 0.92, vn(p * 3.6)) * 0.12;
    if (t == 1 || t == 5) { vec3 q = p - axis * dot(p, axis) * 0.94; return fbm(q * 2.6); }
    if (t == 6) return vn(p * 5.0) * 0.25 + fbm(p * 1.1) * 0.3;
    return fbm(p * 0.9) * 0.55 + vn(p * 4.0) * 0.12;
}

void MAIN()
{
    int t = int(kind + 0.5);
    vec3 p = vP;
    vec3 c = tint.rgb;
    float rough = 0.45, spec = 0.5;
    float m = fbm(p * 0.45), fine = vn(p * 3.2);

    if (t == 0) {            // bone: yellowed ivory, porous
        c = mix(c * 0.78, c * 1.1, m);
        c = mix(c, vec3(0.42, 0.27, 0.13), smoothstep(0.55, 0.85, fbm(p * 0.22)) * 0.35);
        c *= 1.0 - smoothstep(0.78, 0.94, vn(p * 3.6)) * 0.16;
        rough = 0.62; spec = 0.3;
    } else if (t == 1) {     // muscle: fibre bundles and fascia
        vec3 q = p - axis * dot(p, axis) * 0.94;
        float f = fbm(q * 2.6);
        c = mix(c * 0.6, c * 1.35, smoothstep(0.3, 0.7, f));
        c = mix(c, vec3(0.72, 0.62, 0.56), smoothstep(0.64, 0.8, vn(q * 1.3)) * 0.45);
        rough = 0.38; spec = 0.6;
    } else if (t == 2) {     // viscera: mottled, wet, veined
        c = mix(c * 0.72, c * 1.22, m);
        c = mix(c, vec3(0.62, 0.46, 0.22), smoothstep(0.66, 0.82, fbm(p * 0.33 + 4.0)) * 0.4);
        c = mix(c, vec3(0.22, 0.03, 0.05), veins(p * 0.5) * 0.65);
        rough = 0.2 + fine * 0.14; spec = 0.85;
    } else if (t == 3) {     // brain: pink grey under pia, fine red vessels
        c = mix(c * 0.82, c * 1.12, m);
        c = mix(c, vec3(0.45, 0.05, 0.06), veins(p * 0.85) * 0.75);
        rough = 0.28; spec = 0.75;
    } else if (t == 4) {     // vessel wall
        c *= 0.82 + 0.36 * m;
        rough = 0.24; spec = 0.8;
    } else if (t == 5) {     // nerve
        c *= 0.85 + 0.3 * fbm((p - axis * dot(p, axis) * 0.94) * 2.6);
        rough = 0.42;
    }

    // bump from the height field (objects are never rotated, so object and world axes agree)
    const float e = 0.12;
    float h = height(p, t);
    vec3 g = vec3(height(p + vec3(e,0,0), t) - h, height(p + vec3(0,e,0), t) - h, height(p + vec3(0,0,e), t) - h) / e;
    vec3 n = normalize(NORMAL);
    g -= n * dot(g, n);
    n = normalize(n - g * (t == 0 ? 0.35 : 0.22));

    float rim = pow(1.0 - abs(dot(n, normalize(CAMERA_POSITION - vW))), 3.0);
    // wet tissue scatters light back at grazing angles
    if (t >= 1 && t <= 4) c += tint.rgb * rim * 0.35;
    c = mix(c, glowTint.rgb, clamp(glow * (0.22 + rim * 0.9), 0.0, 1.0));

    BASE_COLOR = vec4(c, 1.0);
    ROUGHNESS = rough;
    METALNESS = 0.0;
    SPECULAR_AMOUNT = spec;
    NORMAL = n;
}
