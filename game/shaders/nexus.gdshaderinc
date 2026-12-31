// The elemental nexus line (layer 50): lightning, flames, the eye, runes and carved lines shine by themselves, by day too.
// x, y, z: what shines; w: 1 where nothing may dull it (snow, rain).
vec4 nexus_glow(vec2 uv, vec3 t) {
	vec2 p = uv * 512.0;
	float blue = smoothstep(0.05, 0.16, t.b - t.r) * smoothstep(0.48, 0.70, t.g);
	if (p.y < 208.0) {
		if (p.x < 240.0) { return vec4(vec3(0.25, 0.90, 1.0) * blue, 0.0); }
		if (p.x < 328.0) { return vec4(t * smoothstep(0.30, 0.75, max(t.r, max(t.g, t.b))), 1.0); }
		return vec4(0.0);
	}
	if (p.y < 368.0) {
		if (p.x > 184.0 && p.x < 248.0 && p.y < 272.0) { return vec4(t * 1.2 * smoothstep(0.10, 0.30, t.b - t.r), 0.0); }
		if (p.x > 184.0 && p.x < 248.0) { return vec4(vec3(1.0, 0.68, 0.30) * smoothstep(0.62, 0.86, t.r) * smoothstep(0.20, 0.40, t.r - t.b), 0.0); }
		if (p.x > 248.0 && p.x < 376.0 && p.y > 232.0) { return vec4(p.y < 256.0 ? vec3(1.0, 0.78, 0.34) * smoothstep(0.62, 0.80, t.g) : vec3(0.30, 0.92, 1.0) * smoothstep(0.42, 0.70, t.g), 0.0); }
		if (p.x > 376.0 && p.y > 208.0 && (p.x > 472.0 || p.y > 304.0)) { return vec4(vec3(0.25, 0.90, 1.0) * blue, 0.0); }
		return vec4(0.0);
	}
	if (p.x > 120.0 && p.x < 272.0 && p.y < 448.0) { return vec4(t, 1.0); }
	if (p.x > 272.0 && p.x < 400.0 && p.y < 432.0) { return vec4(t * vec3(1.0, 0.85, 0.6), 1.0); }
	return vec4(0.0);
}
