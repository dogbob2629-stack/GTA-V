extends Node3D

signal interior_transition_requested(destination: Vector3)

const BLOCKS_PER_SIDE := 4
const BLOCK_SIZE := 18.0
const ROAD_WIDTH := 9.0
const BUILDING_MIN_HEIGHT := 7.0
const BUILDING_MAX_HEIGHT := 23.0
const SIDEWALK_WIDTH := 1.2
const SIDEWALK_HEIGHT := 0.16
const TRAFFIC_PHASE_DURATION := 7.0

var _signal_materials: Array[StandardMaterial3D] = []
var _signal_phase_elapsed := 0.0
var _signal_phase := 0

func _process(delta: float) -> void:
	if _signal_materials.is_empty():
		return
	_signal_phase_elapsed += delta
	if _signal_phase_elapsed >= TRAFFIC_PHASE_DURATION:
		_signal_phase_elapsed = 0.0
		_signal_phase = (_signal_phase + 1) % 3
		_set_traffic_phase(_signal_phase)

func _ready() -> void:
	_build_ground()
	_build_roads()
	_build_sidewalks()
	_build_road_markings()
	_build_lane_markings()
	_build_street_lights()
	_build_street_furniture()
	_build_bus_stops()
	_build_traffic_signals()
	_build_traffic_signs()
	_build_buildings()
	_build_demo_store_interior()

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(150, 1, 150)
	mesh_instance.mesh = mesh
	mesh_instance.position.y = -0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.25, 0.2)
	mesh_instance.material_override = material
	ground.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	collision.position.y = -0.5
	ground.add_child(collision)
	add_child(ground)

func _build_roads() -> void:
	var road_material := StandardMaterial3D.new()
	road_material.albedo_color = Color(0.075, 0.085, 0.095)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for index in range(BLOCKS_PER_SIDE + 1):
		var offset := -span / 2.0 + float(index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		_add_box(Vector3(ROAD_WIDTH, 0.08, span + ROAD_WIDTH), Vector3(offset, 0.05, 0), road_material, false)
		_add_box(Vector3(span + ROAD_WIDTH, 0.08, ROAD_WIDTH), Vector3(0, 0.051, offset), road_material, false)

func _build_sidewalks() -> void:
	var sidewalk_material := StandardMaterial3D.new()
	sidewalk_material.albedo_color = Color(0.42, 0.44, 0.45)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	var road_length := span + ROAD_WIDTH
	for index in range(BLOCKS_PER_SIDE + 1):
		var offset := -span / 2.0 + float(index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for side in [-1.0, 1.0]:
			var edge_offset: float = offset + float(side) * (ROAD_WIDTH / 2.0 + SIDEWALK_WIDTH / 2.0)
			_add_box(Vector3(SIDEWALK_WIDTH, SIDEWALK_HEIGHT, road_length), Vector3(edge_offset, 0.13, 0), sidewalk_material, false)
			_add_box(Vector3(road_length, SIDEWALK_HEIGHT, SIDEWALK_WIDTH), Vector3(0, 0.13, edge_offset), sidewalk_material, false)

func _build_road_markings() -> void:
	var marking_material := StandardMaterial3D.new()
	marking_material.albedo_color = Color(0.92, 0.91, 0.78)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for x_index in range(BLOCKS_PER_SIDE + 1):
		var road_x := -span / 2.0 + float(x_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for z_index in range(BLOCKS_PER_SIDE + 1):
			var road_z := -span / 2.0 + float(z_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
			for direction in [-1.0, 1.0]:
				var crosswalk_offset := ROAD_WIDTH / 2.0 + 1.0
				_add_box(Vector3(4.8, 0.025, 0.42), Vector3(road_x, 0.105, road_z + direction * crosswalk_offset), marking_material, false)
				_add_box(Vector3(0.42, 0.025, 4.8), Vector3(road_x + direction * crosswalk_offset, 0.105, road_z), marking_material, false)

func _build_lane_markings() -> void:
	var divider_material := StandardMaterial3D.new()
	divider_material.albedo_color = Color(0.94, 0.72, 0.22)
	var edge_material := StandardMaterial3D.new()
	edge_material.albedo_color = Color(0.88, 0.89, 0.82)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for road_index in range(BLOCKS_PER_SIDE + 1):
		var road_offset := -span / 2.0 + float(road_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for block_index in range(BLOCKS_PER_SIDE):
			var segment_center := -span / 2.0 + float(block_index) * (BLOCK_SIZE + ROAD_WIDTH) + (BLOCK_SIZE + ROAD_WIDTH) / 2.0
			_add_box(Vector3(0.14, 0.025, 2.2), Vector3(road_offset, 0.105, segment_center), divider_material, false)
			_add_box(Vector3(2.2, 0.025, 0.14), Vector3(segment_center, 0.106, road_offset), divider_material, false)
			for side in [-1.0, 1.0]:
				_add_box(Vector3(0.1, 0.025, 2.2), Vector3(road_offset + side * 3.65, 0.105, segment_center), edge_material, false)
				_add_box(Vector3(2.2, 0.025, 0.1), Vector3(segment_center, 0.106, road_offset + side * 3.65), edge_material, false)

func _build_street_lights() -> void:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.12, 0.14, 0.16)
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.83, 0.58)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.72, 0.38)
	lamp_material.emission_energy_multiplier = 1.8
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for index in range(BLOCKS_PER_SIDE + 1):
		var road_offset := -span / 2.0 + float(index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for side in [-1.0, 1.0]:
			var x: float = road_offset + float(side) * (ROAD_WIDTH / 2.0 + SIDEWALK_WIDTH * 0.65)
			for segment in range(BLOCKS_PER_SIDE):
				var z := -span / 2.0 + float(segment) * (BLOCK_SIZE + ROAD_WIDTH) + (BLOCK_SIZE + ROAD_WIDTH) / 2.0
				_add_box(Vector3(0.16, 5.2, 0.16), Vector3(x, 2.6, z), pole_material, false)
				_add_box(Vector3(0.9, 0.12, 0.18), Vector3(x + side * 0.35, 5.15, z), pole_material, false)
				_add_box(Vector3(0.42, 0.16, 0.42), Vector3(x + side * 0.72, 5.08, z), lamp_material, false)
				var light := OmniLight3D.new()
				light.name = "StreetLamp"
				light.position = Vector3(x + side * 0.72, 4.9, z)
				light.light_color = Color(1.0, 0.78, 0.52)
				light.light_energy = 0.7
				light.omni_range = 9.0
				light.shadow_enabled = false
				add_child(light)

func _build_street_furniture() -> void:
	var bench_material := StandardMaterial3D.new()
	bench_material.albedo_color = Color(0.34, 0.2, 0.11)
	var metal_material := StandardMaterial3D.new()
	metal_material.albedo_color = Color(0.12, 0.14, 0.16)
	var bin_material := StandardMaterial3D.new()
	bin_material.albedo_color = Color(0.16, 0.24, 0.22)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for road_index in range(BLOCKS_PER_SIDE + 1):
		var road_offset := -span / 2.0 + float(road_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for side in [-1.0, 1.0]:
			var sidewalk_x: float = road_offset + float(side) * (ROAD_WIDTH / 2.0 + SIDEWALK_WIDTH / 2.0)
			for segment in range(BLOCKS_PER_SIDE):
				var segment_center := -span / 2.0 + float(segment) * (BLOCK_SIZE + ROAD_WIDTH) + (BLOCK_SIZE + ROAD_WIDTH) / 2.0
				var bench_z := segment_center + 4.0
				_add_box(Vector3(0.42, 0.12, 1.55), Vector3(sidewalk_x, 0.52, bench_z), bench_material, false)
				_add_box(Vector3(0.1, 0.48, 0.1), Vector3(sidewalk_x, 0.28, bench_z - 0.58), metal_material, false)
				_add_box(Vector3(0.1, 0.48, 0.1), Vector3(sidewalk_x, 0.28, bench_z + 0.58), metal_material, false)
				_add_box(Vector3(0.12, 0.52, 1.55), Vector3(sidewalk_x + side * 0.16, 0.82, bench_z), bench_material, false)
				var bin_z := segment_center - 4.0
				_add_box(Vector3(0.38, 0.62, 0.38), Vector3(sidewalk_x, 0.45, bin_z), bin_material, false)
				_add_box(Vector3(0.42, 0.08, 0.42), Vector3(sidewalk_x, 0.8, bin_z), metal_material, false)

func _build_bus_stops() -> void:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.13, 0.15, 0.17)
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.035, 0.28, 0.58)
	var timetable_material := StandardMaterial3D.new()
	timetable_material.albedo_color = Color(0.9, 0.91, 0.86)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for road_index in range(BLOCKS_PER_SIDE + 1):
		var road_offset := -span / 2.0 + float(road_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for side in [-1.0, 1.0]:
			var stop_x: float = road_offset + float(side) * (ROAD_WIDTH / 2.0 + SIDEWALK_WIDTH / 2.0)
			for segment in range(BLOCKS_PER_SIDE):
				var segment_center := -span / 2.0 + float(segment) * (BLOCK_SIZE + ROAD_WIDTH) + (BLOCK_SIZE + ROAD_WIDTH) / 2.0
				var stop_z := segment_center - 7.0
				_add_box(Vector3(0.09, 2.35, 0.09), Vector3(stop_x, 1.18, stop_z), pole_material, false)
				_add_box(Vector3(0.62, 0.82, 0.12), Vector3(stop_x, 2.0, stop_z), sign_material, false)
				_add_box(Vector3(0.42, 0.42, 0.035), Vector3(stop_x, 1.22, stop_z - 0.07), timetable_material, false)
				var bus_label := Label3D.new()
				bus_label.name = "BusStopLabel"
				bus_label.text = "BUS"
				bus_label.font_size = 30
				bus_label.pixel_size = 0.009
				bus_label.modulate = Color(1.0, 1.0, 1.0)
				bus_label.outline_size = 4
				bus_label.position = Vector3(stop_x, 2.0, stop_z - 0.075)
				add_child(bus_label)

func _build_traffic_signals() -> void:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.1, 0.12, 0.14)
	var housing_material := StandardMaterial3D.new()
	housing_material.albedo_color = Color(0.035, 0.04, 0.045)
	var red_material := _signal_lens_material(Color(0.95, 0.12, 0.08))
	var amber_material := _signal_lens_material(Color(0.95, 0.58, 0.08))
	var green_material := _signal_lens_material(Color(0.12, 0.82, 0.28))
	_signal_materials = [red_material, amber_material, green_material]
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for x_index in range(BLOCKS_PER_SIDE + 1):
		var road_x := -span / 2.0 + float(x_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for z_index in range(BLOCKS_PER_SIDE + 1):
			var road_z := -span / 2.0 + float(z_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
			var corner := Vector3(road_x + ROAD_WIDTH / 2.0 + 0.45, 0.0, road_z + ROAD_WIDTH / 2.0 + 0.45)
			_add_box(Vector3(0.14, 3.8, 0.14), corner + Vector3(0, 1.9, 0), pole_material, false)
			_add_box(Vector3(0.52, 1.45, 0.3), corner + Vector3(-0.18, 3.35, 0), housing_material, false)
			var lens_mesh := SphereMesh.new()
			lens_mesh.radius = 0.13
			lens_mesh.height = 0.26
			for lens_index in range(3):
				var lens := MeshInstance3D.new()
				lens.name = "TrafficSignalLens"
				lens.mesh = lens_mesh
				lens.position = corner + Vector3(-0.18, 3.82 - float(lens_index) * 0.43, -0.17)
				lens.material_override = [red_material, amber_material, green_material][lens_index]
				add_child(lens)
	_set_traffic_phase(_signal_phase)

func _signal_lens_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color.darkened(0.72)
	return material

func _set_traffic_phase(phase: int) -> void:
	var colors := [
		Color(0.95, 0.12, 0.08),
		Color(0.12, 0.82, 0.28),
		Color(0.95, 0.58, 0.08),
	]
	for index in range(_signal_materials.size()):
		var material := _signal_materials[index]
		var active := index == phase
		material.albedo_color = colors[index] if active else colors[index].darkened(0.72)
		material.emission_enabled = active
		if active:
			material.emission = colors[index]
			material.emission_energy_multiplier = 1.4

func _build_traffic_signs() -> void:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.12, 0.13, 0.14)
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.78, 0.045, 0.035)
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for x_index in range(BLOCKS_PER_SIDE + 1):
		var road_x := -span / 2.0 + float(x_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
		for z_index in range(BLOCKS_PER_SIDE + 1):
			var road_z := -span / 2.0 + float(z_index) * (BLOCK_SIZE + ROAD_WIDTH) + ROAD_WIDTH / 2.0
			var sign_x := road_x + ROAD_WIDTH / 2.0 + 1.0
			var sign_z := road_z + ROAD_WIDTH / 2.0 + 1.0
			_add_box(Vector3(0.1, 2.7, 0.1), Vector3(sign_x, 1.35, sign_z), pole_material, false)
			_add_box(Vector3(0.92, 0.92, 0.12), Vector3(sign_x, 2.55, sign_z), sign_material, false)
			var sign_label := Label3D.new()
			sign_label.name = "StopSignLabel"
			sign_label.text = "STOP"
			sign_label.font_size = 32
			sign_label.pixel_size = 0.008
			sign_label.modulate = Color(1.0, 1.0, 1.0)
			sign_label.outline_size = 5
			sign_label.position = Vector3(sign_x, 2.55, sign_z - 0.07)
			add_child(sign_label)

func _build_buildings() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2629
	var span := float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)
	for x_index in range(BLOCKS_PER_SIDE):
		for z_index in range(BLOCKS_PER_SIDE):
			var center_x := -span / 2.0 + ROAD_WIDTH + float(x_index) * (BLOCK_SIZE + ROAD_WIDTH) + BLOCK_SIZE / 2.0
			var center_z := -span / 2.0 + ROAD_WIDTH + float(z_index) * (BLOCK_SIZE + ROAD_WIDTH) + BLOCK_SIZE / 2.0
			var height := rng.randf_range(BUILDING_MIN_HEIGHT, BUILDING_MAX_HEIGHT)
			var width := rng.randf_range(8.0, 14.0)
			var depth := rng.randf_range(8.0, 14.0)
			var style := rng.randi_range(0, 2)
			var color := _building_color(style, rng)
			var material := StandardMaterial3D.new()
			material.albedo_color = color
			var building_center := Vector3(center_x, height / 2.0 + 0.1, center_z)
			_add_box(Vector3(width, height, depth), building_center, material, true)
			_build_building_facade(building_center, width, height, depth, style)

func _build_demo_store_interior() -> void:
	var interior_origin := Vector3(1000.0, 0.0, 1000.0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.38, 0.36, 0.31)
	var wall_material := StandardMaterial3D.new()
	wall_material.albedo_color = Color(0.72, 0.69, 0.59)
	var counter_material := StandardMaterial3D.new()
	counter_material.albedo_color = Color(0.24, 0.16, 0.1)
	_add_box(Vector3(9.0, 0.25, 8.0), interior_origin + Vector3(0, -0.13, 0), floor_material, true)
	_add_box(Vector3(9.0, 3.2, 0.22), interior_origin + Vector3(0, 1.6, -4.0), wall_material, true)
	_add_box(Vector3(0.22, 3.2, 8.0), interior_origin + Vector3(-4.5, 1.6, 0), wall_material, true)
	_add_box(Vector3(0.22, 3.2, 8.0), interior_origin + Vector3(4.5, 1.6, 0), wall_material, true)
	_add_box(Vector3(9.0, 0.22, 8.0), interior_origin + Vector3(0, 3.2, 0), wall_material, false)
	_add_box(Vector3(4.2, 1.0, 0.9), interior_origin + Vector3(0, 0.55, -2.35), counter_material, true)
	var ceiling_light := OmniLight3D.new()
	ceiling_light.position = interior_origin + Vector3(0, 2.65, 0)
	ceiling_light.light_color = Color(1.0, 0.83, 0.62)
	ceiling_light.light_energy = 1.15
	ceiling_light.omni_range = 10.0
	ceiling_light.shadow_enabled = false
	add_child(ceiling_light)
	var shelf_material := StandardMaterial3D.new()
	shelf_material.albedo_color = Color(0.25, 0.3, 0.34)
	var product_materials: Array[StandardMaterial3D] = []
	for product_color in [Color(0.82, 0.2, 0.12), Color(0.92, 0.68, 0.16), Color(0.18, 0.48, 0.72), Color(0.3, 0.66, 0.34)]:
		var product_material := StandardMaterial3D.new()
		product_material.albedo_color = product_color
		product_materials.append(product_material)
	for shelf_index in range(3):
		var shelf_position := interior_origin + Vector3(-3.55, 0.9, -1.7 + float(shelf_index) * 1.7)
		_add_box(Vector3(0.55, 1.7, 0.65), shelf_position, shelf_material, true)
		for product_index in range(3):
			var product_position := shelf_position + Vector3(0.38, 0.18 + float(product_index % 2) * 0.58, -0.2 + float(product_index) * 0.2)
			_add_box(Vector3(0.22, 0.34, 0.16), product_position, product_materials[(shelf_index + product_index) % product_materials.size()], false)
	var register_material := StandardMaterial3D.new()
	register_material.albedo_color = Color(0.12, 0.14, 0.16)
	var display_material := StandardMaterial3D.new()
	display_material.albedo_color = Color(0.16, 0.42, 0.3)
	display_material.emission_enabled = true
	display_material.emission = Color(0.08, 0.28, 0.16)
	display_material.emission_energy_multiplier = 0.55
	_add_box(Vector3(0.72, 0.22, 0.48), interior_origin + Vector3(1.25, 1.16, -2.35), register_material, false)
	_add_box(Vector3(0.38, 0.24, 0.06), interior_origin + Vector3(1.25, 1.38, -2.56), display_material, false)
	var store_sign := Label3D.new()
	store_sign.name = "StoreInteriorSign"
	store_sign.text = "MINI MARKET"
	store_sign.font_size = 42
	store_sign.pixel_size = 0.012
	store_sign.modulate = Color(0.98, 0.88, 0.62)
	store_sign.outline_size = 6
	store_sign.position = interior_origin + Vector3(0, 2.45, -3.82)
	add_child(store_sign)
	var exterior_position := Vector3(-span_for_portal() / 2.0 + ROAD_WIDTH + 9.0, 0.0, -span_for_portal() / 2.0 + ROAD_WIDTH + 9.0 - 8.0)
	_create_interior_trigger("StoreEntrance", exterior_position, interior_origin + Vector3(0, 0.15, 0.5))
	_create_interior_trigger("StoreExit", interior_origin + Vector3(0, 0.0, 3.1), exterior_position + Vector3(0, 0.0, -2.0))

func span_for_portal() -> float:
	return float(BLOCKS_PER_SIDE) * (BLOCK_SIZE + ROAD_WIDTH)

func _create_interior_trigger(trigger_name: String, trigger_position: Vector3, destination: Vector3) -> void:
	var area := Area3D.new()
	area.name = trigger_name
	area.position = trigger_position
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 2.4, 1.6)
	shape_node.shape = shape
	area.add_child(shape_node)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body.name == "Player":
			interior_transition_requested.emit(destination)
	)
	add_child(area)

func _building_color(style: int, rng: RandomNumberGenerator) -> Color:
	match style:
		0:
			return Color.from_hsv(rng.randf_range(0.055, 0.12), rng.randf_range(0.18, 0.32), rng.randf_range(0.55, 0.78))
		1:
			return Color.from_hsv(rng.randf_range(0.52, 0.60), rng.randf_range(0.12, 0.24), rng.randf_range(0.42, 0.64))
		_:
			return Color.from_hsv(rng.randf_range(0.02, 0.045), rng.randf_range(0.16, 0.3), rng.randf_range(0.38, 0.58))

func _build_building_facade(building_center: Vector3, width: float, height: float, depth: float, style: int) -> void:
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.12, 0.22, 0.3)
	window_material.metallic = 0.25
	window_material.roughness = 0.22
	var lit_window_material := StandardMaterial3D.new()
	lit_window_material.albedo_color = Color(0.78, 0.72, 0.48)
	lit_window_material.emission_enabled = true
	lit_window_material.emission = Color(1.0, 0.72, 0.36)
	lit_window_material.emission_energy_multiplier = 0.8
	var trim_material := StandardMaterial3D.new()
	trim_material.albedo_color = Color(0.18, 0.2, 0.22) if style == 1 else Color(0.72, 0.68, 0.58)
	var columns := maxi(2, int(width / 3.0))
	var floors := maxi(1, int(height / 3.4))
	var window_width := minf(1.25, (width - 2.0) / float(columns) * 0.48)
	var window_height := minf(1.35, (height - 1.8) / float(floors) * 0.52)
	for floor_index in range(floors):
		var window_y := building_center.y - height / 2.0 + 1.5 + float(floor_index) * ((height - 2.0) / float(floors))
		for column_index in range(columns):
			if floor_index == 0 and column_index == columns / 2:
				continue
			var window_x := building_center.x - width / 2.0 + (float(column_index) + 0.5) * width / float(columns)
			var window_z := building_center.z - depth / 2.0 - 0.055
			var window_surface := lit_window_material if (floor_index * 3 + column_index + style) % 4 == 0 else window_material
			_add_box(Vector3(window_width, window_height, 0.07), Vector3(window_x, window_y, window_z), window_surface, false)
	var facade_front := building_center.z - depth / 2.0 - 0.11
	var ground_floor := building_center.y - height / 2.0
	var door_material := StandardMaterial3D.new()
	door_material.albedo_color = Color(0.08, 0.16, 0.2)
	door_material.metallic = 0.18
	door_material.roughness = 0.24
	_add_box(Vector3(1.15, 2.25, 0.09), Vector3(building_center.x, ground_floor + 1.13, facade_front), door_material, false)
	var display_glass := StandardMaterial3D.new()
	display_glass.albedo_color = Color(0.42, 0.68, 0.78, 0.42)
	display_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	display_glass.roughness = 0.12
	var display_frame := StandardMaterial3D.new()
	display_frame.albedo_color = trim_material.albedo_color
	var product_material := StandardMaterial3D.new()
	product_material.albedo_color = [Color(0.82, 0.28, 0.12), Color(0.16, 0.48, 0.32), Color(0.82, 0.66, 0.2)][style]
	for display_side in [-1.0, 1.0]:
		var display_x: float = building_center.x + float(display_side) * 2.15
		_add_box(Vector3(1.65, 1.75, 0.1), Vector3(display_x, ground_floor + 1.35, facade_front - 0.015), display_glass, false)
		_add_box(Vector3(1.78, 0.1, 0.18), Vector3(display_x, ground_floor + 0.48, facade_front - 0.09), display_frame, false)
		_add_box(Vector3(1.78, 0.1, 0.18), Vector3(display_x, ground_floor + 2.22, facade_front - 0.09), display_frame, false)
		_add_box(Vector3(0.42, 0.55, 0.42), Vector3(display_x - 0.42, ground_floor + 0.78, facade_front - 0.24), product_material, false)
		_add_box(Vector3(0.42, 0.72, 0.42), Vector3(display_x + 0.35, ground_floor + 0.86, facade_front - 0.24), product_material, false)
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.08, 0.22, 0.3) if style == 1 else Color(0.42, 0.16, 0.055)
	_add_box(Vector3(minf(width - 1.0, 5.8), 0.62, 0.16), Vector3(building_center.x, ground_floor + 2.72, facade_front - 0.025), sign_material, false)
	var shop_label := Label3D.new()
	shop_label.name = "StorefrontLabel"
	shop_label.text = ["MARKET", "CAFE", "SHOP"][style]
	shop_label.font_size = 30
	shop_label.pixel_size = 0.009
	shop_label.modulate = Color(1.0, 0.91, 0.72)
	shop_label.outline_size = 4
	shop_label.position = Vector3(building_center.x, ground_floor + 2.72, facade_front - 0.12)
	add_child(shop_label)
	var awning_material := StandardMaterial3D.new()
	awning_material.albedo_color = Color(0.72, 0.24, 0.12) if style == 2 else Color(0.12, 0.32, 0.48)
	_add_box(Vector3(2.2, 0.12, 0.72), Vector3(building_center.x, ground_floor + 2.35, facade_front - 0.38), awning_material, false)
	var rooftop_material := StandardMaterial3D.new()
	rooftop_material.albedo_color = Color(0.28, 0.3, 0.32)
	rooftop_material.metallic = 0.42
	rooftop_material.roughness = 0.68
	var rooftop_y := building_center.y + height / 2.0 + 0.42
	var unit_count := 1 + style
	for unit_index in range(unit_count):
		var unit_x := building_center.x + (float(unit_index) - float(unit_count - 1) / 2.0) * 1.65
		_add_box(Vector3(1.15, 0.72, 0.95), Vector3(unit_x, rooftop_y, building_center.z), rooftop_material, false)
		_add_box(Vector3(0.82, 0.08, 0.68), Vector3(unit_x, rooftop_y + 0.4, building_center.z), trim_material, false)
	var roof_trim := 0.28 if style == 2 else 0.16
	_add_box(Vector3(width + 0.35, roof_trim, depth + 0.35), Vector3(building_center.x, building_center.y + height / 2.0 + roof_trim / 2.0, building_center.z), trim_material, false)
	if style == 1:
		_add_box(Vector3(0.35, height * 0.82, depth + 0.12), Vector3(building_center.x - width / 2.0 + 0.45, building_center.y, building_center.z), trim_material, false)

func _add_box(size: Vector3, location: Vector3, material: Material, with_collision: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = location
	mesh_instance.material_override = material
	if with_collision:
		var body := StaticBody3D.new()
		body.position = location
		mesh_instance.position = Vector3.ZERO
		body.add_child(mesh_instance)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	else:
		add_child(mesh_instance)
