shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 color_a = vec3(0.95, 0.72, 0.10);
uniform vec3 color_b = vec3(0.055, 0.055, 0.065);
uniform float stripe_count = 10.0;

void fragment() {
    float s = step(0.5, fract(UV.x * stripe_count));
    ALBEDO = mix(color_a, color_b, s);
}
