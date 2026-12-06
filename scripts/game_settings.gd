extends Node
## Player preferences shared by the title screen and gameplay.

signal changed

const PATH := "user://settings.cfg"
const MIN_SENSITIVITY := 0.001
const MAX_SENSITIVITY := 0.010
const MIN_FOV := 55.0
const MAX_FOV := 100.0
const DEFAULTS := {
	"mouse_sensitivity": 0.003,
	"invert_look": false,
	"field_of_view": 70.0,
	"fullscreen": false,
	"shadows": true,
}

var _values := DEFAULTS.duplicate()

var mouse_sensitivity: float:
	get: return _values.mouse_sensitivity
var invert_look: bool:
	get: return _values.invert_look
var field_of_view: float:
	get: return _values.field_of_view
var fullscreen: bool:
	get: return _values.fullscreen
var shadows: bool:
	get: return _values.shadows


func _ready() -> void:
	load_settings()
	get_tree().node_added.connect(_apply_light)
	_apply_window_mode()


func load_settings() -> void:
	var config := ConfigFile.new()
	if FileAccess.file_exists(PATH) and config.load(PATH) != OK:
		config.clear()
	for key: String in DEFAULTS:
		_values[key] = _validated(key, config.get_value("settings", key, DEFAULTS[key]))


func set_preference(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	var validated: Variant = _validated(key, value)
	if _values[key] == validated:
		return
	_values[key] = validated
	if key == "fullscreen":
		_apply_window_mode()
	elif key == "shadows":
		for light in get_tree().get_nodes_in_group("shadow_casters"):
			_apply_light(light)
	save_settings()
	changed.emit()


func save_settings() -> void:
	var config := ConfigFile.new()
	for key: String in DEFAULTS:
		config.set_value("settings", key, _values[key])
	if config.save(PATH) != OK:
		push_warning("Could not save player settings.")


func _validated(key: String, value: Variant) -> Variant:
	if DEFAULTS[key] is bool:
		return value if value is bool else DEFAULTS[key]
	if value is not float and value is not int:
		return DEFAULTS[key]
	var number := float(value)
	var bounds := Vector2(MIN_FOV, MAX_FOV) if key == "field_of_view" else Vector2(MIN_SENSITIVITY, MAX_SENSITIVITY)
	if not is_finite(number) or number < bounds.x or number > bounds.y:
		return DEFAULTS[key]
	return number


func _apply_window_mode() -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.get_name() != "headless" and DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


func _apply_light(node: Node) -> void:
	if node is DirectionalLight3D and node.is_in_group("shadow_casters"):
		node.shadow_enabled = shadows
