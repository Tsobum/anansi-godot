shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Soft ink line around near models: the same shape, a little larger and a little farther away. CUSTOM0 = which way a corner points.
varying float dry;

void vertex() {
	if (UV2.y > 0.5) { // terraced models, as in art_opaque.gdshader
		float s = (UV2.y > 8.0 ? UV2.y - 8.0 : UV2.y) - 1.0;
		vec4 h = INSTANCE_CUSTOM;
		VERTEX.y += mix(mix(mix(h.x, h.y, clamp(s, 0.0, 1.0)), h.z, clamp(s - 1.0, 0.0, 1.0)), h.w, clamp(s - 2.0, 0.0, 1.0));
	}
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(mat3(MODELVIEW_MATRIX) * CUSTOM0.xyz + vec3(0.0, 0.0, 0.0001));
	dry = 0.5 + 0.5 * sin(dot(w, vec3(9.1, 7.3, 11.7))); // the pen presses unevenly
	v.xy += n.xy * -v.z * mix(0.0004, 0.0013, dry);
	v *= 1.0 + 0.14 / length(v); // only outlines: lines between close parts stay hidden
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
}

void fragment() { ALBEDO = mix(vec3(0.40, 0.31, 0.26), vec3(0.22, 0.15, 0.12), dry); }
