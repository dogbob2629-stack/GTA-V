extends Node3D

const CityWorld = preload("res://scripts/city_world.gd")
const PlayerController = preload("res://scripts/player_controller.gd")
const MobileControls = preload("res://scripts/mobile_controls.gd")
const GraphicsQuality = preload("res://scripts/graphics_quality.gd")
const VehicleController = preload("res://scripts/vehicle_controller.gd")

func _ready() -> void:
	_build_environment()
	var city := CityWorld.new()
	city.name = "CityWorld"
	add_child(city)

	var vehicle := VehicleController.new()
	vehicle.name = "StarterCar"
	vehicle.position = Vector3(0, 0, 2.5)
	add_child(vehicle)

	var player := PlayerController.new()
	player.name = "Player"
	player.position = Vector3(0, 1.2, 6.5)
	player.set_vehicle(vehicle)
	add_child(player)

	if OS.has_feature("ios") or OS.has_feature("android"):
		var touch_controls := MobileControls.new()
		touch_controls.name = "MobileControls"
		touch_controls.movement_changed.connect(player.set_mobile_movement)
		touch_controls.look_changed.connect(player.apply_mobile_look)
		touch_controls.sprint_changed.connect(player.set_mobile_sprint)
		touch_controls.jump_requested.connect(player.request_mobile_jump)
		touch_controls.interaction_requested.connect(player.request_vehicle_toggle)
		add_child(touch_controls)
		player.mobile_control_enabled = true

	_build_hud()
	GraphicsQuality.apply_quality(self, GraphicsQuality.Quality.ULTRA)

func _build_environment() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.38, 0.68)
	sky_material.sky_horizon_color = Color(0.72, 0.79, 0.86)
	sky_material.ground_bottom_color = Color(0.12, 0.15, 0.18)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.9)
	environment.ambient_light_energy = 0.7
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	var label := Label.new()
	if OS.has_feature("ios") or OS.has_feature("android"):
		label.text = "GTA-V  |  МОБИЛЬНЫЙ ПРОТОТИП\nСлева — движение   Справа — обзор   БЕГ / ПРЫЖОК / АВТОМОБИЛЬ"
	else:
		label.text = "GTA-V  |  ПРОТОТИП\nWASD — движение   Shift — ускорение   F — сесть / выйти   Мышь — обзор"
	label.position = Vector2(18, 18)
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(label)

	var quality_label := Label.new()
	quality_label.text = "ГРАФИКА"
	quality_label.position = Vector2(18, 66)
	quality_label.add_theme_font_size_override("font_size", 14)
	quality_label.add_theme_color_override("font_color", Color(1, 1, 1))
	layer.add_child(quality_label)

	var quality_picker := OptionButton.new()
	quality_picker.name = "GraphicsQualityPicker"
	quality_picker.position = Vector2(18, 88)
	quality_picker.custom_minimum_size = Vector2(190, 48)
	quality_picker.add_item("УЛЬТРА")
	quality_picker.add_item("ВЫСОКОЕ")
	quality_picker.add_item("СОВМЕСТИМОСТЬ")
	quality_picker.select(GraphicsQuality.Quality.ULTRA)
	quality_picker.item_selected.connect(_on_graphics_quality_selected)
	layer.add_child(quality_picker)

func _on_graphics_quality_selected(index: int) -> void:
	GraphicsQuality.apply_quality(self, index)
