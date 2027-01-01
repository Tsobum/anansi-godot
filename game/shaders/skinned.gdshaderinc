// A character drawn many times: every copy reads its own moment of a movement from one picture of bone places.
// INSTANCE_CUSTOM: x = row of the pose, y = row it comes from, z = how much of that is left, w = tint
uniform highp sampler2D poses : filter_nearest, repeat_disable;

void bones(int row, ivec4 at, vec4 share, inout vec4 a, inout vec4 b, inout vec4 c, float part) {
	for (int i = 0; i < 4; i++) {
		if (share[i] < 0.01) { continue; }
		int x = at[i] * 3;
		float k = share[i] * part;
		a += texelFetch(poses, ivec2(x, row), 0) * k;
		b += texelFetch(poses, ivec2(x + 1, row), 0) * k;
		c += texelFetch(poses, ivec2(x + 2, row), 0) * k;
	}
}

void bend(vec4 custom, vec4 which, vec4 share, out vec4 a, out vec4 b, out vec4 c) {
	a = vec4(0.0); b = vec4(0.0); c = vec4(0.0);
	ivec4 at = ivec4(which * 255.0 + 0.5);
	if (custom.z > 0.02) { bones(int(custom.y + 0.5), at, share, a, b, c, custom.z); }
	bones(int(custom.x + 0.5), at, share, a, b, c, custom.z > 0.02 ? 1.0 - custom.z : 1.0);
}
