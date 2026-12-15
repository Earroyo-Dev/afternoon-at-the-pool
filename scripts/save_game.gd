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
var _resort_quests: Dictionary[String, String] = {}
var _memories: Dictionary[String, bool] = {}
var _caught_fish: Dictionary[String, bool] = {}
var _best_scooter_time := 0.0
var _soccer_goals := 0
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
	_resort_quests.clear()
	_memories.clear()
	_caught_fish.clear()
	_best_scooter_time = 0.0
	_soccer_goals = 0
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

	if config.has_section("encounters"):
		for key: String in config.get_section_keys("encounters"):
			var raw_state: Variant = config.get_value("encounters", key, DEFAULT_STATE)
			if raw_state is not String or not VALID_STATES.has(raw_state):
				push_warning("Ignoring invalid encounter state for '%s' in %s." % [key, _save_path])
				continue
			if raw_state != DEFAULT_STATE:
				_encounters[key] = raw_state

	if config.has_section("memories"):
		for key: String in config.get_section_keys("memories"):
			var unlocked: Variant = config.get_value("memories", key, false)
			if unlocked is bool and bool(unlocked):
				_memories[key] = true

	if config.has_section("resort_quests"):
		for key: String in config.get_section_keys("resort_quests"):
			var raw_q: Variant = config.get_value("resort_quests", key, DEFAULT_STATE)
			if raw_q is String and VALID_STATES.has(raw_q) and raw_q != DEFAULT_STATE:
				_resort_quests[key] = raw_q

	if config.has_section("records"):
		var raw_time: Variant = config.get_value("records", "best_scooter_time", 0.0)
		if (raw_time is float or raw_time is int) and float(raw_time) > 0.0:
			_best_scooter_time = float(raw_time)
		var raw_goals: Variant = config.get_value("records", "soccer_goals", 0)
		if raw_goals is int and int(raw_goals) > 0:
			_soccer_goals = int(raw_goals)

	if config.has_section("fish"):
		for key: String in config.get_section_keys("fish"):
			var caught: Variant = config.get_value("fish", key, false)
			if caught is bool and bool(caught):
				_caught_fish[key] = true


func has_save() -> bool:
	for state: String in _encounters.values():
		if state != DEFAULT_STATE:
			return true
	for state: String in _resort_quests.values():
		if state != DEFAULT_STATE:
			return true
	if _best_scooter_time > 0.0 or _soccer_goals > 0 or not _caught_fish.is_empty():
		return true
	return not _memories.is_empty()


func has_memory(memory_id: StringName) -> bool:
	return _memories.get(String(memory_id), false)


func unlock_memory(memory_id: StringName) -> bool:
	var key := String(memory_id).strip_edges()
	if key.is_empty() or _memories.get(key, false):
		return false
	_memories[key] = true
	_write_save()
	changed.emit()
	return true


func get_unlocked_memories() -> PackedStringArray:
	var result: PackedStringArray = []
	for key: String in _memories:
		if _memories[key]:
			result.append(key)
	return result


func get_best_scooter_time() -> float:
	return _best_scooter_time


func record_scooter_time(seconds: float) -> bool:
	if seconds <= 0.0 or not is_finite(seconds):
		return false
	var is_record := _best_scooter_time <= 0.0 or seconds < _best_scooter_time
	if is_record:
		_best_scooter_time = seconds
		_write_save()
		changed.emit()
	return is_record


func get_soccer_goals() -> int:
	return _soccer_goals


func add_soccer_goal() -> int:
	_soccer_goals += 1
	_write_save()
	changed.emit()
	return _soccer_goals


func has_caught_fish(fish_id: StringName) -> bool:
	return _caught_fish.get(String(fish_id), false)


func record_caught_fish(fish_id: StringName) -> bool:
	var key := String(fish_id).strip_edges()
	if key.is_empty():
		return false
	var is_new: bool = not bool(_caught_fish.get(key, false))
	_caught_fish[key] = true
	_write_save()
	changed.emit()
	return is_new


func get_caught_fish() -> PackedStringArray:
	var list: PackedStringArray = []
	for key: String in _caught_fish:
		if _caught_fish[key]:
			list.append(key)
	return list


func get_encounter_state(encounter_id: StringName) -> String:
	var key := String(encounter_id)
	if _encounters.has(key):
		return _encounters[key]
	return DEFAULT_STATE


func get_resort_quest_state(quest_id: StringName) -> String:
	var key := String(quest_id)
	if _resort_quests.has(key):
		return _resort_quests[key]
	return DEFAULT_STATE


func set_resort_quest_state(quest_id: StringName, state: String) -> void:
	var key := String(quest_id).strip_edges()
	if key.is_empty() or not VALID_STATES.has(state):
		return
	var current := get_resort_quest_state(quest_id)
	if current == state and (state == DEFAULT_STATE or FileAccess.file_exists(_save_path)):
		return
	if state == DEFAULT_STATE:
		_resort_quests.erase(key)
	else:
		_resort_quests[key] = state
	if has_save():
		_write_save()
	else:
		_remove_save_file()
	changed.emit()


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
	var had_data := has_save() or FileAccess.file_exists(_save_path)
	_encounters.clear()
	_resort_quests.clear()
	_memories.clear()
	_caught_fish.clear()
	_best_scooter_time = 0.0
	_soccer_goals = 0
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
	for key: String in _resort_quests:
		config.set_value("resort_quests", key, _resort_quests[key])
	for key: String in _memories:
		if _memories[key]:
			config.set_value("memories", key, true)
	if _best_scooter_time > 0.0:
		config.set_value("records", "best_scooter_time", _best_scooter_time)
	if _soccer_goals > 0:
		config.set_value("records", "soccer_goals", _soccer_goals)
	for key: String in _caught_fish:
		if _caught_fish[key]:
			config.set_value("fish", key, true)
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
