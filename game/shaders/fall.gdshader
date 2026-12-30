shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Rain or snow: one mesh of small strips in a box around the view. Their places belong to the world, so they don't slide with the camera.
// COLOR.rgb = where in the box, UV = corner of the strip, UV2.x = a random number.
uniform vec3 middle;
uniform float box = 30.0;
uniform float amount = 1.0; // share of the strips that fall
uniform float snow = 0.0; // 0 rain, 1 snow
uniform vec3 tint : source_color = vec3(0.86, 0.91, 0.96);
varying float show;

void vertex() {
	float r = UV2.x;
	float speed = mix(0.95 + r * 0.35, 0.055 + r * 0.035, snow);
	vec3 p = COLOR.rgb;
	p.y -= TIME * speed;
	vec3 slant = mix(vec3(0.10, 0.0, 0.04), vec3(0.0), snow);
	p.xz += slant.xz * -p.y + snow * 0.012 * vec2(sin(TIME * (0.7 + r) + r * 40.0), cos(TIME * (0.6 + r) + r * 70.0));
	vec3 at = middle + (fract(p - middle / box) - 0.5) * box;
	vec3 to_eye = normalize(CAMERA_POSITION_WORLD - at);
	vec3 along = normalize(mix(vec3(slant.x, -1.0, slant.z), vec3(0.0, -1.0, 0.0), snow));
	vec3 side = normalize(cross(along, to_eye));
	float far = distance(CAMERA_POSITION_WORLD, at);
	float wide = far * mix(0.0016, 0.0036 * (0.6 + r), snow);
	float high = mix(far * 0.042 * (0.6 + r * 0.7), wide * 2.0, snow);
	if (snow > 0.5) { along = normalize(cross(side, to_eye)); }
	VERTEX = at + side * (UV.x - 0.5) * wide * 2.0 + along * (UV.y - 0.5) * high;
	show = r < amount ? 1.0 : 0.0;
	if (show < 0.5) { VERTEX = vec3(0.0, -500.0, 0.0); }
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float soft = snow > 0.5 ? smoothstep(1.0, 0.35, length(q)) : (1.0 - abs(q.y)) * (1.0 - q.x * q.x);
	ALBEDO = tint;
	ALPHA = soft * mix(0.62, 0.90, snow);
}
