shader_type spatial;
render_mode specular_disabled;
// Vertex colour alpha: 1 = takes the instance tint (roof, trim), 0.5 = window (glows at night), 0 = as is
uniform float night = 0.0;
varying flat vec3 tint;

void vertex() { tint = INSTANCE_CUSTOM.rgb; }

void fragment() {
	bool window = COLOR.a > 0.25 && COLOR.a < 0.75;
	vec3 c = COLOR.a >= 0.75 ? COLOR.rgb * tint : COLOR.rgb;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 0.78);
	ALBEDO = pow(c, vec3(1.6)); // palette is written in screen colours
	if (window) { EMISSION = vec3(1.0, 0.62, 0.22) * night * 1.6; }
	ROUGHNESS = 1.0;
}
