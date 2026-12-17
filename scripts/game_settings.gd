extends Node
## Player preferences shared by the title screen and gameplay.

signal changed

const PATH := "user://settings.cfg"
const MIN_SENSITIVITY := 0.001
const MAX_SENSITIVITY := 0.010
const MIN_GAMEPAD_SENSITIVITY := 1.0
const MAX_GAMEPAD_SENSITIVITY := 5.0
const MIN_FOV := 55.0
const MAX_FOV := 100.0
const MIN_TEXT_SCALE := 0.85
const MAX_TEXT_SCALE := 1.35
const SUPPORTED_LANGUAGES: PackedStringArray = ["en", "es"]
const SUPPORTED_TIME_OF_DAY: PackedStringArray = ["auto", "midday", "sunset", "night", "cycle"]
const SUPPORTED_WEATHER: PackedStringArray = ["sunny", "rain"]
const SUPPORTED_SWIMMER_STYLES: PackedStringArray = ["classic", "ocean", "coral", "mint", "lavender", "sunflower"]
const SWIMMER_STYLES := {
	"classic": {"label": "Classic", "suit": Color(0.85, 0.20, 0.25), "cap": Color(0.98, 0.85, 0.20)},
	"ocean": {"label": "Ocean", "suit": Color(0.14, 0.44, 0.82), "cap": Color(0.48, 0.92, 0.96)},
	"coral": {"label": "Coral", "suit": Color(0.96, 0.44, 0.36), "cap": Color(1.0, 0.94, 0.80)},
	"mint": {"label": "Mint", "suit": Color(0.18, 0.72, 0.62), "cap": Color(0.98, 0.86, 0.38)},
	"lavender": {"label": "Lavender", "suit": Color(0.56, 0.40, 0.82), "cap": Color(0.98, 0.72, 0.84)},
	"sunflower": {"label": "Sunflower", "suit": Color(0.95, 0.72, 0.14), "cap": Color(0.18, 0.52, 0.78)},
}
const TIME_OF_DAY_LABELS := {
	"auto": "Auto",
	"midday": "Midday",
	"sunset": "Sunset",
	"night": "Night",
	"cycle": "Live Cycle",
}
const WEATHER_LABELS := {
	"sunny": "Sunny",
	"rain": "Tropical Rain",
}
const VOLUME_BUSES := {
	"master_volume": &"Master",
	"music_volume": &"Music",
	"ambience_volume": &"Ambience",
	"effects_volume": &"Effects",
}
const DEFAULTS := {
	"mouse_sensitivity": 0.003,
	"gamepad_sensitivity": 2.5,
	"invert_look": false,
	"field_of_view": 70.0,
	"fullscreen": false,
	"shadows": true,
	"glint_assist": false,
	"master_volume": 0.8,
	"music_volume": 0.7,
	"ambience_volume": 0.8,
	"effects_volume": 0.8,
	"language": "en",
	"text_scale": 1.0,
	"time_of_day": "auto",
	"weather": "sunny",
	"minimap_enabled": true,
	"swimmer_style": "classic",
}

var _values := DEFAULTS.duplicate()

var mouse_sensitivity: float:
	get: return _values.mouse_sensitivity
var gamepad_sensitivity: float:
	get: return _values.gamepad_sensitivity
var invert_look: bool:
	get: return _values.invert_look
var field_of_view: float:
	get: return _values.field_of_view
var fullscreen: bool:
	get: return _values.fullscreen
var shadows: bool:
	get: return _values.shadows
var glint_assist: bool:
	get: return _values.glint_assist
var master_volume: float:
	get: return _values.master_volume
var music_volume: float:
	get: return _values.music_volume
var ambience_volume: float:
	get: return _values.ambience_volume
var effects_volume: float:
	get: return _values.effects_volume
var language: String:
	get: return _values.language
var text_scale: float:
	get: return _values.text_scale
var time_of_day: String:
	get: return _values.time_of_day
var weather: String:
	get: return _values.weather
var minimap_enabled: bool:
	get: return _values.minimap_enabled
var swimmer_style: String:
	get: return _values.swimmer_style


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
	for key: String in VOLUME_BUSES:
		_apply_volume(key)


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
	elif VOLUME_BUSES.has(key):
		_apply_volume(key)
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
	if DEFAULTS[key] is String:
		if value is not String:
			return DEFAULTS[key]
		match key:
			"language":
				return value if SUPPORTED_LANGUAGES.has(value) else DEFAULTS[key]
			"time_of_day":
				return value if SUPPORTED_TIME_OF_DAY.has(value) else DEFAULTS[key]
			"weather":
				return value if SUPPORTED_WEATHER.has(value) else DEFAULTS[key]
			"swimmer_style":
				return value if SUPPORTED_SWIMMER_STYLES.has(value) else DEFAULTS[key]
		return DEFAULTS[key]
	if value is not float and value is not int:
		return DEFAULTS[key]
	var number := float(value)
	var bounds: Vector2
	match key:
		"mouse_sensitivity":
			bounds = Vector2(MIN_SENSITIVITY, MAX_SENSITIVITY)
		"gamepad_sensitivity":
			bounds = Vector2(MIN_GAMEPAD_SENSITIVITY, MAX_GAMEPAD_SENSITIVITY)
		"field_of_view":
			bounds = Vector2(MIN_FOV, MAX_FOV)
		"text_scale":
			bounds = Vector2(MIN_TEXT_SCALE, MAX_TEXT_SCALE)
		_:
			bounds = Vector2(0.0, 1.0)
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


func _apply_volume(key: String) -> void:
	var bus := AudioServer.get_bus_index(VOLUME_BUSES[key])
	if bus < 0:
		return
	var volume: float = _values[key]
	if volume > 0.0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(volume))
	AudioServer.set_bus_mute(bus, volume == 0.0)
