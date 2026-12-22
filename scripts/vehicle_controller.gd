extends CharacterBody3D
## Аркадная физика автомобиля с реакцией на столкновения.

@export var max_forward_speed: float = 22.0
@export var max_reverse_speed: float = 8.0
@export var acceleration: float = 16.0
@export var braking: float = 24.0
@export var steering_rate: float = 1.65
@export_range(0.0, 1.0) var impact_speed_loss: float = 0.68

var _speed := 0.0
var _damage := 0.0
var _body_mesh: MeshInstance3D
var _paint_material: StandardMaterial3D
var _base_paint_color := Color(0.12, 0.32, 0.68)

func _ready() -> void:
	_build_vehicle()

func drive(input_vector: Vector2, delta: float) -> void:
	var throttle := -input_vector.y
	var target_speed := max_forward_speed if throttle >= 0.0 else max_reverse_speed
	if absf(throttle) > 0.08:
		_speed = move_toward(_speed, target_speed * signf(throttle), acceleration * delta)
	else:
		_speed = move_toward(_speed, 0.0, braking * delta)

	if absf(_speed) > 0.15:
		var steering := input_vector.x * steering_rate * delta * clampf(absf(_speed) / 5.0, 0.2, 1.0)
		rotation.y -= steering * signf(_speed)

	var forward := -global_transform.basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	if is_on_floor() and velocity.y < 0.0:
		velocity.y = -0.5

	var incoming_velocity := velocity
	move_and_slide()
	_process_impact(incoming_velocity)

func _process_impact(incoming_velocity: Vector3) -> void:
	for index in range(get_slide_collision_count()):
		var collision := get_slide_collision(index)
		var normal := collision.get_normal()
		var impact_speed := -incoming_velocity.dot(normal)
		if impact_speed < 2.5:
			continue
		_speed *= 1.0 - impact_speed_loss
		_damage = clampf(_damage + impact_speed / 45.0, 0.0, 1.0)
		_update_damage_visuals()
		break

func _update_damage_visuals() -> void:
	if not is_instance_valid(_paint_material):
		return
	_paint_material.albedo_color = _base_paint_color.lerp(Color(0.24, 0.20, 0.17), _damage * 0.65)
	_paint_material.roughness = lerpf(0.3, 0.82, _damage)

func _build_vehicle() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.35, 4.0)
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

	_body_mesh = MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.72, 4.0)
	_body_mesh.mesh = body_mesh
	_body_mesh.position.y = 0.82
	_paint_material = StandardMaterial3D.new()
	_paint_material.albedo_color = _base_paint_color
	_paint_material.metallic = 0.42
	_paint_material.roughness = 0.3
	_body_mesh.material_override = _paint_material
	add_child(_body_mesh)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.72, 1.85)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.48, -0.2)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.16, 0.22, 0.82)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cabin.material_override = glass
	add_child(cabin)

	for x in [-0.96, 0.96]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.42, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.028, 0.032)
			wheel.material_override = rubber
			add_child(wheel)
