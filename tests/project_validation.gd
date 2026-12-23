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
	_check_file("scripts/store_economy.gd")
	_check_script_loadable("scripts/main.gd")
	_check_script_loadable("scripts/player_controller.gd")
	_check_script_loadable("scripts/mobile_controls.gd")
	_check_script_loadable("scripts/graphics_quality.gd")
	_check_script_loadable("scripts/city_world.gd")
	_check_script_loadable("scripts/vehicle_controller.gd")
	_check_script_loadable("scripts/store_economy.gd")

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
	_check_contains("scripts/player_controller.gd", "func request_interaction()")
	_check_contains("scripts/player_controller.gd", "store_economy.checkout()")
	_check_contains("scripts/player_controller.gd", "store_economy.load_game()")
	_check_contains("scripts/store_economy.gd", "func save_game(")
	_check_contains("scripts/store_economy.gd", "func load_game(")
	_check_contains("scripts/store_economy.gd", "func get_inventory_summary()")
	_check_contains("scripts/main.gd", "StoreStatus")
	_check_contains("scripts/main.gd", "interaction_requested.connect(player.request_interaction)")
	_check_contains("scripts/mobile_controls.gd", '_make_action_button("ДЕЙСТВИЕ")')
	_check_contains("scripts/vehicle_controller.gd", "func _process_impact(incoming_velocity: Vector3)")
	_check_contains("scripts/vehicle_controller.gd", "func _update_damage_visuals()")
	_check_contains("scripts/vehicle_controller.gd", "func _build_lights()")
	_check_contains("scripts/vehicle_controller.gd", "func _update_brake_lights()")

	_check_contains_many("scripts/city_world.gd", [
		"SIDEWALK_WIDTH", "crosswalk_offset", "divider_material.albedo_color",
		"edge_material.albedo_color", "segment_center", "OmniLight3D.new()",
		"light.omni_range = 9.0", "light.shadow_enabled = false",
		"bench_material.albedo_color", "bin_material.albedo_color",
		"var bench_z := segment_center + 4.0", "var bin_z := segment_center - 4.0",
		"BusStopLabel", 'bus_label.text = "BUS"', "timetable_material.albedo_color",
		"func _signal_lens_material(color: Color)", "SphereMesh.new()", "TrafficSignalLens",
		"const TRAFFIC_PHASE_DURATION := 7.0", "_signal_phase = (_signal_phase + 1) % 3",
		"func _set_traffic_phase(phase: int)", "material.emission_enabled = active",
		"StopSignLabel", 'sign_label.text = "STOP"', "Label3D.new()",
		"var style := rng.randi_range(0, 2)", "func _building_color(style: int",
		"window_material.albedo_color", "roof_trim",
		"var facade_front", "door_material.albedo_color", "StorefrontLabel",
		'["MARKET", "CAFE", "SHOP"][style]', "awning_material.albedo_color",
		"ground_floor + 2.35", "display_glass.transparency", "product_material.albedo_color",
		"for display_side in [-1.0, 1.0]", "lit_window_material.emission_enabled = true",
		"window_surface := lit_window_material", "emission_energy_multiplier = 0.8",
		"rooftop_material.metallic = 0.42", "var unit_count := 1 + style",
		"rooftop_y := building_center.y + height / 2.0 + 0.42",
		"signal interior_transition_requested(destination: Vector3)",
		"func _create_interior_trigger(", "interior_transition_requested.emit(destination)",
		"var product_materials: Array[StandardMaterial3D] = []",
		"for product_index in range(3)", "StoreInteriorSign",
		"display_material.emission_enabled = true",
		"interior_origin + Vector3(1.25, 1.38, -2.56)"
	])
	_check_contains_many("scripts/mobile_controls.gd", [
		"_joystick_radius * 0.12", "scale_factor"
	])
	_check_contains_many("scripts/main.gd", [
		"request_interaction", "GraphicsQuality.Quality.ULTRA",
		"СОВМЕСТИМОСТЬ", "АВТО (ПО FPS)", "LOW_SAMPLES_TO_DOWNGRADE := 2",
		"HIGH_SAMPLES_TO_UPGRADE := 4", "_auto_quality_enabled = index == 3",
		"_set_active_quality", "_low_performance_samples = 0",
		"_high_performance_samples = 0", "PERFORMANCE_SAMPLE_SECONDS := 3.0",
		"VehicleController.new()", "player.set_vehicle(vehicle)"
	])
	_check_contains_many("scripts/graphics_quality.gd", [
		"sun.shadow_enabled = quality != Quality.COMPATIBILITY"
	])
	_check_contains_many("scripts/player_controller.gd", [
		"camera_rig.spring_length = 5.2", "camera_rig.collision_mask = 1",
		"camera_rig.add_child(camera)", 'event.is_action_pressed("interact")',
		"func toggle_vehicle()"
	])
	_check_contains_many("scripts/vehicle_controller.gd", [
		"get_slide_collision_count()", "impact_speed_loss",
		"_paint_material.roughness", "SpotLight3D.new()",
		"emission_energy_multiplier = 3.2 if _was_braking else 0.7"
	])
	_check_contains("project.godot", 'physical_keycode":70')

	_check_ready_calls("scripts/city_world.gd", [
		"_build_sidewalks()", "_build_road_markings()", "_build_lane_markings()",
		"_build_street_lights()", "_build_street_furniture()", "_build_bus_stops()",
		"_build_traffic_signals()", "_build_traffic_signs()"
	])

	_check_store_economy()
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

func _check_contains_many(relative_path: String, expected_values: Array[String]) -> void:
	for expected in expected_values:
		_check_contains(relative_path, expected)

func _check_ready_calls(relative_path: String, expected_calls: Array[String]) -> void:
	_checks_run += 1
	if not FileAccess.file_exists("res://" + relative_path):
		_failures.append("Cannot inspect _ready() in missing file: " + relative_path)
		return
	var source := FileAccess.get_file_as_string("res://" + relative_path)
	var ready_position := source.find("func _ready()")
	if ready_position < 0:
		_failures.append("Missing _ready() in " + relative_path)
		return
	var ready_body := source.substr(ready_position)
	for expected in expected_calls:
		if not ready_body.contains(expected):
			_failures.append("Expected _ready() call was not found in %s: %s" % [relative_path, expected])

func _check_script_loadable(relative_path: String) -> void:
	_checks_run += 1
	var script_resource = load("res://" + relative_path)
	if script_resource == null:
		_failures.append("Godot could not load script: " + relative_path)
		return
	if not script_resource is Script or not script_resource.can_instantiate():
		_failures.append("Godot could not compile script: " + relative_path)

func _check_store_economy() -> void:
	var economy_script = load("res://scripts/store_economy.gd")
	var economy = economy_script.new()
	_checks_run += 1
	if economy.balance != 100:
		_failures.append("Store economy should start with $100")
		return
	_checks_run += 1
	if not economy.add_to_basket("water"):
		_failures.append("Store should allow adding an in-stock product")
		return
	_checks_run += 1
	if economy.get_basket_total() != 5 or economy.get_basket_count() != 1:
		_failures.append("Store basket total/count is incorrect")
		return
	var successful_checkout: Dictionary = economy.checkout()
	_checks_run += 1
	if not bool(successful_checkout["success"]) or economy.balance != 95 or int(economy.stock["water"]) != 7 or int(economy.inventory["water"]) != 1:
		_failures.append("Successful checkout did not charge balance, reduce stock and add inventory")
		return
	var save_path := "user://store_economy_validation.json"
	_checks_run += 1
	if not economy.save_game(save_path):
		_failures.append("Store economy could not write a save file")
		return
	var restored = economy_script.new()
	_checks_run += 1
	if not restored.load_game(save_path) or restored.balance != 95 or int(restored.stock["water"]) != 7 or int(restored.inventory["water"]) != 1:
		_failures.append("Store economy did not restore saved balance, stock and inventory")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	economy.balance = 1
	economy.add_to_basket("snack")
	var failed_checkout: Dictionary = economy.checkout()
	_checks_run += 1
	if bool(failed_checkout["success"]) or economy.balance != 1 or economy.get_basket_count() != 1 or int(economy.stock["snack"]) != 6:
		_failures.append("Insufficient-funds checkout changed balance, basket, or stock")
		return
	economy.stock["juice"] = 0
	_checks_run += 1
	if economy.add_to_basket("juice"):
		_failures.append("Store allowed adding an out-of-stock product")
	var invalid_path := "user://store_economy_invalid_save.json"
	var invalid_file := FileAccess.open(invalid_path, FileAccess.WRITE)
	if invalid_file != null:
		invalid_file.store_string("{invalid json")
		invalid_file.close()
	var before_invalid_load: int = int(economy.balance)
	_checks_run += 1
	if economy.load_game(invalid_path) or economy.balance != before_invalid_load:
		_failures.append("Invalid save data changed the current game state")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(invalid_path))
