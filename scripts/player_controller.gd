extends CharacterBody3D

const StoreEconomy = preload("res://scripts/store_economy.gd")

signal store_status_changed(message: String)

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
var vehicle: CharacterBody3D
var is_driving := false
var _body_mesh: MeshInstance3D
var _body_collision: CollisionShape3D
var store_economy = StoreEconomy.new()

func _ready() -> void:
	store_economy.load_game()
	_add_body_visuals()
	_setup_camera()
	if not OS.has_feature("headless") and not OS.has_feature("ios") and not OS.has_feature("android"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not (event is InputEventKey and event.is_echo()):
		request_interaction()
		return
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
	if is_driving:
		if is_instance_valid(vehicle):
			vehicle.call("drive", mobile_movement if mobile_control_enabled else Input.get_vector("move_left", "move_right", "move_forward", "move_back"), delta)
			global_position = vehicle.global_position + Vector3(0, 0.8, 0)
			rotation.y = vehicle.rotation.y
		else:
			is_driving = false
			_set_character_visible(true)
		return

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

func teleport_to_position(destination: Vector3) -> void:
	global_position = destination
	velocity = Vector3.ZERO
	is_driving = false
	if _body_mesh != null:
		_set_character_visible(true)

func set_vehicle(value: CharacterBody3D) -> void:
	vehicle = value

func toggle_vehicle() -> void:
	if is_driving:
		if is_instance_valid(vehicle):
			global_position = vehicle.global_position + vehicle.global_transform.basis.x * 2.2 + Vector3(0, 0.2, 0)
			velocity = Vector3.ZERO
		is_driving = false
		_set_character_visible(true)
		return
	if is_instance_valid(vehicle) and global_position.distance_to(vehicle.global_position) <= 4.5:
		is_driving = true
		velocity = Vector3.ZERO
		_set_character_visible(false)

func _set_character_visible(value: bool) -> void:
	_body_mesh.visible = value
	_body_collision.disabled = not value

func set_mobile_movement(value: Vector2) -> void:
	mobile_control_enabled = true
	mobile_movement = value

func set_mobile_sprint(active: bool) -> void:
	mobile_control_enabled = true
	mobile_sprint_active = active

func request_mobile_jump() -> void:
	mobile_control_enabled = true
	mobile_jump_queued = true

func request_vehicle_toggle() -> void:
	mobile_control_enabled = true
	toggle_vehicle()

func request_interaction() -> void:
	if not _try_store_interaction():
		toggle_vehicle()

func get_store_status() -> String:
	return "Баланс: $%d  |  Корзина: %d шт. ($%d)" % [
		store_economy.balance,
		store_economy.get_basket_count(),
		store_economy.get_basket_total()
	] + "\nИнвентарь: " + store_economy.get_inventory_summary()

func _try_store_interaction() -> bool:
	if is_driving:
		return false
	var player_xz := Vector2(global_position.x, global_position.z)
	if global_position.x < 994.8 or global_position.x > 1005.2 or global_position.z < 995.5 or global_position.z > 1004.5:
		return false
	var checkout_position := Vector2(1000.0, 997.65)
	if player_xz.distance_to(checkout_position) <= 2.5:
		var checkout_result: Dictionary = store_economy.checkout()
		store_status_changed.emit(str(checkout_result["message"]) + "\n" + get_store_status())
		return true
	var shelf_row := clampi(roundi((global_position.z - 998.3) / 1.7), 0, 2)
	var shelf_position := Vector2(996.45, 998.3 + float(shelf_row) * 1.7)
	if player_xz.distance_to(shelf_position) <= 2.6:
		var product_ids: Array[String] = ["water", "snack", "juice"]
		var product_id := product_ids[shelf_row]
		var added: bool = store_economy.add_to_basket(product_id)
		var product_name: String = StoreEconomy.PRODUCT_CATALOG[product_id]["name"]
		var message := "В корзине: " + product_name if added else "Товар закончился: " + product_name
		store_status_changed.emit(message + "\n" + get_store_status())
		return true
	return false

func apply_mobile_look(delta: Vector2) -> void:
	mobile_control_enabled = true
	rotate_y(-delta.x * touch_sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - delta.y * touch_sensitivity,
		deg_to_rad(-75.0),
		deg_to_rad(75.0)
	)

func _add_body_visuals() -> void:
	_body_collision = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	_body_collision.shape = capsule
	_body_collision.position.y = 0.9
	add_child(_body_collision)

	_body_mesh = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.8
	_body_mesh.mesh = mesh
	_body_mesh.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.28, 0.52)
	_body_mesh.material_override = material
	add_child(_body_mesh)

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
