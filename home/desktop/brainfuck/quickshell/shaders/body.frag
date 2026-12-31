VARYING vec3 vP;
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float vn(vec3 p) {
    vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
               mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { return 0.55 * vn(p) + 0.3 * vn(p * 2.3) + 0.15 * vn(p * 5.1); }

void MAIN()
{
    // post-mortem pallor with natural mottling and pores
    vec3 c = vec3(0.66, 0.51, 0.43);
    c *= 0.9 + 0.2 * fbm(vP * 0.22);
    c = mix(c, vec3(0.55, 0.47, 0.44), smoothstep(0.45, 0.8, fbm(vP * 0.07)) * 0.5);
    c *= 1.0 - smoothstep(0.68, 0.9, vn(vP * 2.4)) * 0.13;
    float rough = 0.55;

    // lividity pools on the dependent side (side = 1 back, -1 front)
    float d = (midZ - vP.z) * side / 8.0;
    float patchy = smoothstep(1.0 - livor * 1.15, 1.25 - livor * 1.1, fbm(vP * 0.3));
    float pool = smoothstep(-0.05, 0.75, d + (fbm(vP * 0.16) - 0.5) * 0.5) * mix(patchy, 1.0, smoothstep(0.55, 0.95, livor));
    // contact pallor: skin pressed on the floor cannot fill
    float band = max(max(exp(-pow((vP.y - 133.0) / 6.0, 2.0)), exp(-pow((vP.y - 88.0) / 6.0, 2.0))), exp(-pow((vP.y - 33.0) / 5.0, 2.0)));
    float contact = smoothstep(0.7, 1.05, d) * band;
    float amount = pool * min(1.0, livor * 1.6) * (1.0 - contact);
    float thumb = smoothstep(3.8, 2.4, distance(vP.xy, pressAt.xy)) * step(0.0, (midZ - vP.z) * side);
    amount *= 1.0 - thumb * press;
    c = mix(c, livorTint.rgb * (0.85 + 0.3 * vn(vP * 0.8)), amount * 0.88);

    // green discolouration starts over the right lower abdomen
    float near = exp(-pow(distance(vP, greenAt) / (4.0 + green * 16.0), 2.0));
    c = mix(c, vec3(0.27, 0.36, 0.2), near * min(1.0, green * 1.8) * (0.55 + 0.45 * fbm(vP * 0.45)));
    // marbling: blood breakdown tracing the superficial veins
    float line = 1.0 - abs(fbm(vP * 0.19 + fbm(vP * 0.08) * 2.0) * 2.0 - 1.0);
    float region = smoothstep(105.0, 125.0, vP.y) * (1.0 - smoothstep(150.0, 158.0, vP.y));
    c = mix(c, vec3(0.2, 0.19, 0.13), smoothstep(0.9, 0.985, line) * marble * region);

    // surgical drape over the pelvis
    if (vP.y > 72.0 && vP.y < 93.0 && abs(vP.x) < 19.0) {
        float fold = fbm(vec3(vP.x * 0.55, vP.y * 0.12, vP.z * 0.2));
        c = vec3(0.06, 0.2, 0.17) * (0.65 + 0.9 * fold);
        if (vP.y > 91.6 || vP.y < 73.4) c *= 1.35;
        rough = 0.92;
    }
    BASE_COLOR = vec4(c, 1.0);
    ROUGHNESS = rough;
    METALNESS = 0.0;
    SPECULAR_AMOUNT = 0.45;
}
