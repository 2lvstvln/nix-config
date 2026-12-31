VARYING vec3 vN;
VARYING vec3 vV;
void MAIN()
{
    float rim = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), 2.0);
    FRAGCOLOR = vec4(tint.rgb, (rim * 0.9 + 0.035) * strength);
}
