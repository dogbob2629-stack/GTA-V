extends Node3D

const BLOCKS_PER_SIDE := 4
const BLOCK_SIZE := 18.0
const ROAD_WIDTH := 9.0
const BUILDING_MIN_HEIGHT := 7.0
const BUILDING_MAX_HEIGHT := 23.0

func _ready() -> void:
	_build_ground()
	_build_roads()
	_build_buildings()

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
			var color := Color.from_hsv(rng.randf_range(0.05, 0.12), rng.randf_range(0.12, 0.35), rng.randf_range(0.42, 0.72))
			var material := StandardMaterial3D.new()
			material.albedo_color = color
			_add_box(Vector3(width, height, depth), Vector3(center_x, height / 2.0 + 0.1, center_z), material, true)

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
