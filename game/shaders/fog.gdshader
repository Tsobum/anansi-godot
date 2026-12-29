shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Unknown land: drifting mist with a clearing around the town and one for every stronghold that has been found
uniform float reach = 16.0;
uniform vec2 centre = vec2(30.0);
uniform vec4 holes[8]; // x, z, radius
uniform sampler2D land : filter_linear, repeat_disable; // heights: the mist thins out where a slope comes up through it
uniform float side = 169.0;
uniform float margin = 44.0;
uniform float level = 1.7;
uniform vec3 tint : source_color = vec3(0.62, 0.66, 0.72);
varying vec2 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }

void fragment() {
	float puff = noise(at * 0.22 + TIME * 0.05) * 0.6 + noise(at * 0.6 - TIME * 0.07) * 0.4;
	vec2 d = abs(at - centre);
	float far = max(d.x, d.y) - reach + (puff - 0.5) * 3.0;
	float a = smoothstep(0.2, 4.5, far);
	for (int i = 0; i < 8; i++) {
		if (holes[i].z > 0.0) { a *= smoothstep(holes[i].z * 0.6, holes[i].z + 1.5, distance(at, holes[i].xy) + (puff - 0.5) * 2.0); }
	}
	a *= smoothstep(0.0, 1.3, level - texture(land, (at + margin + 0.5) / side).r + (puff - 0.5) * 0.5);
	ALBEDO = tint * (0.72 + 0.4 * puff);
	ALPHA = a * (0.80 + 0.2 * puff) * mix(0.25, 1.0, smoothstep(0.03, 0.22, abs(dot(normalize(VIEW), NORMAL)))); // no bright line when seen edge-on
}
