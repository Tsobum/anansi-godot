shader_type spatial;
render_mode specular_disabled;
uniform sampler2D roads : filter_linear, repeat_disable;
uniform float tiles = 100.0;
uniform float grid = 0.0; // 1 = show the tiles, while building
varying vec2 at;

void vertex() { at = VERTEX.xz; }

void fragment() {
	float r = smoothstep(0.35, 0.6, texture(roads, at / tiles).r);
	ALBEDO = pow(mix(COLOR.rgb, vec3(0.55, 0.48, 0.38), r), vec3(1.6)); // palette is written in screen colours
	if (grid > 0.0) {
		vec2 g = abs(fract(at - 0.5) - 0.5) / max(fwidth(at), vec2(0.0001));
		ALBEDO = mix(ALBEDO, vec3(0.95, 0.88, 0.62), (1.0 - clamp(min(g.x, g.y) - 0.4, 0.0, 1.0)) * 0.45 * grid);
	}
	ROUGHNESS = 1.0;
}
