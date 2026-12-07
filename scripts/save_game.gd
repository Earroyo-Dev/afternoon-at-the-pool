extends Node
## Persists encounter progress in user://save.cfg separately from player settings.

signal changed

enum LoadMode {
	NEW,
	CONTINUE,
}

const PATH := "user://save.cfg"
const AUTOTEST_PATH := "user://autotest_save.cfg"
const SAVE_VERSION := 1
const DEFAULT_STATE := "looking"
const VALID_STATES: PackedStringArray = ["looking", "carrying", "returned"]

var _save_path := PATH
var _isolated := false
var _encounters: Dictionary[String, String] = {}
var _pending_load_mode: LoadMode = LoadMode.NEW


func _ready() -> void:
	_resolve_save_path()
	if _isolated:
		_remove_save_file()
	load_save()


func _exit_tree() -> void:
	if _isolated:
		_remove_save_file()


func get_save_path() -> String:
	return _save_path


func load_save() -> void:
	_encounters.clear()
	if not FileAccess.file_exists(_save_path):
		return

	var config := ConfigFile.new()
	if config.load(_save_path) != OK:
		push_warning("Could not parse saved progress at %s; starting fresh." % _save_path)
		return

	var version: Variant = config.get_value("save", "version", -1)
	if version is not int or int(version) != SAVE_VERSION:
		push_warning("Unsupported save version in %s; starting fresh." % _save_path)
		return

	if not config.has_section("encounters"):
		return

	for key: String in config.get_section_keys("encounters"):
		var raw_state: Variant = config.get_value("encounters", key, DEFAULT_STATE)
		if raw_state is not String or not VALID_STATES.has(raw_state):
			push_warning("Ignoring invalid encounter state for '%s' in %s." % [key, _save_path])
			continue
		if raw_state != DEFAULT_STATE:
			_encounters[key] = raw_state


func has_save() -> bool:
	for state: String in _encounters.values():
		if state != DEFAULT_STATE:
			return true
	return false


func get_encounter_state(encounter_id: StringName) -> String:
	var key := String(encounter_id)
	if _encounters.has(key):
		return _encounters[key]
	return DEFAULT_STATE


func set_encounter_state(encounter_id: StringName, state: String) -> void:
	var key := String(encounter_id).strip_edges()
	if key.is_empty():
		push_warning("Ignoring empty encounter ID in SaveGame.")
		return
	if not VALID_STATES.has(state):
		push_warning("Ignoring invalid encounter state '%s' for '%s'." % [state, key])
		return

	var current := get_encounter_state(encounter_id)
	if current == state and (state == DEFAULT_STATE or FileAccess.file_exists(_save_path)):
		return

	if state == DEFAULT_STATE:
		_encounters.erase(key)
	else:
		_encounters[key] = state

	if has_save():
		_write_save()
	else:
		_remove_save_file()
	changed.emit()


func clear_save() -> void:
	var had_data := not _encounters.is_empty() or FileAccess.file_exists(_save_path)
	_encounters.clear()
	_remove_save_file()
	if had_data:
		changed.emit()


func prepare_new_swim() -> void:
	_pending_load_mode = LoadMode.NEW


func prepare_continue() -> void:
	_pending_load_mode = LoadMode.CONTINUE


func consume_load_mode() -> LoadMode:
	var mode := _pending_load_mode
	_pending_load_mode = LoadMode.NEW
	return mode


func _write_save() -> void:
	var config := ConfigFile.new()
	config.set_value("save", "version", SAVE_VERSION)
	for key: String in _encounters:
		config.set_value("encounters", key, _encounters[key])
	if config.save(_save_path) != OK:
		push_warning("Could not save progress to %s." % _save_path)


func _remove_save_file() -> void:
	if not FileAccess.file_exists(_save_path):
		return
	var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(_save_path))
	if err != OK:
		push_warning("Could not remove saved progress at %s." % _save_path)


func _resolve_save_path() -> void:
	var user_args := OS.get_cmdline_user_args()
	for arg in user_args:
		if arg.begins_with("--save-path="):
			var custom_path := arg.trim_prefix("--save-path=").strip_edges()
			if not custom_path.is_empty():
				_save_path = custom_path
				_isolated = false
				return
	if "--autotest" in user_args:
		_save_path = AUTOTEST_PATH
		_isolated = true
