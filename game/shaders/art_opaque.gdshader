shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// One material for every building: UV2.x picks the surface, COLOR.rgb tints it, COLOR.a is baked corner shading.
#include "res://game/shaders/wash.gdshaderinc"
#include "res://game/shaders/weather.gdshaderinc"
#include "res://game/shaders/turning.gdshaderinc"
#include "res://game/shaders/nexus.gdshaderinc"
varying vec3 world;
varying flat float who; // a number of its own for each copy
varying flat float leaf; // kind of tree whose leaf this is; 0 = no leaf
varying vec3 facing;
uniform sampler2DArray surfaces : filter_linear_mipmap, repeat_enable;
// Terraced models: UV2.y = 1 to 4 says which step a corner belongs to (2.5 = halfway from 2 to 3); INSTANCE_CUSTOM holds the
// height of each step on this plot. +8 = a wall that grows with the slope: its picture repeats instead of stretching.
void vertex() {
	if (UV2.y > 0.5 && UV2.y < TURNING) {
		bool grows = UV2.y > 8.0;
		float s = (grows ? UV2.y - 8.0 : UV2.y) - 1.0;
		vec4 h = INSTANCE_CUSTOM;
		float lift = mix(mix(mix(h.x, h.y, clamp(s, 0.0, 1.0)), h.z, clamp(s - 1.0, 0.0, 1.0)), h.w, clamp(s - 2.0, 0.0, 1.0));
		VERTEX.y += lift;
		if (grows) { UV.y -= lift * 4.0; }
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (own_paint(UV2.y)) { world = VERTEX + vec3(7.0, 3.0, 5.0); }
	facing = mat3(MODEL_MATRIX) * NORMAL;
	who = hash_at(floor(MODEL_MATRIX[3].xz * 10.0));
	leaf = UV2.y < -0.5 ? -UV2.y : 0.0;
	if (UV2.y > TURNING) { // after `world` and `facing`, so that paint and snow turn along
		mat3 r = turn_by(UV2.y, TIME, MODEL_MATRIX[3].xz);
		vec3 m = turn_middle(UV2.y);
		VERTEX = r * (VERTEX - m) + m;
		NORMAL = r * NORMAL;
	}
}
// Fire, and windows with people at home, shine at night.
vec3 lit(vec3 tint, float layer, vec2 uv) {
	if (layer < 0.5) {
		bool fire = tint.r > 0.90 && tint.g > 0.50 && tint.b < 0.50 && tint.r - tint.b > 0.45;
		return fire ? tint * 1.1 : vec3(0.0);
	}
	if (layer == 47.0 && ((uv.x > 0.766 && uv.x < 0.797 && uv.y > 0.02 && uv.y < 0.106) || (uv.x > 0.842 && uv.x < 0.892 && uv.y > 0.03 && uv.y < 0.166) || (uv.x > 0.03 && uv.x < 0.128 && uv.y > 0.3 && uv.y < 0.54)
		|| (uv.y > 0.63 && uv.y < 0.895 && ((uv.x > 0.397 && uv.x < 0.447) || (uv.x > 0.490 && uv.x < 0.541))))) { // the memorial hall and the reliquary: coloured glass with lamps behind it
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		float top = max(f.r, max(f.g, f.b));
		return (f * 1.5 + vec3(0.12, 0.07, 0.01)) * smoothstep(0.10, 0.24, top - min(f.r, min(f.g, f.b))) * smoothstep(0.20, 0.36, top);
	}
	if (layer == 51.0 && ((uv.x > 0.723 && uv.x < 0.871 && uv.y > 0.05 && uv.y < 0.165) || (uv.x > 0.6875 && uv.x < 0.875 && uv.y > 0.52 && uv.y < 0.70) || (uv.x > 0.22 && uv.x < 0.406 && uv.y > 0.82))) { // the assassins: warm windows
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return vec3(1.0, 0.68, 0.30) * smoothstep(0.55, 0.80, f.r) * smoothstep(0.16, 0.34, f.r - f.b);
	}
	if (layer == 52.0 && ((uv.x > 0.27 && uv.x < 0.45 && uv.y > 0.44 && uv.y < 0.515) || (uv.x > 0.80 && uv.x < 0.90 && uv.y > 0.265 && uv.y < 0.36))) { // the airship's cabin
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return vec3(1.0, 0.66, 0.28) * smoothstep(0.60, 0.84, f.r) * smoothstep(0.14, 0.32, f.r - f.b);
	}
	if (layer == 49.0) { // the astrologers: star glass and gold lattice in the domes, coloured windows, a glasshouse
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		float top = max(f.r, max(f.g, f.b));
		if (uv.x < 0.125 && uv.y < 0.25) {
			if (uv.y < 0.092) {
				return vec3(1.0, 0.70, 0.30) * smoothstep(0.50, 0.82, f.r) * smoothstep(0.16, 0.34, f.r - f.b);
			}
			return (f * 0.7 + vec3(0.02, 0.06, 0.16)) * smoothstep(0.0, 0.08, f.b - f.r) + vec3(0.9, 0.95, 1.0) * smoothstep(0.56, 0.74, f.b) * smoothstep(0.16, 0.04, abs(f.r - f.b));
		}
		bool gold = (uv.x > 0.25 && uv.x < 0.375 && uv.y < 0.25) || (uv.x > 0.222 && uv.x < 0.328 && uv.y > 0.512 && uv.y < 0.6875);
		if (gold) {
			return vec3(1.0, 0.68, 0.30) * smoothstep(0.58, 0.84, f.r) * smoothstep(0.14, 0.30, f.r - f.b);
		}
		bool glass = uv.y > 0.05 && uv.y < 0.232 && ((uv.x > 0.532 && uv.x < 0.565) || (uv.x > 0.618 && uv.x < 0.71) || (uv.x > 0.752 && uv.x < 0.806));
		glass = glass || (uv.x > 0.946 && uv.x < 0.992 && uv.y > 0.008 && uv.y < 0.054) || (uv.x > 0.957 && uv.x < 0.983 && uv.y > 0.155 && uv.y < 0.232);
		return glass ? (f * 1.5 + vec3(0.06, 0.05, 0.04)) * smoothstep(0.10, 0.24, top - min(f.r, min(f.g, f.b))) * smoothstep(0.20, 0.36, top) : vec3(0.0);
	}
	if (layer == 48.0) { // the cathedral: a lit gallery, blue glass
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		if (uv.x < 0.125 && uv.y > 0.48 && uv.y < 0.5625) {
			return vec3(1.0, 0.68, 0.30) * smoothstep(0.52, 0.74, f.r) * smoothstep(0.34, 0.50, f.r - f.b);
		}
		if ((uv.x > 0.404 && uv.x < 0.471 && uv.y > 0.76 && uv.y < 0.94) || (uv.x > 0.52 && uv.x < 0.578 && uv.y > 0.728 && uv.y < 0.89)) {
			return (f * 1.2 + vec3(0.10, 0.24, 0.52) * f.g * 3.0) * smoothstep(0.17, 0.09, f.r - f.b) * smoothstep(0.12, 0.26, f.g);
		}
		return vec3(0.0);
	}
	if (layer == 46.0) { // the casino: lamplight in its windows, and a room of coloured glass
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		if (uv.x > 0.625 && uv.y < 0.125) {
			float top = max(f.r, max(f.g, f.b));
			return f * smoothstep(0.24, 0.40, top - min(f.r, min(f.g, f.b))) * smoothstep(0.46, 0.62, top) * 1.15;
		}
		return vec3(1.0, 0.68, 0.30) * smoothstep(0.62, 0.80, f.r) * smoothstep(0.24, 0.40, f.r - f.b);
	}
	uv = fract(uv);
	bool pane = (layer == 12.0 && uv.x > 0.56 && uv.x < 0.94 && uv.y > 0.05 && uv.y < 0.44)
		|| (layer == 19.0 && ((uv.x > 0.76 && uv.x < 0.87 && uv.y > 0.05 && uv.y < 0.46) || (uv.x > 0.63 && uv.x < 0.72 && uv.y > 0.75 && uv.y < 0.84)))
		|| (layer == 22.0 && ((uv.x > 0.90 && uv.x < 0.98 && uv.y > 0.57 && uv.y < 0.67) || (uv.x > 0.75 && uv.x < 0.83 && uv.y > 0.88 && uv.y < 0.96)))
		|| (layer == 24.0 && uv.x < 0.075 && uv.y > 0.52 && uv.y < 0.64)
		|| (layer == 25.0 && ((uv.x > 0.12 && uv.x < 0.195 && uv.y > 0.065 && uv.y < 0.162) || (uv.x > 0.515 && uv.x < 0.737 && uv.y > 0.297 && uv.y < 0.41) || (uv.x > 0.778 && uv.x < 0.848 && uv.y > 0.308 && uv.y < 0.402) || (uv.x > 0.895 && uv.x < 0.98 && uv.y > 0.335 && uv.y < 0.42)))
		|| (layer == 41.0 && ((uv.x > 0.8125 && uv.y > 0.14 && uv.y < 0.216) || (uv.y > 0.551 && uv.y < 0.654 && ((uv.x > 0.041 && uv.x < 0.084) || (uv.x > 0.166 && uv.x < 0.209))) || (uv.x > 0.416 && uv.x < 0.521 && uv.y > 0.629 && uv.y < 0.746) || (uv.x > 0.951 && uv.x < 0.986 && uv.y > 0.526 && uv.y < 0.676)))
		|| (layer == 39.0 && uv.y > 0.523 && uv.y < 0.605 && ((uv.x > 0.027 && uv.x < 0.066) || (uv.x > 0.121 && uv.x < 0.160) || (uv.x > 0.209 && uv.x < 0.244)));
	if ((layer == 28.0 && uv.x > 0.04 && uv.x < 0.15 && uv.y > 0.41 && uv.y < 0.516) || (layer == 44.0 && uv.x > 0.772 && uv.x < 0.85 && uv.y > 0.70 && uv.y < 0.785)) { // the fire in ovens and forges
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return f * smoothstep(0.25, 0.5, f.r - f.b) * 1.1;
	}
	if ((layer == 33.0 && ((uv.y < 0.234 && uv.x < 0.74 && (uv.x < 0.62 || uv.y < 0.125)) || (uv.x > 0.75 && uv.x < 0.84 && uv.y > 0.5 && uv.y < 0.67)))
		|| layer == 28.0 && uv.y > 0.594 && uv.y < 0.79 && ((uv.x > 0.6 && uv.x < 0.652 && uv.y < 0.695) || (uv.x > 0.688 && uv.x < 0.876))) { // coloured glass
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return f * smoothstep(0.55, 0.78, max(f.r, max(f.g, f.b))) * 0.95;
	}
	if ((layer == 34.0 && uv.y < 0.312 && (uv.x < 0.25 || (uv.x > 0.469 && uv.x < 0.781 && uv.y < 0.172)))
		|| (layer == 35.0 && uv.y > 0.25 && ((uv.y < 0.44 && uv.x < 0.42) || (uv.y > 0.47 && uv.y < 0.656 && uv.x < 0.156)))
		|| (layer == 36.0 && uv.y < 0.875 && uv.x < 0.625)
		|| (layer == 37.0 && ((uv.y > 0.27 && uv.y < 0.375 && uv.x > 0.25 && uv.x < 0.625) || (uv.y > 0.578 && uv.y < 0.672 && uv.x > 0.3125 && uv.x < 0.5) || (uv.y > 0.77 && uv.y < 0.95 && uv.x > 0.1875 && uv.x < 0.375)))) { // lamplight in windows and in the open door
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return f * smoothstep(0.40, 0.56, max(f.r, max(f.g, f.b)) - min(f.r, min(f.g, f.b))) * smoothstep(0.62, 0.80, f.r);
	}
	if ((layer == 44.0 && uv.x > 0.885 && uv.x < 0.944 && uv.y > 0.845 && uv.y < 0.932) || (layer == 40.0 && ((uv.x > 0.537 && uv.x < 0.586 && uv.y > 0.539 && uv.y < 0.629) || (uv.x > 0.662 && uv.x < 0.729 && uv.y > 0.527 && uv.y < 0.613) || (uv.x > 0.477 && uv.x < 0.523 && uv.y > 0.734 && uv.y < 0.813) || (uv.x > 0.340 && uv.x < 0.410 && uv.y > 0.898 && uv.y < 0.973)))
		|| layer == 39.0 && ((uv.x > 0.668 && uv.x < 0.738 && uv.y > 0.531 && uv.y < 0.648) || (uv.x > 0.152 && uv.x < 0.223 && uv.y > 0.766 && uv.y < 0.902) || (uv.x > 0.404 && uv.x < 0.471 && uv.y > 0.777 && uv.y < 0.859))) { // leaded lights with lamps behind them
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return vec3(1.0, 0.68, 0.30) * smoothstep(0.42, 0.72, f.r) * smoothstep(0.18, 0.34, f.r - f.b);
	}
	if (layer == 42.0 && uv.x > 0.6875 && uv.y < 0.25) { // the jeweller's shop windows
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return (f * 0.6 + vec3(0.42, 0.26, 0.08)) * smoothstep(0.50, 0.74, f.r) * smoothstep(0.14, 0.30, f.r - f.b);
	}
	if (layer == 41.0 && ((uv.x < 0.8125 && uv.y < 0.3125) || (uv.x < 0.5 && uv.y < 0.5) || (uv.x > 0.8125 && uv.y < 0.125) || (uv.x > 0.26 && uv.x < 0.365 && uv.y > 0.5 && uv.y < 0.6875))) { // the mages' glass glimmers
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return f * smoothstep(0.08, 0.24, min(f.g, f.b) - f.r + 0.06) * 0.72;
	}
	if (layer == 42.0 && ((uv.x < 0.531 && uv.y > 0.25 && uv.y < 0.46) || (uv.x < 0.25 && uv.y > 0.656 && uv.y < 0.79) || (uv.x > 0.71 && uv.x < 0.79 && uv.y > 0.68 && uv.y < 0.835))) { // the scribes' coloured glass; grey stone has no colour, so it stays dark
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		float top = max(f.r, max(f.g, f.b));
		return f * smoothstep(0.15, 0.30, top - min(f.r, min(f.g, f.b))) * smoothstep(0.46, 0.62, top) * 1.15;
	}
	if ((layer == 44.0 && uv.x < 0.125 && uv.y > 0.5 && uv.y < 0.625) || (layer == 38.0 && uv.y > 0.5625 && ((uv.x > 0.44 && uv.x < 0.50 && uv.y < 0.72) || (uv.x > 0.66 && uv.x < 0.715 && uv.y < 0.70) || (uv.x > 0.89 && uv.x < 0.955 && uv.y > 0.76 && uv.y < 0.865))) || layer == 43.0 && ((uv.y > 0.25 && uv.x < 0.219 && uv.y < 0.53) || (uv.y > 0.25 && uv.x < 0.375 && uv.y < 0.41) || (uv.x > 0.375 && uv.x < 0.6875 && uv.y > 0.0625 && uv.y < 0.25) || (uv.x > 0.875 && uv.y > 0.375 && uv.y < 0.5))) { // lamps behind the leaded lights of keep and mine: only the glass is blue
		vec3 f = texture(surfaces, vec3(uv, layer)).rgb;
		return vec3(1.0, 0.68, 0.30) * smoothstep(0.06, 0.20, f.b - f.r) * smoothstep(0.30, 0.55, f.b);
	}
	if (!pane) { return vec3(0.0); }
	float dark = dot(texture(surfaces, vec3(uv, layer)).rgb, vec3(0.33));
	float home = step(0.30, hash_at(floor(world.xz * 2.2) + floor(world.y * 2.0)));
	return vec3(1.0, 0.66, 0.28) * smoothstep(0.56, 0.34, dark) * home;
}

void fragment() {
	float layer = floor(UV2.x + 0.5);
	vec3 t = texture(surfaces, vec3(UV, layer)).rgb;
	if (layer == 16.0) {   // pool water: a second drifting copy makes the light lines move
		t = 0.5 * (texture(surfaces, vec3(UV * 0.8 + vec2(TIME * 0.012, 0.0), layer)).rgb + texture(surfaces, vec3(UV * 0.6 + vec2(0.37, -TIME * 0.015), layer)).rgb);
	}
	vec3 c = t.rgb * COLOR.rgb;
	if (leaf > 0.5) { c = leaf_colour(c, leaf, who, world); }
	if (wet) { c = lay_wash(c, world, facing, 0.62); }
	vec4 g = texture(wash, world.xz * 0.45 + world.y * 0.3);
	bool shines = layer == 32.0 && (UV.y < 0.25 || (UV.x < 0.5 && UV.y > 0.5 && t.b - t.r > 0.20)); // crystals and marks; the blue lines of the stone circle
	vec4 own = layer == 50.0 ? nexus_glow(UV, t.rgb) : vec4(0.0);
	if (own.w > 0.5) { c = t.rgb; }
	if (layer != 16.0 && !shines && own.w < 0.5) { c = snow_on(soak(c), normalize(facing).y, g.r * 0.6 + g.g * 0.4); }
	// Shade in the corners: a blue glaze on wet paper, plain dark otherwise
	vec3 shade = wet ? mix(vec3(0.66, 0.68, 0.80), vec3(1.0), sqrt(COLOR.a)) : vec3(sqrt(COLOR.a));
	// The phone (Compatibility) renderer lights in sRGB, desktop renderers in linear
	ALBEDO = OUTPUT_IS_SRGB ? c * shade : pow(c, vec3(2.2)) * COLOR.a;
	if (world_night > 0.02) { EMISSION = lit(COLOR.rgb, layer, UV) * world_night; }
	EMISSION += own.rgb * (0.28 + 0.62 * world_night);
	if (shines) { EMISSION += t.rgb * magic(world.xz); }
	ROUGHNESS = 1.0;
}
