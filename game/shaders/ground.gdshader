shader_type spatial;
render_mode specular_disabled;
#include "res://game/shaders/wash.gdshaderinc"
#include "res://game/shaders/weather.gdshaderinc"
uniform sampler2D roads : filter_linear, repeat_disable;
uniform float tiles = 100.0;
uniform float grid = 0.0; // 1 = show the tiles, while building
uniform float water = -100.0; // height of the river
varying vec2 at;
varying float up;
varying vec3 facing;

void vertex() { at = VERTEX.xz; up = VERTEX.y; facing = NORMAL; }

// Wet on wet: colours dropped into each other while the paper is still wet, so nothing has a hard edge.
vec3 meet(vec3 c, float steep) {
	vec4 a = texture(wash, mat2(vec2(0.91, 0.42), vec2(-0.42, 0.91)) * at * 0.0135);
	vec4 b = texture(wash, mat2(vec2(0.35, -0.94), vec2(0.94, 0.35)) * at * 0.037 + 0.31);
	float big = smoothstep(0.28, 0.72, a.r * 0.65 + b.g * 0.35);
	float mid = smoothstep(0.25, 0.75, b.r * 0.7 + a.g * 0.3);
	vec3 warm = c * vec3(1.10, 1.02, 0.86);
	vec3 cool = c * vec3(0.84, 0.98, 1.08);
	c = mix(warm, cool, big);
	c = mix(c, c * vec3(1.07, 1.05, 1.02) + vec3(0.05, 0.045, 0.03), mid * 0.8); // where the water pushed the paint away
	return c;
}

void fragment() {
	bool inside = at.x > 0.0 && at.y > 0.0 && at.x < tiles && at.y < tiles;
	float r = inside ? texture(roads, at / tiles).r : 0.0;
	float steep = 1.0 - normalize(facing).y;
	vec3 c = COLOR.rgb;
	if (wet) {
		vec4 t = fine ? texture(wash, at * 0.21) : vec4(0.5);
		vec4 ragged = texture(wash, at * 0.09 + 0.5);
		c = meet(c, steep);
		// roads soak into the grass
		c = mix(c, vec3(0.66, 0.54, 0.40), smoothstep(0.18, 0.80, r + (ragged.r - 0.5) * 0.45) * 0.80);
		// damp sand along the water
		float bank = 1.0 - smoothstep(0.0, 0.50, up - water + (ragged.g - 0.5) * 0.35);
		c = mix(c, vec3(0.72, 0.64, 0.49), bank * 0.75);
		float thick = mix(0.86, 1.22, smoothstep(0.15, 0.85, ragged.r * 0.6 + t.r * 0.4)) + t.b * 0.05 + (t.a - 0.5) * 0.13;
		if (steep > 0.12) { // brush strokes run down the slopes
			vec4 s = texture(wash, vec2(dot(at, vec2(0.8, 0.6)) * 0.16, up * 0.10));
			thick += (s.r - 0.45) * 0.55 * smoothstep(0.12, 0.40, steep);
		}
		ALBEDO = PAPER * pow(clamp(c / PAPER, 0.03, 1.0), vec3(thick));
	} else {
		c = mix(c, vec3(0.55, 0.48, 0.38), smoothstep(0.35, 0.6, r));
		ALBEDO = pow(c, vec3(1.6)); // palette is written in screen colours
	}
	{ // the year, rain and snow
		vec4 y = season_of(0.5);
		vec4 g = texture(wash, at * 0.075);
		float green = smoothstep(0.0, 0.10, ALBEDO.g - max(ALBEDO.r, ALBEDO.b) + 0.05); // only what grows changes
		vec3 tone = vec3(1.0) * y.x + vec3(1.0, 0.98, 0.90) * y.y + mix(vec3(1.02, 0.93, 0.84), vec3(1.10, 0.86, 0.72), g.g) * y.z + vec3(0.96, 0.95, 0.98) * y.w;
		ALBEDO *= mix(vec3(1.0), tone, green);
		ALBEDO = soak(ALBEDO);
		float worn = inside ? r * 0.55 : 0.0; // paths show through the snow
		ALBEDO = snow_on(ALBEDO, normalize(facing).y - worn, g.r * 0.55 + g.g * 0.45);
	}
	if (grid > 0.0 && inside) {
		vec2 g = abs(fract(at - 0.5) - 0.5) / max(fwidth(at), vec2(0.0001));
		ALBEDO = mix(ALBEDO, vec3(0.95, 0.88, 0.62), (1.0 - clamp(min(g.x, g.y) - 0.4, 0.0, 1.0)) * 0.45 * grid);
	}
	ROUGHNESS = 1.0;
}
