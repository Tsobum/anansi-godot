shader_type spatial;
render_mode specular_disabled;
// Vertex colour alpha: 1 = takes the instance tint (roof, trim), 0.5 = window (glows at night), 0 = as is
#include "res://game/shaders/wash.gdshaderinc"
#include "res://game/shaders/weather.gdshaderinc"
varying vec3 world;
varying vec3 facing;
uniform float night = 0.0;
varying flat vec3 tint;

void vertex() {
	tint = INSTANCE_CUSTOM.rgb;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	bool window = COLOR.a > 0.25 && COLOR.a < 0.75;
	vec3 c = COLOR.a >= 0.75 ? COLOR.rgb * tint : COLOR.rgb;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 0.70);
	ALBEDO = pow(c, vec3(1.6)); // palette is written in screen colours
	if (wet && !window) { ALBEDO = lay_wash(pow(c, vec3(1.25)), world, facing, 0.55); }
	{
		vec4 g = texture(wash, world.xz * 0.45 + world.y * 0.3);
		if (!window) { ALBEDO = snow_on(soak(ALBEDO), normalize(facing).y, g.r * 0.6 + g.g * 0.4); }
	}
	bool crystal = max(COLOR.r, max(COLOR.g, COLOR.b)) > 0.6; // bright ones are gems and embers, dark ones are window panes
	if (window) { EMISSION = crystal ? ALBEDO * (0.45 + night) : vec3(1.0, 0.62, 0.22) * night * 1.6; }
	ROUGHNESS = 1.0;
}
