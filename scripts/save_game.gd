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
const VALID_PAINTS: PackedStringArray = ["mint", "coral", "pineapple", "neon"]
const VALID_CABANA_THEMES: PackedStringArray = ["sunset_gold", "ocean_breeze", "neon_party"]

var _save_path := PATH
var _isolated := false
var _encounters: Dictionary[String, String] = {}
var _resort_quests: Dictionary[String, String] = {}
var _memories: Dictionary[String, bool] = {}
var _caught_fish: Dictionary[String, bool] = {}
var _marine_sightings: Dictionary[String, bool] = {}
var _sandcastles: Dictionary[String, int] = {}
var _collected_shells: Dictionary[String, bool] = {}
var _shop_unlocked: Dictionary[String, bool] = {}
var _best_scooter_time := 0.0
var _soccer_goals := 0
var _shell_balance := 0
var _hat_equipped := false
var _sunglasses_equipped := false
var _pet_equipped := false
var _scooter_paint := "mint"
var _cabana_theme := "sunset_gold"
var _cave_chest_opened := false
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
	_marine_sightings.clear()
	_sandcastles.clear()
	_collected_shells.clear()
	_shop_unlocked.clear()
	_best_scooter_time = 0.0
	_soccer_goals = 0
	_shell_balance = 0
	_hat_equipped = false
	_sunglasses_equipped = false
	_pet_equipped = false
	_scooter_paint = "mint"
	_cabana_theme = "sunset_gold"
	_cave_chest_opened = false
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
		_cave_chest_opened = bool(config.get_value("records", "cave_chest_opened", false))

	if config.has_section("fish"):
		for key: String in config.get_section_keys("fish"):
			var caught: Variant = config.get_value("fish", key, false)
			if caught is bool and bool(caught):
				_caught_fish[key] = true

	if config.has_section("marine"):
		for key: String in config.get_section_keys("marine"):
			var seen: Variant = config.get_value("marine", key, false)
			if seen is bool and bool(seen):
				_marine_sightings[key] = true

	if config.has_section("sandcastles"):
		for key: String in config.get_section_keys("sandcastles"):
			var st: Variant = config.get_value("sandcastles", key, 0)
			if st is int and int(st) > 0:
				_sandcastles[key] = clampi(int(st), 0, 3)

	if config.has_section("shells"):
		var raw_bal: Variant = config.get_value("shells", "balance", 0)
		if raw_bal is int and int(raw_bal) >= 0:
			_shell_balance = int(raw_bal)
		for key: String in config.get_section_keys("shells"):
			if key == "balance":
				continue
			var picked: Variant = config.get_value("shells", key, false)
			if picked is bool and bool(picked):
				_collected_shells[key] = true

	if config.has_section("shop"):
		_hat_equipped = bool(config.get_value("shop", "hat_equipped", false))
		_sunglasses_equipped = bool(config.get_value("shop", "sunglasses_equipped", false))
		_pet_equipped = bool(config.get_value("shop", "pet_equipped", false))
		var raw_paint: Variant = config.get_value("shop", "scooter_paint", "mint")
		if raw_paint is String and VALID_PAINTS.has(raw_paint):
			_scooter_paint = raw_paint
		var raw_theme: Variant = config.get_value("shop", "cabana_theme", "sunset_gold")
		if raw_theme is String and VALID_CABANA_THEMES.has(raw_theme):
			_cabana_theme = raw_theme
		for key: String in config.get_section_keys("shop"):
			if key in ["hat_equipped", "sunglasses_equipped", "pet_equipped", "scooter_paint", "cabana_theme"]:
				continue
			var unl: Variant = config.get_value("shop", key, false)
			if unl is bool and bool(unl):
				_shop_unlocked[key] = true


func has_save() -> bool:
	for state: String in _encounters.values():
		if state != DEFAULT_STATE:
			return true
	for state: String in _resort_quests.values():
		if state != DEFAULT_STATE:
			return true
	if _best_scooter_time > 0.0 or _soccer_goals > 0 or _cave_chest_opened or not _caught_fish.is_empty() or not _marine_sightings.is_empty() or not _sandcastles.is_empty():
		return true
	if _shell_balance > 0 or not _collected_shells.is_empty() or not _shop_unlocked.is_empty():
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


func has_marine_sighting(wonder_id: StringName) -> bool:
	return bool(_marine_sightings.get(String(wonder_id), false))


func record_marine_sighting(wonder_id: StringName) -> bool:
	var key := String(wonder_id).strip_edges()
	if key.is_empty() or bool(_marine_sightings.get(key, false)):
		return false
	_marine_sightings[key] = true
	_write_save()
	changed.emit()
	return true


func get_marine_sightings() -> PackedStringArray:
	var list: PackedStringArray = []
	for key: String in _marine_sightings:
		if _marine_sightings[key]:
			list.append(key)
	return list


func get_sandcastle_stage(spot_id: StringName) -> int:
	return int(_sandcastles.get(String(spot_id), 0))


func set_sandcastle_stage(spot_id: StringName, stage: int) -> void:
	var key := String(spot_id).strip_edges()
	if key.is_empty():
		return
	var clamped := clampi(stage, 0, 3)
	if clamped == 0:
		_sandcastles.erase(key)
	else:
		_sandcastles[key] = clamped
	_write_save()
	changed.emit()


func get_shells() -> int:
	return _shell_balance


func add_shells(amount: int) -> int:
	if amount <= 0:
		return _shell_balance
	_shell_balance += amount
	_write_save()
	changed.emit()
	return _shell_balance


func is_shell_collected(shell_id: StringName) -> bool:
	return bool(_collected_shells.get(String(shell_id), false))


func collect_shell_pickup(shell_id: StringName, value: int = 1) -> bool:
	var key := String(shell_id).strip_edges()
	if key.is_empty() or bool(_collected_shells.get(key, false)):
		return false
	_collected_shells[key] = true
	_shell_balance += maxi(1, value)
	_write_save()
	changed.emit()
	return true


func is_shop_unlocked(item_id: StringName) -> bool:
	var key := String(item_id)
	if key == "scooter_mint" or key == "cabana_sunset_gold":
		return true
	return bool(_shop_unlocked.get(key, false))


func buy_shop_item(item_id: StringName, cost: int) -> bool:
	var key := String(item_id).strip_edges()
	if key.is_empty() or is_shop_unlocked(item_id):
		return false
	if _shell_balance < cost:
		return false
	_shell_balance -= maxi(0, cost)
	_shop_unlocked[key] = true
	_write_save()
	changed.emit()
	return true


func is_hat_equipped() -> bool:
	return _hat_equipped and is_shop_unlocked(&"sun_hat")


func set_hat_equipped(enabled: bool) -> void:
	if enabled and not is_shop_unlocked(&"sun_hat"):
		return
	_hat_equipped = enabled
	_write_save()
	changed.emit()


func is_sunglasses_equipped() -> bool:
	return _sunglasses_equipped and is_shop_unlocked(&"sunglasses")


func set_sunglasses_equipped(enabled: bool) -> void:
	if enabled and not is_shop_unlocked(&"sunglasses"):
		return
	_sunglasses_equipped = enabled
	_write_save()
	changed.emit()


func is_pet_equipped() -> bool:
	return _pet_equipped and is_shop_unlocked(&"crab_pet")


func set_pet_equipped(enabled: bool) -> void:
	if enabled and not is_shop_unlocked(&"crab_pet"):
		return
	_pet_equipped = enabled
	_write_save()
	changed.emit()


func get_cabana_theme() -> String:
	if VALID_CABANA_THEMES.has(_cabana_theme) and is_shop_unlocked(StringName("cabana_" + _cabana_theme)):
		return _cabana_theme
	return "sunset_gold"


func set_cabana_theme(theme_id: String) -> void:
	if not VALID_CABANA_THEMES.has(theme_id):
		return
	if not is_shop_unlocked(StringName("cabana_" + theme_id)):
		return
	_cabana_theme = theme_id
	_write_save()
	changed.emit()


func get_scooter_paint() -> String:
	if VALID_PAINTS.has(_scooter_paint) and is_shop_unlocked(StringName("scooter_" + _scooter_paint)):
		return _scooter_paint
	return "mint"


func is_cave_chest_opened() -> bool:
	return _cave_chest_opened


func set_cave_chest_opened(opened: bool) -> void:
	if _cave_chest_opened == opened:
		return
	_cave_chest_opened = opened
	_write_save()
	changed.emit()


func set_scooter_paint(paint_id: String) -> void:
	if not VALID_PAINTS.has(paint_id):
		return
	if not is_shop_unlocked(StringName("scooter_" + paint_id)):
		return
	_scooter_paint = paint_id
	_write_save()
	changed.emit()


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
	_marine_sightings.clear()
	_sandcastles.clear()
	_collected_shells.clear()
	_shop_unlocked.clear()
	_best_scooter_time = 0.0
	_soccer_goals = 0
	_shell_balance = 0
	_hat_equipped = false
	_sunglasses_equipped = false
	_pet_equipped = false
	_scooter_paint = "mint"
	_cabana_theme = "sunset_gold"
	_cave_chest_opened = false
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
	if _cave_chest_opened:
		config.set_value("records", "cave_chest_opened", true)
	for key: String in _caught_fish:
		if _caught_fish[key]:
			config.set_value("fish", key, true)
	for key: String in _marine_sightings:
		if _marine_sightings[key]:
			config.set_value("marine", key, true)
	for key: String in _sandcastles:
		if _sandcastles[key] > 0:
			config.set_value("sandcastles", key, _sandcastles[key])
	if _shell_balance > 0 or not _collected_shells.is_empty():
		config.set_value("shells", "balance", _shell_balance)
		for key: String in _collected_shells:
			if _collected_shells[key]:
				config.set_value("shells", key, true)
	if not _shop_unlocked.is_empty() or _hat_equipped or _sunglasses_equipped or _pet_equipped or _scooter_paint != "mint" or _cabana_theme != "sunset_gold":
		config.set_value("shop", "hat_equipped", _hat_equipped)
		config.set_value("shop", "sunglasses_equipped", _sunglasses_equipped)
		config.set_value("shop", "pet_equipped", _pet_equipped)
		config.set_value("shop", "scooter_paint", _scooter_paint)
		config.set_value("shop", "cabana_theme", _cabana_theme)
		for key: String in _shop_unlocked:
			if _shop_unlocked[key]:
				config.set_value("shop", key, true)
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
