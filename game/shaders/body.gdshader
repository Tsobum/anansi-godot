shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
// Heroes and raiders in the game: one draw call for all who look the same. CUSTOM3: dye and its strength. UV2: sheet (-1: the one for headgear), and how light a dyed piece is on average, else its baked shade.
#include "res://game/shaders/skinned.gdshaderinc"
uniform sampler2DArray paint : filter_linear_mipmap, repeat_disable;
uniform sampler2DArray gear : filter_linear_mipmap, repeat_disable;
uniform float daylight = 0.86; // the sheets are painted for a softer light than the sun over the town: whites come down, darks go up
uniform vec3 recolour = vec3(0.0, 1.0, 1.0); // for a boss who is another one in other colours: turn of the hue (1 = all the way round), how colourful, how light
varying flat float tint;
varying flat vec2 piece;
varying flat vec4 dye;

void vertex() {
	vec4 a, b, c;
	bend(INSTANCE_CUSTOM, CUSTOM0, CUSTOM1, a, b, c);
	vec4 p = vec4(VERTEX, 1.0);
	VERTEX = vec3(dot(a, p), dot(b, p), dot(c, p));
	NORMAL = normalize(vec3(dot(a.xyz, NORMAL), dot(b.xyz, NORMAL), dot(c.xyz, NORMAL)));
	tint = INSTANCE_CUSTOM.w;
	piece = UV2;
	dye = CUSTOM3;
}

vec3 recoloured(vec3 c) {
	vec4 p = mix(vec4(c.bg, -1.0, 2.0 / 3.0), vec4(c.gb, 0.0, -1.0 / 3.0), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	vec3 h = vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-5)) + recolour.x, min(d / (q.x + 1e-5) * recolour.y, 1.0), min(q.x * recolour.z, 1.0));
	return h.z * mix(vec3(1.0), clamp(abs(fract(h.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0), h.y);
}

void fragment() {
	vec4 c = piece.x < -0.5 ? texture(gear, vec3(UV, 0.0)) : texture(paint, vec3(UV, floor(piece.x + 0.5)));
	if (c.a < 0.5) { discard; }
	if (recolour.x != 0.0) { c.rgb = recoloured(c.rgb); }
	float light = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	if (dye.a > 0.01) { c.rgb = mix(c.rgb, min(dye.rgb * light / max(piece.y, 0.05), vec3(1.0)), dye.a); }
	else { c.rgb *= mix(vec3(0.62, 0.66, 0.84), vec3(1.0), min(piece.y, 1.0)); }
	if (!FRONT_FACING) { c.rgb *= vec3(0.55, 0.56, 0.66); }
	// 1 = enraged red, 2 = on our side (blue), 3 = avatar gold, -1 = fallen, grey
	vec3 glow = tint > 2.5 ? vec3(1.0, 0.82, 0.35) : tint > 1.5 ? vec3(0.35, 0.65, 1.0) : vec3(0.95, 0.12, 0.08);
	c.rgb = tint < 0.0 ? vec3(light) * 0.6 : mix(c.rgb, glow * (0.4 + c.r), min(tint, 1.0) * (tint > 1.5 ? 0.35 : 0.5));
	c.rgb = pow(c.rgb, vec3(0.78)) * daylight;
	ALBEDO = OUTPUT_IS_SRGB ? c.rgb : pow(c.rgb, vec3(2.2));
	ROUGHNESS = 1.0;
}
