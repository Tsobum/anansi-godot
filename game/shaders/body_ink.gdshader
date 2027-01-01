shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The ink line round a character seen from close by.
#include "res://game/shaders/skinned.gdshaderinc"
uniform sampler2DArray paint : filter_linear_mipmap, repeat_disable;
uniform float wide = 0.0085;
varying flat float layer;

void vertex() {
	vec4 a, b, c;
	bend(INSTANCE_CUSTOM, CUSTOM0, CUSTOM1, a, b, c);
	vec4 p = vec4(VERTEX + normalize(CUSTOM2.xyz) * wide, 1.0);
	VERTEX = vec3(dot(a, p), dot(b, p), dot(c, p));
	layer = UV2.x;
}

void fragment() {
	if (layer > -0.5 && texture(paint, vec3(UV, floor(layer + 0.5))).a < 0.5) { discard; }
	vec3 c = vec3(0.17, 0.12, 0.11);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
