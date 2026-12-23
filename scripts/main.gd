extends Node3D

const CityWorld = preload("res://scripts/city_world.gd")
const PlayerController = preload("res://scripts/player_controller.gd")
const MobileControls = preload("res://scripts/mobile_controls.gd")
const GraphicsQuality = preload("res://scripts/graphics_quality.gd")
const VehicleController = preload("res://scripts/vehicle_controller.gd")

const PERFORMANCE_SAMPLE_SECONDS := 3.0
const LOW_FPS_THRESHOLD := 28.0
const HIGH_FPS_THRESHOLD := 52.0
const LOW_SAMPLES_TO_DOWNGRADE := 2
const HIGH_SAMPLES_TO_UPGRADE := 4

var _auto_quality_enabled := true
var _performance_sample_elapsed := 0.0
var _performance_frame_count := 0
var _low_performance_samples := 0
var _high_performance_samples := 0
var _active_quality := GraphicsQuality.Quality.ULTRA
var _store_status_label: Label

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
	player.store_status_changed.connect(_on_store_status_changed)
	add_child(player)
	city.interior_transition_requested.connect(player.teleport_to_position)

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
	_on_store_status_changed(player.get_store_status())
	GraphicsQuality.apply_quality(self, _active_quality)

func _process(delta: float) -> void:
	if not _auto_quality_enabled:
		return
	_performance_sample_elapsed += delta
	_performance_frame_count += 1
	if _performance_sample_elapsed < PERFORMANCE_SAMPLE_SECONDS:
		return
	var average_fps := float(_performance_frame_count) / _performance_sample_elapsed
	_performance_sample_elapsed = 0.0
	_performance_frame_count = 0
	if average_fps < LOW_FPS_THRESHOLD:
		_low_performance_samples += 1
		_high_performance_samples = 0
		if _low_performance_samples >= LOW_SAMPLES_TO_DOWNGRADE:
			_set_active_quality(mini(_active_quality + 1, GraphicsQuality.Quality.COMPATIBILITY))
			_low_performance_samples = 0
	elif average_fps > HIGH_FPS_THRESHOLD:
		_high_performance_samples += 1
		_low_performance_samples = 0
		if _high_performance_samples >= HIGH_SAMPLES_TO_UPGRADE:
			_set_active_quality(maxi(_active_quality - 1, GraphicsQuality.Quality.ULTRA))
			_high_performance_samples = 0
	else:
		_low_performance_samples = 0
		_high_performance_samples = 0

func _set_active_quality(quality: int) -> void:
	_active_quality = clampi(quality, GraphicsQuality.Quality.ULTRA, GraphicsQuality.Quality.COMPATIBILITY)
	GraphicsQuality.apply_quality(self, _active_quality)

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
	quality_picker.add_item("АВТО (ПО FPS)")
	quality_picker.select(3)
	quality_picker.item_selected.connect(_on_graphics_quality_selected)
	layer.add_child(quality_picker)

	_store_status_label = Label.new()
	_store_status_label.name = "StoreStatus"
	_store_status_label.position = Vector2(18, 142)
	_store_status_label.add_theme_font_size_override("font_size", 16)
	_store_status_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.62))
	_store_status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_store_status_label.add_theme_constant_override("shadow_offset_x", 2)
	_store_status_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(_store_status_label)

func _on_store_status_changed(message: String) -> void:
	if is_instance_valid(_store_status_label):
		_store_status_label.text = message

func _on_graphics_quality_selected(index: int) -> void:
	_auto_quality_enabled = index == 3
	_low_performance_samples = 0
	_high_performance_samples = 0
	if _auto_quality_enabled:
		_performance_sample_elapsed = 0.0
		_performance_frame_count = 0
	else:
		_set_active_quality(index)
