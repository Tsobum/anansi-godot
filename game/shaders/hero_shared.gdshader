shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
// A hero of shared pieces: the sheet carries colour and shade; where it is see-through, his cloth ends.
uniform sampler2D paint : filter_linear_mipmap, repeat_disable;
uniform vec4 dye = vec4(0.0);       // another colour for this piece, and how strongly
uniform vec3 usual = vec3(0.4);      // the colour of the piece on average
const vec3 SKIN = vec3(0.98, 0.89, 0.82);      // what shows of an ear between the hair is not dyed

void fragment() {
	vec4 c = texture(paint, UV);
	if (c.a < 0.5) { discard; }
	float light = dot(c.rgb, vec3(0.3, 0.59, 0.11)) / dot(usual, vec3(0.3, 0.59, 0.11));
	float skin = step(0.35, distance(usual, SKIN)) * (1.0 - smoothstep(0.12, 0.22, distance(c.rgb, SKIN)));
	c.rgb = mix(c.rgb, min(dye.rgb * light, vec3(1.0)), dye.a * (1.0 - skin));
	if (!FRONT_FACING) { c.rgb *= vec3(0.55, 0.56, 0.66); }
	ALBEDO = OUTPUT_IS_SRGB ? c.rgb : pow(c.rgb, vec3(2.2));
	ROUGHNESS = 1.0;
}
