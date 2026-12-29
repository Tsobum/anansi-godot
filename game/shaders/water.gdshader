shader_type spatial;
render_mode specular_disabled, shadows_disabled, depth_draw_never;
// River and lake: pale at the edge, deeper blue in the middle, slow ripples. One flat sheet; it shows where the land lies lower.
#include "res://game/shaders/wash.gdshaderinc"
uniform sampler2D land : filter_linear, repeat_disable;
uniform float side = 169.0; // corners of the land along one side
uniform float margin = 44.0;
uniform vec3 sky : source_color = vec3(0.6, 0.75, 0.85);
varying vec3 at;

void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float deep = at.y - texture(land, (at.xz + margin + 0.5) / side).r;
	vec4 a = texture(wash, at.xz * 0.055 + vec2(TIME * 0.006, TIME * 0.004));
	vec4 b = texture(wash, at.zx * 0.13 - vec2(TIME * 0.011, 0.0));
	float d = clamp(deep / 0.72 + (a.r - 0.5) * 0.45, 0.0, 1.0);
	vec3 c = mix(vec3(0.72, 0.83, 0.77), vec3(0.27, 0.48, 0.54), smoothstep(0.05, 0.95, d));
	c = mix(c, vec3(0.40, 0.52, 0.66), a.g * 0.30);
	c = mix(c, vec3(0.93, 0.96, 0.95), smoothstep(0.60, 0.95, b.b) * 0.35 + (1.0 - smoothstep(0.02, 0.13, deep + (b.r - 0.5) * 0.10)) * 0.55); // ripples and a bright rim
	float flat_ = pow(1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0), 3.0);
	ALBEDO = mix(c, sky, flat_ * 0.5);
	ALPHA = clamp(smoothstep(0.0, 0.10, deep) * (0.72 + 0.25 * d), 0.0, 1.0);
	ROUGHNESS = 1.0;
}
