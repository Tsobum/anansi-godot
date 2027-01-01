shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The ink line of hero_ink.gdshader for heroes of shared pieces: none where the sheet is see-through.
uniform sampler2D paint : filter_linear_mipmap, repeat_disable;
uniform float wide = 0.0085;

void vertex() { VERTEX += normalize(TANGENT) * wide; }

void fragment() {
	if (texture(paint, UV).a < 0.5) { discard; }
	vec3 c = vec3(0.17, 0.12, 0.11);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
