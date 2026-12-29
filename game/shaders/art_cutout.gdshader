shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// One material for every building: UV2.x picks the surface, COLOR.rgb tints it, COLOR.a is baked corner shading.
uniform sampler2DArray surfaces : filter_linear_mipmap, repeat_enable;
// Terraced models: UV2.y = 1 to 4 says which step a corner belongs to (2.5 = halfway from 2 to 3); INSTANCE_CUSTOM holds the
// height of each step on this plot. +8 = a wall that grows with the slope: its picture repeats instead of stretching.
void vertex() {
	if (UV2.y > 0.5) {
		bool grows = UV2.y > 8.0;
		float s = (grows ? UV2.y - 8.0 : UV2.y) - 1.0;
		vec4 h = INSTANCE_CUSTOM;
		float lift = mix(mix(mix(h.x, h.y, clamp(s, 0.0, 1.0)), h.z, clamp(s - 1.0, 0.0, 1.0)), h.w, clamp(s - 2.0, 0.0, 1.0));
		VERTEX.y += lift;
		if (grows) { UV.y -= lift * 4.0; }
	}
}
void fragment() {
	float layer = floor(UV2.x + 0.5);
	vec4 t = texture(surfaces, vec3(UV, layer));
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	vec3 c = t.rgb * COLOR.rgb;
	// The phone (Compatibility) renderer lights in sRGB, desktop renderers in linear
	ALBEDO = OUTPUT_IS_SRGB ? c * sqrt(COLOR.a) : pow(c, vec3(2.2)) * COLOR.a;
	ROUGHNESS = 1.0;
}
