shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
// A 3D figure in a crowd. Its movement is read from a small picture (tools/figures/moves.gd), so no skeleton is worked out.
// INSTANCE_CUSTOM: x, y = the two lines of the picture to blend, z = how much of the second, w = tint as in figure.gdshader
#include "res://game/shaders/wash.gdshaderinc"
uniform sampler2D moves : filter_nearest, repeat_disable;
uniform sampler2D paint : filter_linear_mipmap;
uniform float lean = 0.7;
varying flat float tint;
varying vec3 still; // the corner before it moves: the washes stick to the figure
varying vec3 side;

mat4 bone(int b, int line) {
	vec4 x = texelFetch(moves, ivec2(b, line), 0);
	vec4 y = texelFetch(moves, ivec2(b + 1, line), 0);
	vec4 z = texelFetch(moves, ivec2(b + 2, line), 0);
	return transpose(mat4(x, y, z, vec4(0.0, 0.0, 0.0, 1.0)));
}

void vertex() {
	int b = int(UV2.x + 0.5) * 3;
	mat4 m = bone(b, int(INSTANCE_CUSTOM.x + 0.5));
	mat4 n = bone(b, int(INSTANCE_CUSTOM.y + 0.5));
	m = m * (1.0 - INSTANCE_CUSTOM.z) + n * INSTANCE_CUSTOM.z;
	still = VERTEX + fract(MODEL_MATRIX[3].y * 0.01);
	side = NORMAL;
	// Leans back a little towards the camera, as the sprites do: from high up one would see only hair
	mat3 turn = mat3(MODEL_MATRIX);
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), MAIN_CAM_INV_VIEW_MATRIX[1].xyz, lean));
	vec3 v = (m * vec4(VERTEX, 1.0)).xyz;
	VERTEX = vec3(v.x, 0.0, v.z) + transpose(turn) * up / length(turn[0]) * v.y;
	NORMAL = normalize(mat3(m) * NORMAL);
	tint = INSTANCE_CUSTOM.w;
}

void fragment() {
	vec3 c = texture(paint, UV).rgb * COLOR.rgb;
	if (wet) { c = mix(c, lay_wash(c, still, side, 1.1), 0.55); }
	vec3 glow = tint > 2.5 ? vec3(1.0, 0.82, 0.35) : tint > 1.5 ? vec3(0.35, 0.65, 1.0) : vec3(0.95, 0.12, 0.08);
	c = tint < 0.0 ? vec3(dot(c, vec3(0.3, 0.59, 0.11))) * 0.55 : mix(c, glow * (0.4 + c.r), min(tint, 1.0) * (tint > 1.5 ? 0.45 : 0.7));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
	ROUGHNESS = 1.0;
}
