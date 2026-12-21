extends CanvasLayer
## Простое сенсорное управление для телефонов.
## Левая часть экрана управляет движением, правая — обзором камеры.

signal movement_changed(value: Vector2)
signal look_changed(delta: Vector2)
signal sprint_changed(active: bool)
signal jump_requested

var _joystick_touch := -1
var _look_touch := -1
var _joystick_vector := Vector2.ZERO
var _joystick_center := Vector2.ZERO
var _joystick_radius := 68.0
var _root: Control
var _knob: Panel
var _sprint_button: Button
var _jump_button: Button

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

func _build_joystick() -> void:
	var base := Panel.new()
	base.name = "JoystickBase"
	base.size = Vector2(156, 156)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color(0.06, 0.09, 0.14, 0.34)
	base_style.border_color = Color(0.8, 0.88, 1.0, 0.45)
	base_style.set_border_width_all(2)
	base_style.set_corner_radius_all(78)
	base.add_theme_stylebox_override("panel", base_style)
	_root.add_child(base)

	_knob = Panel.new()
	_knob.name = "JoystickKnob"
	_knob.size = Vector2(66, 66)
	_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.65, 0.78, 0.95, 0.58)
	knob_style.set_corner_radius_all(33)
	_knob.add_theme_stylebox_override("panel", knob_style)
	_root.add_child(_knob)

func _build_action_buttons() -> void:
	_sprint_button = _make_action_button("БЕГ")
	_jump_button = _make_action_button("ПРЫЖОК")
	_sprint_button.button_down.connect(func(): sprint_changed.emit(true))
	_sprint_button.button_up.connect(func(): sprint_changed.emit(false))
	_jump_button.pressed.connect(func(): jump_requested.emit())

func _make_action_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(104, 64)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.14, 0.62)
	style.border_color = Color(0.8, 0.88, 1.0, 0.5)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("pressed", style)
	_root.add_child(button)
	return button

func _layout_controls() -> void:
	if _root == null:
		return
	var screen := get_viewport().get_visible_rect().size
	_joystick_center = Vector2(112.0, screen.y - 118.0)
	var base := _root.get_node_or_null("JoystickBase") as Panel
	if base != null:
		base.position = _joystick_center - Vector2(78, 78)
	_knob.position = _joystick_center - _knob.size / 2.0
	_sprint_button.position = Vector2(screen.x - 232.0, screen.y - 154.0)
	_jump_button.position = Vector2(screen.x - 116.0, screen.y - 224.0)

func _input(event: InputEvent) -> void:
	var screen := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < screen.x * 0.48 and event.position.y > screen.y * 0.38:
				_joystick_touch = event.index
				_update_joystick(event.position)
			elif event.position.x >= screen.x * 0.48 and not _is_action_button_area(event.position, screen):
				_look_touch = event.index
		else:
			if event.index == _joystick_touch:
				_joystick_touch = -1
				_joystick_vector = Vector2.ZERO
				_knob.position = _joystick_center - _knob.size / 2.0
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
	_joystick_vector = offset.limit_length(_joystick_radius) / _joystick_radius
	_knob.position = _joystick_center + _joystick_vector * _joystick_radius - _knob.size / 2.0
	movement_changed.emit(_joystick_vector)

func _is_action_button_area(position: Vector2, screen: Vector2) -> bool:
	return position.x > screen.x - 250.0 and position.y > screen.y - 250.0
