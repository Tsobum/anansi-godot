// Watercolour, shared by buildings, land and trees. Paint sticks to places in the world, so it doesn't slide when the view turns.
uniform bool wet = false;
uniform bool fine = true; // false for distant models: one look-up less
uniform sampler2D wash : filter_linear_mipmap, repeat_enable; // R water, G pigment, B rims of dried puddles, A paper tooth
const vec3 PAPER = vec3(0.955, 0.93, 0.87);

// c: colour in screen values. n: world normal. scale: puddles per tile.
vec3 lay_wash(vec3 c, vec3 at, vec3 n, float scale) {
	n = abs(n);
	vec2 q = n.y > 0.75 ? at.xz : (n.x > n.z ? at.zy : at.xy);
	vec4 w = texture(wash, q * scale + vec2(at.x + at.y, at.z - at.y) * scale * 0.21);
	vec4 f = fine ? texture(wash, mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * q * scale * 3.7 + 0.37) : vec4(0.5, 0.5, 0.12, 0.5);
	c *= mix(vec3(1.03, 0.97, 0.89), vec3(0.91, 0.97, 1.02), smoothstep(0.25, 0.75, w.g * 0.7 + f.g * 0.3));
	float thick = mix(0.56, 1.02, smoothstep(0.08, 0.92, w.r * 0.7 + f.r * 0.3)) + w.b * 0.22 + f.b * 0.10 + (f.a - 0.5) * 0.12;
	return PAPER * pow(clamp(c / PAPER, 0.03, 1.0), vec3(thick));
}
