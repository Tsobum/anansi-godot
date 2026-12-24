shader_type spatial;
render_mode specular_disabled;
uniform sampler2D roads : filter_linear, repeat_disable;
uniform float tiles = 100.0;
varying vec2 at;

void vertex() { at = VERTEX.xz; }

void fragment() {
	float r = smoothstep(0.35, 0.6, texture(roads, at / tiles).r);
	ALBEDO = pow(mix(COLOR.rgb, vec3(0.47, 0.37, 0.25), r), vec3(1.6)); // palette is written in screen colours
	ROUGHNESS = 1.0;
}
