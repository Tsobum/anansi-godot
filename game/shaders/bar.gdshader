shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled;
// Health and progress bars that face the camera. INSTANCE_CUSTOM: rgb = colour, a = how full. The instance's x scale is the width.
varying flat vec4 bar;

void vertex() {
	bar = INSTANCE_CUSTOM;
	// turn first, then stretch along the screen: the other way round slants wide bars
	float wide = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * wide, INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	bool edge = UV.x < 0.03 || UV.x > 0.97 || UV.y < 0.18 || UV.y > 0.82;
	ALBEDO = edge ? vec3(0.03, 0.02, 0.01) : (UV.x < bar.a ? bar.rgb : vec3(0.10, 0.08, 0.06));
	ALPHA = 0.95;
}
