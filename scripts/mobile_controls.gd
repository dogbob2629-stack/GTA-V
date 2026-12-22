extends CanvasLayer
## Сенсорное управление для телефонов.
## Левая зона управляет движением, правая — обзором камеры.

signal movement_changed(value: Vector2)
signal look_changed(delta: Vector2)
signal sprint_changed(active: bool)
signal jump_requested
signal interaction_requested

const JOYSTICK_SIZE := 156.0
const BUTTON_SIZE := Vector2(104.0, 64.0)

var _joystick_touch := -1
var _look_touch := -1
var _joystick_vector := Vector2.ZERO
var _joystick_center := Vector2.ZERO
var _joystick_radius := 68.0
var _root: Control
var _base: Panel
var _base_style: StyleBoxFlat
var _knob: Panel
var _knob_style: StyleBoxFlat
var _sprint_button: Button
var _jump_button: Button
var _vehicle_button: Button

func _ready() -> void:
	_root = Control.new()
	_root.name = "TouchControls"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_joystick()
	_build_action_buttons()
	get_viewport().size_changed.connect(_layout_controls)
	_layout_controls()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_touch_state()

func _build_joystick() -> void:
	_base = Panel.new()
	_base.name = "JoystickBase"
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base_style = StyleBoxFlat.new()
	_base_style.bg_color = Color(0.06, 0.09, 0.14, 0.34)
	_base_style.border_color = Color(0.8, 0.88, 1.0, 0.45)
	_base_style.set_border_width_all(2)
	_base_style.set_corner_radius_all(78)
	_base.add_theme_stylebox_override("panel", _base_style)
	_root.add_child(_base)

	_knob = Panel.new()
	_knob.name = "JoystickKnob"
	_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_knob_style = StyleBoxFlat.new()
	_knob_style.bg_color = Color(0.65, 0.78, 0.95, 0.58)
	_knob_style.set_corner_radius_all(33)
	_knob.add_theme_stylebox_override("panel", _knob_style)
	_root.add_child(_knob)

func _build_action_buttons() -> void:
	_sprint_button = _make_action_button("БЕГ")
	_jump_button = _make_action_button("ПРЫЖОК")
	_vehicle_button = _make_action_button("СЕСТЬ / ВЫЙТИ")
	_sprint_button.button_down.connect(func(): sprint_changed.emit(true))
	_sprint_button.button_up.connect(func(): sprint_changed.emit(false))
	_jump_button.pressed.connect(func(): jump_requested.emit())
	_vehicle_button.pressed.connect(func(): interaction_requested.emit())

func _make_action_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = BUTTON_SIZE
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.06, 0.09, 0.14, 0.62)
	normal.border_color = Color(0.8, 0.88, 1.0, 0.5)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(18)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.22, 0.38, 0.58, 0.82)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", normal)
	_root.add_child(button)
	return button

func _layout_controls() -> void:
	if _root == null:
		return
	var screen := get_viewport().get_visible_rect().size
	var scale_factor := clampf(minf(screen.x, screen.y) / 390.0, 0.82, 1.12)
	_joystick_radius = 68.0 * scale_factor
	var base_size := Vector2.ONE * JOYSTICK_SIZE * scale_factor
	var knob_size := Vector2.ONE * 66.0 * scale_factor
	_joystick_center = Vector2(maxf(18.0, 112.0 * scale_factor), screen.y - maxf(18.0, 118.0 * scale_factor))
	_base.size = base_size
	_base.position = _joystick_center - base_size / 2.0
	_base_style.set_corner_radius_all(78.0 * scale_factor)
	_knob_style.set_corner_radius_all(33.0 * scale_factor)
	_knob.size = knob_size
	_knob.position = _joystick_center - knob_size / 2.0
	var button_size := BUTTON_SIZE * scale_factor
	_sprint_button.custom_minimum_size = button_size
	_jump_button.custom_minimum_size = button_size
	_vehicle_button.custom_minimum_size = button_size
	_sprint_button.size = button_size
	_jump_button.size = button_size
	_vehicle_button.size = button_size
	_sprint_button.position = Vector2(screen.x - button_size.x * 2.2, screen.y - button_size.y * 2.25)
	_jump_button.position = Vector2(screen.x - button_size.x - 18.0, screen.y - button_size.y * 3.35)
	_vehicle_button.position = Vector2(screen.x - button_size.x * 3.25, screen.y - button_size.y * 2.25)
	_reset_joystick_visual()

func _input(event: InputEvent) -> void:
	var screen := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if _joystick_touch == -1 and event.position.x < screen.x * 0.48 and event.position.y > screen.y * 0.38:
				_joystick_touch = event.index
				_update_joystick(event.position)
			elif _look_touch == -1 and event.position.x >= screen.x * 0.48 and not _is_action_button_area(event.position, screen):
				_look_touch = event.index
		else:
			if event.index == _joystick_touch:
				_joystick_touch = -1
				_joystick_vector = Vector2.ZERO
				_reset_joystick_visual()
				movement_changed.emit(Vector2.ZERO)
			if event.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == _joystick_touch:
			_update_joystick(event.position)
		elif event.index == _look_touch:
			look_changed.emit(event.relative)

func _update_joystick(position: Vector2) -> void:
	var offset := position - _joystick_center
	var distance := offset.length()
	if distance < _joystick_radius * 0.12:
		_joystick_vector = Vector2.ZERO
	else:
		_joystick_vector = offset.limit_length(_joystick_radius) / _joystick_radius
	_knob.position = _joystick_center + _joystick_vector * _joystick_radius - _knob.size / 2.0
	movement_changed.emit(_joystick_vector)

func _reset_joystick_visual() -> void:
	if is_instance_valid(_knob):
		_knob.position = _joystick_center - _knob.size / 2.0

func _reset_touch_state() -> void:
	_joystick_touch = -1
	_look_touch = -1
	_joystick_vector = Vector2.ZERO
	movement_changed.emit(Vector2.ZERO)
	sprint_changed.emit(false)
	_reset_joystick_visual()

func _is_action_button_area(position: Vector2, screen: Vector2) -> bool:
	return position.x > screen.x - 380.0 and position.y > screen.y - 250.0
