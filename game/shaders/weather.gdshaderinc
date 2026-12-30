// Season, snow, rain and night for everything in the world. Set by game/weather.gd, the same for all shaders.
global uniform vec3 world_season; // from, to (0 spring .. 3 winter), how far the change is
global uniform float world_snow; // 0 bare .. 1 deep winter
global uniform float world_soaked; // 0 dry .. 1 rain has soaked everything
global uniform float world_night; // 0 day .. 1 night

float hash_at(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

// Weight of spring, summer, autumn, winter. who (0..1) lets one tree turn before another.
vec4 season_of(float who) {
	float t = smoothstep(0.0, 1.0, clamp(world_season.z * 1.7 - who * 0.7, 0.0, 1.0));
	vec4 n = vec4(0.0, 1.0, 2.0, 3.0);
	return mix(vec4(lessThan(abs(n - world_season.x), vec4(0.5))), vec4(lessThan(abs(n - world_season.y), vec4(0.5))), t);
}

// Leaves through the year. kind: 1 leafy, 2 pine, 3 maple, 4 blossom. c: the painted colour (maples painted red, blossoms pink).
vec3 leaf_colour(vec3 c, float kind, float who, vec3 at) {
	vec4 s = season_of(who);
	float l = dot(c, vec3(0.35, 0.50, 0.15));
	vec3 fresh = mix(vec3(0.24, 0.38, 0.13), vec3(0.76, 0.86, 0.46), clamp(l * 1.25, 0.0, 1.0));
	vec3 deep = mix(vec3(0.13, 0.27, 0.13), vec3(0.58, 0.72, 0.36), clamp(l * 1.2, 0.0, 1.0));
	vec3 gold = mix(vec3(0.42, 0.20, 0.08), mix(vec3(0.95, 0.76, 0.34), vec3(0.92, 0.55, 0.28), who), clamp(l * 1.25, 0.0, 1.0));
	vec3 dry = mix(vec3(0.26, 0.21, 0.18), vec3(0.62, 0.56, 0.48), clamp(l * 1.2, 0.0, 1.0));
	if (kind < 1.5) { return (c * vec3(1.02, 1.06, 0.92)) * s.x + mix(c, deep, 0.45) * s.y + mix(c, gold, 0.80) * s.z + mix(c, dry, 0.72) * s.w; }
	if (kind < 2.5) { return c * mix(vec3(1.0), vec3(0.88, 0.94, 1.0), s.w) * mix(vec3(1.0), vec3(1.08, 1.12, 0.96), s.x); }
	if (kind < 3.5) { return fresh * s.x + deep * s.y + c * s.z + dry * s.w; }
	return c * s.x + mix(deep, c, 0.12) * s.y + mix(gold, c, 0.15) * s.z + dry * s.w;
}

// Share of the leaves that a broadleaf tree has lost.
float bare(float kind, float who) { return abs(kind - 2.0) < 0.5 ? 0.0 : season_of(who).w * 0.62; }

// Snow lies on what faces up. grain: a soft noise 0..1.
vec3 snow_on(vec3 c, float up, float grain) {
	float lies = smoothstep(0.30, 0.72, up + (grain - 0.5) * 0.45 - (1.0 - world_snow) * 0.9) * step(0.01, world_snow);
	return mix(c, mix(vec3(0.68, 0.75, 0.86), vec3(0.86, 0.89, 0.93), smoothstep(0.25, 0.75, grain)), lies * 0.92);
}

vec3 soak(vec3 c) { return c * mix(vec3(1.0), vec3(0.80, 0.84, 0.88), world_soaked); }

// Crystals, wells and marks (top quarter of layer 32, and the blue lines in its stone circle) shine by themselves: softly by day, strongly at night, and they breathe slowly.
float magic(vec2 at) { return (0.20 + 0.70 * world_night) * (0.86 + 0.14 * sin(TIME * 1.1 + at.x * 5.0 + at.y * 3.0)); }
