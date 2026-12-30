shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
// Puffs of chimney smoke and steam. Every copy is one puff that rises from its place, grows, drifts with the wind and fades,
// again and again. INSTANCE_CUSTOM: x = when in its life it starts, y = 0 smoke, 1 steam, 2 light from a well, 3 fireflies, z = a random number.
#include "res://game/shaders/weather.gdshaderinc"
uniform sampler2D wash : filter_linear_mipmap, repeat_enable;
uniform float strength = 1.0;
varying float show;
varying float kind;
varying vec2 spot;

void vertex() {
	float r = INSTANCE_CUSTOM.z;
	kind = INSTANCE_CUSTOM.y;
	float life = fract(TIME * mix(0.13, 0.17 * (0.85 + 0.3 * r), kind) + INSTANCE_CUSTOM.x);
	vec3 at = MODEL_MATRIX[3].xyz;
	at.y += life * mix(1.0, 0.42, kind);
	at.xz += vec2(0.42, 0.20) * life * life * mix(1.0, 0.35, kind); // the wind, the same for the whole town
	at.xz += vec2(sin(TIME * 0.7 + r * 30.0), cos(TIME * 0.6 + r * 50.0)) * 0.035 * life;
	float size = mix(mix(0.055, 0.25, sqrt(life)), mix(0.10, 0.24, life), kind) * (0.85 + 0.3 * r);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	if (kind > 1.5) { // light: a glowing puff over the well, or a firefly on its own small round
		float t = TIME * (0.35 + 0.25 * r) + r * 40.0;
		at = MODEL_MATRIX[3].xyz + (kind > 2.5 ? vec3(sin(t) * 0.42, sin(t * 1.7 + r * 9.0) * 0.22, cos(t * 0.8 + r * 5.0) * 0.42) : vec3(sin(t) * 0.03, life * 0.55, cos(t) * 0.03));
		size = kind > 2.5 ? 0.022 + 0.012 * r : mix(0.13, 0.05, life);
	}
	vec2 q = (UV - 0.5) * 2.0;
	vec3 p = at + (right * q.x + up * -q.y) * size;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
	show = smoothstep(0.0, 0.12, life) * (1.0 - smoothstep(0.45, 1.0, life)) * strength;
	if (kind > 2.5) { show = strength * (0.35 + 0.65 * smoothstep(-0.2, 0.6, sin(TIME * (1.2 + r) + r * 60.0))); }
	spot = UV * 0.16 + vec2(r, r * 3.7);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	if (kind > 1.5) {
		float d = length(q);
		vec3 glow = kind > 2.5 ? vec3(0.98, 0.95, 0.52) : vec3(0.62, 0.98, 0.92);
		ALBEDO = mix(glow, vec3(1.0), smoothstep(0.5, 0.0, d));
		ALPHA = clamp((1.0 - smoothstep(0.1, 1.0, d)) * show * mix(0.45, 1.0, world_night) * (kind > 2.5 ? 1.0 : 0.6), 0.0, 1.0);
	} else {
	float rough = texture(wash, spot).r - 0.5;
	float body = 1.0 - smoothstep(0.05, 0.98, length(q) + rough * 0.7);
	vec3 day = mix(vec3(0.88, 0.87, 0.87), vec3(0.95, 0.97, 0.98), kind);
	day -= vec3(0.07) * q.y * (1.0 - kind); // a little darker below
	ALBEDO = mix(day, day * vec3(0.44, 0.49, 0.66), world_night);
	float cold = 1.0 + 0.35 * world_snow; // breath shows more in winter
	ALPHA = clamp(body * show * mix(0.80, 0.55 * cold, kind), 0.0, 1.0);
	}
}
