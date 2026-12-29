shader_type spatial;
render_mode specular_disabled;
#include "res://game/shaders/wash.gdshaderinc"
uniform sampler2D roads : filter_linear, repeat_disable;
uniform float tiles = 100.0;
uniform float grid = 0.0; // 1 = show the tiles, while building
varying vec2 at;

void vertex() { at = VERTEX.xz; }

void fragment() {
	float r = smoothstep(0.35, 0.6, texture(roads, at / tiles).r);
	vec3 c = mix(COLOR.rgb, vec3(0.55, 0.48, 0.38), r);
	if (wet) { // two washes of unlike size and direction, so that no pattern shows from far away
		vec4 far = texture(wash, mat2(vec2(0.91, 0.42), vec2(-0.42, 0.91)) * at * 0.023);
		c = mix(c * vec3(1.02, 1.04, 1.12), vec3(0.52, 0.42, 0.31), r * 0.7);
		c *= mix(vec3(1.05, 1.01, 0.92), vec3(0.93, 1.0, 1.04), far.g) * mix(1.05, 0.95, far.r);
		ALBEDO = lay_wash(c, vec3(at.x, 0.0, at.y), vec3(0.0, 1.0, 0.0), 0.105);
	} else {
		ALBEDO = pow(c, vec3(1.6)); // palette is written in screen colours
	}
	if (grid > 0.0) {
		vec2 g = abs(fract(at - 0.5) - 0.5) / max(fwidth(at), vec2(0.0001));
		ALBEDO = mix(ALBEDO, vec3(0.95, 0.88, 0.62), (1.0 - clamp(min(g.x, g.y) - 0.4, 0.0, 1.0)) * 0.45 * grid);
	}
	ROUGHNESS = 1.0;
}
