shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The ink line round a character in close-up: the model once more, a little wider, seen from inside. The tangent says which way a corner points; it bends with the bones.
uniform float wide = 0.0085;

void vertex() { VERTEX += normalize(TANGENT) * wide; }

void fragment() {
	vec3 c = vec3(0.17, 0.12, 0.11);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
