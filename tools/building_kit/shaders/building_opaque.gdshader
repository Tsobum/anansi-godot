shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// One material for every building: UV2.x picks the surface, COLOR.rgb tints it, COLOR.a is baked corner shading.
uniform sampler2DArray surfaces : filter_linear_mipmap, repeat_enable;
void fragment() {
	float layer = floor(UV2.x + 0.5);
	vec3 t = texture(surfaces, vec3(UV, layer)).rgb;
	if (layer == 16.0) {   // pool water: a second drifting copy makes the light lines move
		t = 0.5 * (texture(surfaces, vec3(UV * 0.8 + vec2(TIME * 0.012, 0.0), layer)).rgb + texture(surfaces, vec3(UV * 0.6 + vec2(0.37, -TIME * 0.015), layer)).rgb);
	}
	vec3 c = t.rgb * COLOR.rgb;
	// The phone (Compatibility) renderer lights in sRGB, desktop renderers in linear
	ALBEDO = OUTPUT_IS_SRGB ? c * sqrt(COLOR.a) : pow(c, vec3(2.2)) * COLOR.a;
	ROUGHNESS = 1.0;
}
