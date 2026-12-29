shader_type sky;
// A washed sky: paper near the horizon, blue above, clouds left open in the paint.
uniform sampler2D wash : filter_linear_mipmap, repeat_enable;
uniform vec3 high : source_color = vec3(0.42, 0.60, 0.80);
uniform vec3 low : source_color = vec3(0.86, 0.88, 0.86);

void sky() {
	float y = clamp(EYEDIR.y, 0.0, 1.0);
	vec2 q = EYEDIR.xz / (y + 0.25);
	float puff = texture(wash, q * 0.16).r * 0.6 + texture(wash, q * 0.37 + 0.4).g * 0.4;
	vec3 c = mix(low, high, smoothstep(0.0, 0.55, y));
	COLOR = mix(c, vec3(0.97, 0.96, 0.93), smoothstep(0.52, 0.80, puff) * 0.75);
}
