extends Node
## Plays through the discovery encounter with simulated input and saves a
## screenshot at each step. Run with:
##   godot --path . --always-on-top -- --autotest --shots=/some/folder
## Keep the window visible: a hidden window may stop drawing and stall the run.
## This replaces neither a human playtest nor the issue's acceptance checks.

var _shots_dir := "user://autotest"
var _approached := false
var _swim_cues: Array[StringName] = []
var _encounter_cues: Array[StringName] = []

@onready var _main: Node3D = get_parent()
@onready var _bracelet: Node3D = _main.get_node("Bracelet")
@onready var _glint_audio: AudioStreamPlayer3D = _bracelet.get_node("GlintAudio")
@onready var _owner: Node3D = _main.get_node("PoolEnvironment/BraceletOwner")
@onready var _swimmer: CharacterBody3D = _main.get_node("Swimmer")
@onready var _rig: Node3D = _main.get_node("CameraRig")
@onready var _ambience: Node = _main.get_node("PoolEnvironment/PoolAmbience")
@onready var _ambience_surface: AudioStreamPlayer = _ambience.get_node("Surface")
@onready var _ambience_underwater: AudioStreamPlayer = _ambience.get_node("Underwater")
@onready var _discovery_label: Label = _main.get_node("HUD/DiscoveryLabel")
@onready var _prompt_label: Label = _main.get_node("HUD/PromptLabel")
@onready var _carrying_label: Label = _main.get_node("HUD/CarryingLabel")
@onready var _encounter_complete: Control = _main.get_node("HUD/EncounterComplete")


func _ready() -> void:
	# Mouse motion on the desktop must not steer the automated swim.
	_rig.set_process_unhandled_input(false)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots_dir = arg.trim_prefix("--shots=")
	DirAccess.make_dir_recursive_absolute(_shots_dir)
	_bracelet.swimmer_approached.connect(func() -> void: _approached = true)
	_swimmer.get_node("SwimmerAudio").cue_played.connect(func(cue: StringName) -> void: _swim_cues.append(cue))
	_main.encounter_cue_played.connect(func(cue: StringName) -> void: _encounter_cues.append(cue))
	_run.call_deferred()


func _run() -> void:
	if not _check_audio_settings():
		_ambience.quit_game(1)
		return
	if SaveGame.has_save() or SaveGame.get_encounter_state(&"fish_bracelet") != "looking":
		push_error("Expected autotest to start with no saved progress.")
		_ambience.quit_game(1)
		return
	await _wait(1.0)
	if not _check_ambience("01_start_surface", false):
		_ambience.quit_game(1)
		return
	if not _swim_cues.is_empty():
		push_error("Expected the stationary swimmer to start without an effects cue.")
		_ambience.quit_game(1)
		return
	await _shot("01_start_surface")

	# Swim at the surface to the girl beside the diving board for her hint.
	await _hold(["move_forward"], 5.5)
	await _hold(["move_forward", "move_left"], 1.35)
	await _hold(["move_forward"], 0.75)
	await _wait(0.25)
	if not _swim_cues.has(&"stroke"):
		push_error("Expected strokes during the surface swim.")
		_ambience.quit_game(1)
		return
	await _shot("02_owner_hint")
	if not _owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "It slipped off when I jumped in.":
		push_error("Expected poolside owner hint at surface before pickup, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return

	# Steer back-right toward the center lane under the diving board and dive.
	await _hold(["move_back", "move_right"], 1.25)
	await _hold(["dive"], 0.35)
	await _shot("03_going_under")

	await _hold(["dive", "move_forward"], 0.65)
	await _hold(["dive"], 1.1)
	await _wait(0.6)
	if not _check_ambience("04_at_bracelet", true):
		_ambience.quit_game(1)
		return
	if _swim_cues.count(&"dive") != 1 or _swim_cues.has(&"resurface"):
		push_error("Expected one dive splash before reaching the bracelet.")
		_ambience.quit_game(1)
		return
	if not _glint_audio.playing:
		push_error("Expected Bracelet/GlintAudio to play while approaching the bracelet.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST audio 04_at_bracelet_glint playing=%s" % _glint_audio.playing)
	await _shot("04_at_bracelet")
	if not _approached or _prompt_label.text == "" or _carrying_label.visible:
		push_error("Expected bracelet recognition prompt before pickup.")
		_ambience.quit_game(1)
		return
	if not await _check_pause():
		_ambience.quit_game(1)
		return

	# Tap interact twice rapidly to verify pickup and duplicate-press safety.
	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.2)
	await _shot("05_picked_up")
	if not _bracelet.is_collected() or _bracelet.visible or not _carrying_label.visible or _prompt_label.text != "":
		push_error("Bracelet pickup did not update floor and HUD state cleanly.")
		_ambience.quit_game(1)
		return
	if _glint_audio.playing or _encounter_cues.count(&"pickup") != 1:
		push_error("Expected glint audio to stop and pickup chime to play once, got playing=%s count=%d" % [
			_glint_audio.playing, _encounter_cues.count(&"pickup"),
		])
		_ambience.quit_game(1)
		return
	if not _check_saved_state("carrying"):
		_ambience.quit_game(1)
		return
	if PoolMusic.get_track_volume_db() > PoolMusic.BASE_VOLUME_DB - PoolMusic.UNDERWATER_ATTENUATION_DB - 2.0:
		push_error("Expected PoolMusic to duck briefly on pickup chime, got %.2f dB." % PoolMusic.get_track_volume_db())
		_ambience.quit_game(1)
		return
	print("AUTOTEST audio 05_picked_up glint_playing=%s pickup_cues=%d music_db=%.1f" % [
		_glint_audio.playing, _encounter_cues.count(&"pickup"), PoolMusic.get_track_volume_db(),
	])

	_rig.pitch = -0.3
	await _hold(["rise"], 1.3)
	await _shot("05b_coming_up")

	await _hold(["rise"], 1.5)
	await _hold(["move_forward", "move_left"], 1.25)
	await _hold(["move_forward"], 0.5)
	await _wait(0.3)
	if not _check_ambience("06_owner_carrying", false):
		_ambience.quit_game(1)
		return
	if _swim_cues.count(&"resurface") != 1 or not _swim_cues.has(&"bubbles"):
		push_error("Expected an underwater bubble cue and one surfacing splash.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST swimmer_audio strokes=%d dive=%d bubbles=%d resurface=%d" % [
		_swim_cues.count(&"stroke"), _swim_cues.count(&"dive"),
		_swim_cues.count(&"bubbles"), _swim_cues.count(&"resurface"),
	])
	await _shot("06_owner_carrying")
	if not _owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "Did you find my fish?" or _prompt_label.text == "" or not _carrying_label.visible:
		push_error("Expected carrying dialogue and handover prompt beside owner, got: '%s' / '%s'" % [_discovery_label.text, _prompt_label.text])
		_ambience.quit_game(1)
		return

	# Tap interact twice rapidly to hand over the bracelet and check duplicate-press safety.
	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.35)
	await _shot("07_bracelet_returned")
	if not _owner.has_bracelet_returned() or _carrying_label.visible or _prompt_label.text != "" or _discovery_label.text == "":
		push_error("Bracelet handover did not update owner reaction and HUD state cleanly.")
		_ambience.quit_game(1)
		return
	if _encounter_cues.count(&"return") != 1 or _encounter_cues.count(&"complete") != 0:
		push_error("Expected one return chime and no completion flourish yet.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state("returned"):
		_ambience.quit_game(1)
		return

	# Pause during the reaction beat and confirm the completion card waits while paused.
	await _tap_action("pause")
	if not get_tree().paused:
		push_error("Pause failed during post-return reaction beat.")
		_ambience.quit_game(1)
		return
	await _wait(1.6)
	if _encounter_complete.visible or _encounter_cues.count(&"complete") != 0:
		push_error("EncounterComplete timer or flourish ran while paused.")
		_ambience.quit_game(1)
		return
	await _tap_action("pause")

	await _wait(1.7)
	await _shot("08_encounter_complete")
	var return_button: Button = _encounter_complete.get_node("%ReturnToTitleButton")
	if not _encounter_complete.visible or not return_button.has_focus():
		push_error("EncounterComplete card did not open with ReturnToTitleButton focused.")
		_ambience.quit_game(1)
		return
	if _encounter_cues.count(&"complete") != 1:
		push_error("Expected completion flourish once when EncounterComplete opened, got %d" % _encounter_cues.count(&"complete"))
		_ambience.quit_game(1)
		return
	print("AUTOTEST audio 08_encounter_complete pickup=%d return=%d complete=%d" % [
		_encounter_cues.count(&"pickup"),
		_encounter_cues.count(&"return"),
		_encounter_cues.count(&"complete"),
	])

	print("AUTOTEST bracelet_recognized=%s picked_up=%s bracelet_returned=%s encounter_complete=%s fps=%d" % [
		_approached,
		_bracelet.is_collected(),
		_owner.has_bracelet_returned(),
		_encounter_complete.visible,
		Engine.get_frames_per_second(),
	])
	_ambience.quit_game()


## Check that SaveGame persisted the expected state on its isolated save path.
func _check_saved_state(expected: String) -> bool:
	if not SaveGame.has_save() or SaveGame.get_encounter_state(&"fish_bracelet") != expected:
		push_error("Expected SaveGame state '%s', got '%s'." % [expected, SaveGame.get_encounter_state(&"fish_bracelet")])
		return false
	var cfg := ConfigFile.new()
	var save_path := SaveGame.get_save_path()
	if cfg.load(save_path) != OK or cfg.get_value("save", "version", -1) != SaveGame.SAVE_VERSION or cfg.get_value("encounters", "fish_bracelet", "") != expected:
		push_error("Unexpected save file contents at %s for state '%s'." % [save_path, expected])
		return false
	print("AUTOTEST save fish_bracelet=%s path=%s" % [expected, save_path])
	return true


## Check the loaded settings without writing to the player's preferences.
func _check_audio_settings() -> bool:
	var sends := {&"World": &"Master", &"Ambience": &"World", &"Effects": &"World", &"UI": &"Master", &"Music": &"Master"}
	for bus_name: StringName in sends:
		var bus := AudioServer.get_bus_index(bus_name)
		if bus < 0 or AudioServer.get_bus_send(bus) != sends[bus_name]:
			push_error("Unexpected routing for the %s audio bus." % bus_name)
			return false

	var world := AudioServer.get_bus_index(&"World")
	if AudioServer.get_bus_effect_count(world) != 1 or AudioServer.get_bus_effect(world, 0) is not AudioEffectLowPassFilter:
		push_error("Expected an underwater low-pass filter on the World bus.")
		return false
	if AudioServer.is_bus_effect_enabled(world, 0):
		push_error("Expected an open sound at the start of the swim.")
		return false

	var music := AudioServer.get_bus_index(&"Music")
	if AudioServer.get_bus_effect_count(music) != 1 or AudioServer.get_bus_effect(music, 0) is not AudioEffectLowPassFilter:
		push_error("Expected an underwater low-pass filter on the Music bus.")
		return false
	if AudioServer.is_bus_effect_enabled(music, 0):
		push_error("Expected an open music tone at the start of the swim.")
		return false
	if not PoolMusic.is_playing():
		push_error("Expected PoolMusic to be playing at startup.")
		return false

	var volumes := {
		&"Master": GameSettings.master_volume,
		&"Music": GameSettings.music_volume,
		&"Ambience": GameSettings.ambience_volume,
		&"Effects": GameSettings.effects_volume,
	}
	for bus_name: StringName in volumes:
		var bus := AudioServer.get_bus_index(bus_name)
		var volume: float = volumes[bus_name]
		if bus < 0 or AudioServer.is_bus_mute(bus) != (volume == 0.0):
			push_error("Unexpected mute state for the %s audio bus." % bus_name)
			return false
		if volume > 0.0 and not is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(volume)):
			push_error("Unexpected volume for the %s audio bus." % bus_name)
			return false
	print("AUTOTEST audio settings master=%.2f music=%.2f ambience=%.2f effects=%.2f routing=ok" % [
		GameSettings.master_volume, GameSettings.music_volume, GameSettings.ambience_volume, GameSettings.effects_volume,
	])
	return true


func _check_ambience(step: String, underwater: bool, paused: bool = false) -> bool:
	var world := AudioServer.get_bus_index(&"World")
	if AudioServer.is_bus_effect_enabled(world, 0) != underwater:
		push_error("Unexpected underwater filter state at %s." % step)
		return false

	var music := AudioServer.get_bus_index(&"Music")
	if AudioServer.is_bus_effect_enabled(music, 0) != underwater:
		push_error("Unexpected music underwater filter state at %s." % step)
		return false
	if not PoolMusic.is_playing():
		push_error("Expected PoolMusic to stay playing at %s." % step)
		return false
	var expected_music_db: float = PoolMusic.BASE_VOLUME_DB \
		- (PoolMusic.UNDERWATER_ATTENUATION_DB if underwater else 0.0) \
		- (PoolMusic.PAUSE_ATTENUATION_DB if paused else 0.0)
	if absf(PoolMusic.get_track_volume_db() - expected_music_db) > 0.2:
		push_error("Unexpected music attenuation at %s: got %.2f dB, expected %.2f dB." % [
			step, PoolMusic.get_track_volume_db(), expected_music_db,
		])
		return false

	var dominant := _ambience_underwater if underwater else _ambience_surface
	var quiet := _ambience_surface if underwater else _ambience_underwater
	if not dominant.playing or not quiet.playing or dominant.stream_paused or quiet.stream_paused:
		push_error("Expected both ambience loops to keep playing at %s." % step)
		return false
	var expected_gain := -8.0 if paused else 0.0
	if absf(dominant.volume_db - expected_gain) > 0.1 or quiet.volume_db > -60.0:
		push_error("Unexpected ambience mix or pause attenuation at %s." % step)
		return false

	print("AUTOTEST audio %s underwater=%s ambience_db=%.1f music_db=%.1f" % [
		step, underwater, dominant.volume_db, PoolMusic.get_track_volume_db(),
	])
	return true


## Exercise the pause action through the same input path as the player.
func _check_pause() -> bool:
	await _tap_action("pause")
	if not get_tree().paused:
		push_error("The pause action did not freeze the encounter.")
		return false
	var position_before := _swimmer.global_position
	var cues_before := _swim_cues.size()
	await _wait(0.25)
	if not _check_ambience("04b_paused", true, true):
		return false
	await _shot("04b_paused")
	if _swim_cues.size() != cues_before:
		push_error("A swimmer cue played while paused.")
		return false
	if not _swimmer.global_position.is_equal_approx(position_before):
		push_error("The swimmer moved while paused.")
		return false
	await _tap_action("pause")
	if get_tree().paused:
		push_error("The pause action did not resume the encounter.")
		return false
	return true


func _tap_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event, true)
	await get_tree().process_frame
	event.pressed = false
	get_viewport().push_input(event, true)
	await get_tree().process_frame


func _hold(actions: Array, seconds: float) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait(seconds)
	for action in actions:
		Input.action_release(action)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := _shots_dir.path_join(name + ".png")
	get_viewport().get_texture().get_image().save_png(path)
	var camera_y: float = _rig.camera.global_position.y
	print("AUTOTEST %s swimmer=%s camera_y=%.2f" % [name, _swimmer.global_position, camera_y])
