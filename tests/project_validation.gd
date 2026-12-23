extends SceneTree

var _checks_run := 0
var _failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run_checks")

func _run_checks() -> void:
	_check_file("project.godot")
	_check_file("scenes/main.tscn")
	_check_file("scripts/main.gd")
	_check_file("scripts/player_controller.gd")
	_check_file("scripts/mobile_controls.gd")
	_check_file("scripts/graphics_quality.gd")
	_check_file("scripts/city_world.gd")
	_check_file("scripts/vehicle_controller.gd")

	_check_contains("project.godot", 'run/main_scene="res://scenes/main.tscn"')
	_check_contains("project.godot", 'window/handheld/orientation=0')
	_check_contains("scenes/main.tscn", 'res://scripts/main.gd')

	_check_contains("scripts/player_controller.gd", "func _physics_process")
	_check_contains("scripts/player_controller.gd", "Input.get_vector")
	_check_contains("scripts/city_world.gd", "func _build_buildings")
	_check_contains("scripts/city_world.gd", "rng.seed = 2629")

	_check_contains("scripts/city_world.gd", "func _build_sidewalks()")
	_check_contains("scripts/city_world.gd", "func _build_road_markings()")
	_check_contains("scripts/city_world.gd", "func _build_lane_markings()")
	_check_contains("scripts/city_world.gd", "func _build_street_lights()")
	_check_contains("scripts/city_world.gd", "func _build_street_furniture()")
	_check_contains("scripts/city_world.gd", "func _build_bus_stops()")
	_check_contains("scripts/city_world.gd", "func _build_traffic_signals()")
	_check_contains("scripts/city_world.gd", "func _build_traffic_signs()")
	_check_contains("scripts/city_world.gd", "func _build_building_facade(")
	_check_contains("scripts/city_world.gd", "func _build_demo_store_interior()")
	_check_contains("scripts/city_world.gd", 'store_sign.text = "MINI MARKET"')
	_check_contains("scripts/city_world.gd", '"StoreEntrance"')
	_check_contains("scripts/city_world.gd", '"StoreExit"')

	_check_contains("scripts/main.gd", 'OS.has_feature("ios")')
	_check_contains("scripts/main.gd", "GraphicsQualityPicker")
	_check_contains("scripts/main.gd", "LOW_FPS_THRESHOLD := 28.0")
	_check_contains("scripts/main.gd", "HIGH_FPS_THRESHOLD := 52.0")
	_check_contains("scripts/main.gd", "city.interior_transition_requested.connect(player.teleport_to_position)")
	_check_contains("scripts/mobile_controls.gd", "movement_changed")
	_check_contains("scripts/mobile_controls.gd", "look_changed")
	_check_contains("scripts/mobile_controls.gd", "jump_requested")
	_check_contains("scripts/mobile_controls.gd", "interaction_requested")
	_check_contains("scripts/mobile_controls.gd", "_reset_touch_state")
	_check_contains("scripts/mobile_controls.gd", "NOTIFICATION_APPLICATION_FOCUS_OUT")

	_check_contains("scripts/graphics_quality.gd", "static func apply_quality")
	_check_contains("scripts/graphics_quality.gd", "sun.shadow_enabled = quality != Quality.COMPATIBILITY")
	_check_contains("scripts/player_controller.gd", "var camera_rig: SpringArm3D")
	_check_contains("scripts/player_controller.gd", 'camera_rig.name = "ThirdPersonCameraRig"')
	_check_contains("scripts/player_controller.gd", "func teleport_to_position(destination: Vector3)")
	_check_contains("scripts/vehicle_controller.gd", "func drive(input_vector: Vector2, delta: float)")
	_check_contains("scripts/vehicle_controller.gd", "func _process_impact(incoming_velocity: Vector3)")
	_check_contains("scripts/vehicle_controller.gd", "func _update_damage_visuals()")
	_check_contains("scripts/vehicle_controller.gd", "func _build_lights()")
	_check_contains("scripts/vehicle_controller.gd", "func _update_brake_lights()")

	print("Godot foundation checks: %d passed, %d failed." % [_checks_run - _failures.size(), _failures.size()])
	for failure in _failures:
		push_error(failure)
	quit(1 if not _failures.is_empty() else 0)

func _check_file(relative_path: String) -> void:
	_checks_run += 1
	if not FileAccess.file_exists("res://" + relative_path):
		_failures.append("Required project file is missing: " + relative_path)

func _check_contains(relative_path: String, expected: String) -> void:
	_checks_run += 1
	if not FileAccess.file_exists("res://" + relative_path):
		_failures.append("Cannot inspect missing file: " + relative_path)
		return
	var source := FileAccess.get_file_as_string("res://" + relative_path)
	if not source.contains(expected):
		_failures.append("Expected text was not found in %s: %s" % [relative_path, expected])
