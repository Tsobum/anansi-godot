shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
// A painted character: the picture carries the colour, COLOR.r the baked shade, which leans to blue.
uniform sampler2D paint : filter_linear_mipmap, repeat_disable;

void fragment() {
	vec3 c = texture(paint, UV).rgb * mix(vec3(0.62, 0.66, 0.84), vec3(1.0), COLOR.r);
	if (!FRONT_FACING) { c *= vec3(0.55, 0.56, 0.66); }
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
	ROUGHNESS = 1.0;
}
