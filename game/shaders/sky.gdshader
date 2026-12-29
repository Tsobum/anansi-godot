shader_type sky;
// A washed sky: paper near the horizon, blue above, clouds left open in the paint.
global uniform float world_night;
uniform sampler2D wash : filter_linear_mipmap, repeat_enable;
uniform vec3 high : source_color = vec3(0.42, 0.60, 0.80);
uniform vec3 low : source_color = vec3(0.86, 0.88, 0.86);

void sky() {
	float y = clamp(EYEDIR.y, 0.0, 1.0);
	vec2 q = EYEDIR.xz / (y + 0.25);
	float puff = texture(wash, q * 0.16).r * 0.6 + texture(wash, q * 0.37 + 0.4).g * 0.4;
	vec3 c = mix(low, high, smoothstep(0.0, 0.55, y));
	COLOR = mix(c, mix(vec3(0.97, 0.96, 0.93), high * 1.6 + 0.03, world_night), smoothstep(0.52, 0.80, puff) * 0.75);
	if (world_night > 0.3) { // stars between the clouds
		vec2 s = floor(q * 60.0);
		float star = fract(sin(dot(s, vec2(12.9898, 78.233))) * 43758.5453);
		COLOR += vec3(0.9, 0.92, 1.0) * step(0.985, star) * smoothstep(0.42, 0.10, length(fract(q * 60.0) - 0.5)) * (world_night - 0.3) * smoothstep(0.60, 0.45, puff) * smoothstep(0.05, 0.25, y);
	}
}
