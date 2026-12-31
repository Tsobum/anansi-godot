// Sails and water wheels turn in the vertex shader: no nodes, no extra draw calls, no extra meshes. UV2.y = 20 and up says which one a
// corner belongs to (`turning` in tools/building_kit); its middle is in tiles, from the middle of the plot. Whole turns an hour, because TIME
// starts again after an hour.
// 25 and up: the airship. 25 is the screw behind it, 26 to 29 those that carry it, 31 and 32 its wings; 30 is the ship itself, which only
// sails. Its paint stays with it (`own_paint`), or the wash would slide over it as it flies.
const float TURNING = 19.5;
bool own_paint(float which) { return which > 24.5; }
vec3 turn_middle(float which) {
	if (own_paint(which)) {
		return which < 25.5 ? vec3(-1.025, -0.11875, 0.0) : which < 26.5 ? vec3(-0.4, -0.5, -0.2125) : which < 27.5 ? vec3(-0.4, -0.5, 0.2125) : which < 28.5 ? vec3(0.325, -0.5, -0.2125)
			: which < 29.5 ? vec3(0.325, -0.5, 0.2125) : vec3(0.0, 0.08, which < 31.5 ? -0.25 : 0.25);
	}
	return which < 20.5 ? vec3(0.27716, 1.3125, 0.27716) : which < 21.5 ? vec3(-0.29139, 2.1125, 0.50861) : which < 22.5 ? vec3(0.0, 0.4375, 0.0) : which < 23.5 ? vec3(0.0, 0.4875, -0.275) : vec3(0.0); // 24: rings and crystals that float round the middle of the plot
}
mat3 turn_by(float which, float time, vec2 place) {
	bool wheel = which > 21.5;
	bool ring = which > 23.5;
	vec3 k = ring ? vec3(0.0, 1.0, 0.0) : wheel ? vec3(1.0, 0.0, 0.0) : vec3(0.70711, 0.0, 0.70711);
	if (own_paint(which)) {
		k = which < 25.5 || which > 29.5 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
	}
	float a = which > 30.5 ? 0.13 * sin(TAU * time * 0.3) * (which < 31.5 ? 1.0 : -1.0) : which > 29.5 ? 0.0 : own_paint(which) ? TAU * fract(time * (which < 25.5 ? 1.5 : mod(which, 2.0) < 0.5 ? 1.2 : -1.2))
		: TAU * (time * (ring ? 90.0 : wheel ? 260.0 : 240.0) / 3600.0 + fract(dot(place, vec2(0.37, 0.61))));
	float c = cos(a);
	float s = sin(a);
	vec3 q = k * (1.0 - c);
	return mat3(vec3(c, 0.0, 0.0) + q * k.x + s * vec3(0.0, k.z, -k.y), vec3(0.0, c, 0.0) + q * k.y + s * vec3(-k.z, 0.0, k.x), vec3(0.0, 0.0, c) + q * k.z + s * vec3(k.y, -k.x, 0.0));
}
