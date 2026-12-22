extends CharacterBody3D
## Простая аркадная физика автомобиля для первого игрового прототипа.

@export var max_forward_speed: float = 22.0
@export var max_reverse_speed: float = 8.0
@export var acceleration: float = 16.0
@export var braking: float = 24.0
@export var steering_rate: float = 1.65

var _speed := 0.0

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
	move_and_slide()

func _build_vehicle() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.35, 4.0)
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.72, 4.0)
	body.mesh = body_mesh
	body.position.y = 0.82
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.12, 0.32, 0.68)
	paint.metallic = 0.42
	paint.roughness = 0.3
	body.material_override = paint
	add_child(body)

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
