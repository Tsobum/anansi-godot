class_name BuildingLight
extends Node3D
## Sun and ambient tuned to look the same in the desktop and phone renderers.

var sun := DirectionalLight3D.new()
var env := Environment.new()

func _init() -> void:
	var phone := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.47, 0.52, 0.56)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.90, 0.91, 0.96) if phone else Color(0.80, 0.82, 0.92)
	env.ambient_light_energy = 0.71 if phone else 0.62
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun.rotation_degrees = Vector3(-52, 12, 0)
	sun.light_color = Color(1, 0.96, 0.88)
	sun.light_energy = 0.25 if phone else 0.72
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.85
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 85
	sun.shadow_normal_bias = 2.0
	sun.shadow_bias = 0.12
	add_child(sun)
