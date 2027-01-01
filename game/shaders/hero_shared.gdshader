shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
// A hero of shared pieces: the sheet carries colour and shade; where it is see-through, his cloth ends.
uniform sampler2D paint : filter_linear_mipmap, repeat_disable;

void fragment() {
	vec4 c = texture(paint, UV);
	if (c.a < 0.5) { discard; }
	if (!FRONT_FACING) { c.rgb *= vec3(0.55, 0.56, 0.66); }
	ALBEDO = OUTPUT_IS_SRGB ? c.rgb : pow(c.rgb, vec3(2.2));
	ROUGHNESS = 1.0;
}
