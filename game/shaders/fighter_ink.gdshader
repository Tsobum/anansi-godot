shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Dark outline of a figure (fighter.gdshader): the same shape a little larger and a little farther away. CUSTOM0 = which way a corner points.
uniform sampler2D moves : filter_nearest, repeat_disable;
uniform float lean = 0.7;
uniform float width = 0.011; // share of the figure's height; never thinner than a pixel or so on the screen

mat4 bone(int b, int line) {
	vec4 x = texelFetch(moves, ivec2(b, line), 0);
	vec4 y = texelFetch(moves, ivec2(b + 1, line), 0);
	vec4 z = texelFetch(moves, ivec2(b + 2, line), 0);
	return transpose(mat4(x, y, z, vec4(0.0, 0.0, 0.0, 1.0)));
}

void vertex() {
	int b = int(UV2.x + 0.5) * 3;
	mat4 m = bone(b, int(INSTANCE_CUSTOM.x + 0.5)) * (1.0 - INSTANCE_CUSTOM.z) + bone(b, int(INSTANCE_CUSTOM.y + 0.5)) * INSTANCE_CUSTOM.z;
	mat3 turn = mat3(MODEL_MATRIX);
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), MAIN_CAM_INV_VIEW_MATRIX[1].xyz, lean));
	vec3 v = (m * vec4(VERTEX, 1.0)).xyz;
	v = vec3(v.x, 0.0, v.z) + transpose(turn) * up / length(turn[0]) * v.y;
	vec3 n = normalize(mat3(MODELVIEW_MATRIX) * mat3(m) * CUSTOM0.xyz + vec3(0.0, 0.0, 0.0001));
	vec3 e = (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz;
	e.xy += n.xy * max(width * length(turn[0]), -e.z * 0.0011);
	e *= 1.0 + 0.05 / length(e); // only outlines: lines between close parts stay hidden
	POSITION = PROJECTION_MATRIX * vec4(e, 1.0);
}

void fragment() { ALBEDO = vec3(0.13, 0.08, 0.09); }
