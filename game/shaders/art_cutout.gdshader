shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// One material for every building: UV2.x picks the surface, COLOR.rgb tints it, COLOR.a is baked corner shading.
uniform sampler2DArray surfaces : filter_linear_mipmap, repeat_enable;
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
