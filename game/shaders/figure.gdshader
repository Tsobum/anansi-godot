shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Pixel-art figure standing in the 3D world: turns to the camera, lit by sun and moon.
// INSTANCE_CUSTOM: x,y = atlas cell (uv), z = 1 mirrored, w = tint (see below)
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 cell_uv;
uniform vec2 size;   // world size of a cell
uniform float foot;  // feet, share of the cell from the top
uniform vec2 atlas_px;
varying flat float tint;

void vertex() {
	vec2 q = UV;
	vec3 right = normalize(INV_VIEW_MATRIX[0].xyz);
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.55));
	VERTEX = right * (q.x - 0.5) * size.x + up * (foot - q.y) * size.y;
	NORMAL = normalize(vec3(0.0, 1.0, 0.0) + INV_VIEW_MATRIX[2].xyz * 0.6);
	if (INSTANCE_CUSTOM.z > 0.5) { q.x = 1.0 - q.x; }
	UV = INSTANCE_CUSTOM.xy + q * cell_uv;
	tint = INSTANCE_CUSTOM.w;
}

void fragment() {
	// crisp pixels close up, smooth when small
	vec2 p = UV * atlas_px;
	vec2 w = max(fwidth(p), vec2(0.0001));
	vec2 f = fract(p);
	vec2 snapped = floor(p) + clamp(f / w, 0.0, 0.5) + clamp((f - 1.0) / w + 0.5, 0.0, 0.5);
	vec4 c = textureGrad(atlas, snapped / atlas_px, dFdx(UV), dFdy(UV));
	if (c.a < 0.5) { discard; }
	// 1 = enraged red, 2 = on our side (blue), 3 = avatar gold, -1 = fallen, grey
	vec3 glow = tint > 2.5 ? vec3(1.0, 0.82, 0.35) : tint > 1.5 ? vec3(0.35, 0.65, 1.0) : vec3(0.95, 0.12, 0.08);
	ALBEDO = tint < 0.0 ? vec3(dot(c.rgb, vec3(0.3, 0.59, 0.11))) * 0.55 : mix(c.rgb, glow * (0.4 + c.r), min(tint, 1.0) * (tint > 1.5 ? 0.45 : 0.7));
	ROUGHNESS = 1.0;
}
