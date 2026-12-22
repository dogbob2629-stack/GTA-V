extends RefCounted
## User-selectable graphics profiles.
## Ultra is intentionally the default; compatibility mode is never forced automatically.

enum Quality {
	ULTRA,
	HIGH,
	COMPATIBILITY,
}

static func apply_quality(root: Node, quality: int) -> void:
	_apply_to_node(root, clampi(quality, Quality.ULTRA, Quality.COMPATIBILITY))

static func quality_name(quality: int) -> String:
	match quality:
		Quality.ULTRA:
			return "УЛЬТРА"
		Quality.HIGH:
			return "ВЫСОКОЕ"
		_:
			return "СОВМЕСТИМОСТЬ"

static func _apply_to_node(node: Node, quality: int) -> void:
	if node is DirectionalLight3D:
		var sun := node as DirectionalLight3D
		sun.shadow_enabled = quality != Quality.COMPATIBILITY
		if quality == Quality.ULTRA:
			sun.shadow_bias = 0.03
		elif quality == Quality.HIGH:
			sun.shadow_bias = 0.06
	for child in node.get_children():
		_apply_to_node(child, quality)
