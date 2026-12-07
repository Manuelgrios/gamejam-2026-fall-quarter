shader_type spatial;
render_mode unshaded;

uniform sampler2D palette : source_color, filter_nearest;

void fragment() {
	vec3 source = texture(palette, UV).rgb;
	float yellow = smoothstep(0.20, 0.60, source.r - source.b)
		* smoothstep(0.10, 0.55, source.g - source.b);
	float blue = smoothstep(0.07, 0.30, source.b - source.r);

	vec3 warm = source * vec3(0.98, 0.94, 0.82);
	vec3 amber = vec3(1.0, 0.72, 0.12) * mix(0.55, 1.0, source.r);
	vec3 teal = mix(vec3(0.04, 0.30, 0.37), vec3(0.11, 0.85, 0.91), source.b);
	vec3 grade = mix(mix(warm, amber, yellow), teal, blue);

	vec3 key = normalize(vec3(-0.45, 0.5, 0.74));
	float light = 0.58 + 0.42 * max(dot(normalize(NORMAL), key), 0.0);
	ALBEDO = grade * light;
}
