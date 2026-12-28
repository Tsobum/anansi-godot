shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled;
// Health and progress bars that face the camera. INSTANCE_CUSTOM: rgb = colour, a = how full
varying flat vec4 bar;

void vertex() {
	bar = INSTANCE_CUSTOM;
	vec3 right = normalize(INV_VIEW_MATRIX[0].xyz), up = normalize(INV_VIEW_MATRIX[1].xyz);
	VERTEX = right * VERTEX.x + up * VERTEX.y;
}

void fragment() {
	bool edge = UV.x < 0.03 || UV.x > 0.97 || UV.y < 0.18 || UV.y > 0.82;
	ALBEDO = edge ? vec3(0.03, 0.02, 0.01) : (UV.x < bar.a ? bar.rgb : vec3(0.10, 0.08, 0.06));
	ALPHA = 0.95;
}
