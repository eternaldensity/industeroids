shader_type spatial;
render_mode cull_disabled, diffuse_burley;

// Ore scanner: classifies vertex colours into iron / ice and adds an emissive
// glow within scan_radius of scan_origin, scaled by scan_strength.

uniform float scan_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 scan_origin = vec3(0.0);
uniform float scan_radius = 30.0;

varying vec3 vcolor;
varying vec3 wpos;

void vertex() {
    vcolor = COLOR.rgb;
    wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    ALBEDO = vcolor;
    ROUGHNESS = 0.92;
    METALLIC = 0.0;

    float iron = step(0.55, vcolor.r) * step(vcolor.g * 1.5, vcolor.r);
    float ice  = step(0.60, vcolor.b) * step(vcolor.r * 1.2, vcolor.b);
    float copper = step(0.50, vcolor.g) * step(vcolor.r * 1.8, vcolor.g);
    float silicon = step(0.65, vcolor.r) * step(0.65, vcolor.g) * step(vcolor.b + 0.15, vcolor.r);

    float d = distance(wpos, scan_origin);
    float falloff = 1.0 - smoothstep(scan_radius * 0.45, scan_radius, d);
    float g = scan_strength * falloff;

    // faint permanent tint so ore is readable even without a scan
    EMISSION = vec3(1.0, 0.28, 0.12) * iron * (0.12 + 1.8 * g)
             + vec3(0.20, 0.70, 1.0) * ice * (0.12 + 1.8 * g)
             + vec3(0.15, 0.95, 0.65) * copper * (0.12 + 1.8 * g)
             + vec3(1.0, 0.90, 0.45) * silicon * (0.12 + 1.8 * g);
}
