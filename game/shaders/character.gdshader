shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
// A 3D character part. Its movement is read from a small picture (tools/characters/moves.gd), so no skeleton is worked out.
#include "res://game/shaders/wash.gdshaderinc"
uniform sampler2D moves : filter_nearest, repeat_disable;
uniform sampler2D face : filter_linear_mipmap, repeat_disable;
uniform vec3 colours[10]; // skin, hair, cloth, trim, leather, steel, gold, wood, gem, string
uniform vec3 moment = vec3(0.0); // the two lines of the picture to blend and how much of the second
uniform float glow = 0.0; // rare weapons
varying vec3 still; // the corner before it moves: the washes stick to the figure
varying vec3 side;
varying flat int kind;

mat4 bone(int b, int line) {
	b *= 3;
	return transpose(mat4(texelFetch(moves, ivec2(b, line), 0), texelFetch(moves, ivec2(b + 1, line), 0), texelFetch(moves, ivec2(b + 2, line), 0), vec4(0.0, 0.0, 0.0, 1.0)));
}

void vertex() {
	int both = int(UV2.x + 0.5);
	int a = both % 16;
	int b = both / 16;
	int p = int(moment.x + 0.5);
	int q = int(moment.y + 0.5);
	mat4 m = bone(a, p) * (1.0 - moment.z) + bone(a, q) * moment.z;
	if (UV2.y > 0.0) {
		m = m * (1.0 - UV2.y) + (bone(b, p) * (1.0 - moment.z) + bone(b, q) * moment.z) * UV2.y;
	}
	still = VERTEX * 2.0;
	side = NORMAL;
	kind = int(COLOR.a * 16.0);
	VERTEX = (m * vec4(VERTEX, 1.0)).xyz;
	NORMAL = normalize(mat3(m) * NORMAL);
}

void fragment() {
	vec3 c = colours[kind];
	if (kind == 0 && UV.x >= 0.0) {
		vec4 f = texture(face, UV);
		vec3 ink = mix(f.rgb, colours[1] * 0.6, smoothstep(0.05, 0.4, min(f.r, f.b) - f.g)); // brows are pure pink in the picture
		c = mix(c, ink, f.a);
	}
	c *= mix(vec3(0.80, 0.80, 0.90), vec3(1.0), clamp(COLOR.r, 0.0, 1.0)) * COLOR.r; // shade leans to blue
	if (wet) { c = mix(c, lay_wash(c, still, side, 1.0), 0.45); }
	c += colours[kind] * glow * float(kind == 5 || kind == 8);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.0)), vec3(2.2));
	ROUGHNESS = 1.0;
}
