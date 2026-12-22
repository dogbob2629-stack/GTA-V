extends CharacterBody3D

@export var walk_speed: float = 5.5
@export var sprint_speed: float = 8.5
@export var mouse_sensitivity: float = 0.0022
@export var touch_sensitivity: float = 0.003
@export var jump_velocity: float = 4.5

var camera_pivot: Node3D
var camera_rig: SpringArm3D
var camera: Camera3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mobile_control_enabled := false
var mobile_movement := Vector2.ZERO
var mobile_sprint_active := false
var mobile_jump_queued := false

func _ready() -> void:
	_add_body_visuals()
	_setup_camera()
	if not OS.has_feature("headless") and not OS.has_feature("ios") and not OS.has_feature("android"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if mobile_control_enabled:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotation.x = clampf(
			camera_pivot.rotation.x - event.relative.y * mouse_sensitivity,
			deg_to_rad(-75.0),
			deg_to_rad(75.0)
		)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump") or mobile_jump_queued:
		velocity.y = jump_velocity
	mobile_jump_queued = false

	var input_vector := mobile_movement if mobile_control_enabled else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	var sprinting := mobile_sprint_active if mobile_control_enabled else Input.is_action_pressed("sprint")
	var speed := sprint_speed if sprinting else walk_speed
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 7.0 * delta)
	move_and_slide()

func set_mobile_movement(value: Vector2) -> void:
	mobile_control_enabled = true
	mobile_movement = value

func set_mobile_sprint(active: bool) -> void:
	mobile_control_enabled = true
	mobile_sprint_active = active

func request_mobile_jump() -> void:
	mobile_control_enabled = true
	mobile_jump_queued = true

func apply_mobile_look(delta: Vector2) -> void:
	mobile_control_enabled = true
	rotate_y(-delta.x * touch_sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - delta.y * touch_sensitivity,
		deg_to_rad(-75.0),
		deg_to_rad(75.0)
	)

func _add_body_visuals() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.8
	mesh_instance.mesh = mesh
	mesh_instance.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.28, 0.52)
	mesh_instance.material_override = material
	add_child(mesh_instance)

func _setup_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)

	camera_rig = SpringArm3D.new()
	camera_rig.name = "ThirdPersonCameraRig"
	camera_rig.spring_length = 5.2
	camera_rig.margin = 0.25
	camera_rig.collision_mask = 1
	camera_pivot.add_child(camera_rig)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.current = true
	camera.fov = 72.0
	camera_rig.add_child(camera)
