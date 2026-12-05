shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
uniform sampler2D cracks : repeat_enable, filter_linear;
uniform float damage = 0.0;
varying vec3 shell_pos;

void vertex() {
	shell_pos = VERTEX;
}

void fragment() {
	vec2 uv = vec2(atan(shell_pos.z + 0.085, shell_pos.x) / TAU + 0.5, shell_pos.y / 1.85);
	float line = texture(cracks, uv).r;
	if (line >= min(damage, 0.97)) { discard; }
	ALBEDO = vec3(0.06, 0.024, 0.012);
	ALPHA = 1.0;
}
