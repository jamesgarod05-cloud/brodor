shader_type spatial;
render_mode diffuse_burley, specular_disabled;

uniform float color_steps : hint_range(2.0, 16.0) = 5.0;

void fragment() {
    ALBEDO = floor(ALBEDO * color_steps) / color_steps;
}
