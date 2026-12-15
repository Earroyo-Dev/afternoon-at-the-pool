extends Node
## Blends the pool's stereo beds and controls the shared underwater filter.

signal preparing_to_quit

const CROSSFADE_SECONDS := 0.35
const PAUSE_FADE_SECONDS := 0.16
const PAUSE_ATTENUATION_DB := 8.0
const CRICKETS_PEAK_DB := -14.0
const MINIMUM_GAIN := 0.0001
const AUDIO_DRAIN_MILLISECONDS := 120

var _world_bus := -1
var _submerged := false
var _quitting := false
var _underwater_mix := 0.0
var _attenuation_db := 0.0
var _evening_mix := 0.0
var _crickets: AudioStreamPlayer
var _atmosphere: Node

@onready var _surface: AudioStreamPlayer = $Surface
@onready var _underwater: AudioStreamPlayer = $Underwater


func _ready() -> void:
	# Stop the streams before the engine pauses its audio players on tree exit.
	_surface.tree_exiting.connect(_surface.stop)
	_underwater.tree_exiting.connect(_underwater.stop)
	_atmosphere = get_node_or_null("../PoolAtmosphere")
	_crickets = AudioStreamPlayer.new()
	_crickets.name = "EveningCrickets"
	_crickets.stream = load("res://assets/audio/evening_crickets.wav")
	_crickets.volume_db = -80.0
	_crickets.bus = &"Ambience"
	add_child(_crickets)
	_crickets.tree_exiting.connect(_crickets.stop)
	_crickets.play()
	_world_bus = AudioServer.get_bus_index(&"World")
	_set_world_filter(false)
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(quit_game)


func _exit_tree() -> void:
	_set_world_filter(false)
	get_tree().root.close_requested.disconnect(quit_game)
	get_tree().auto_accept_quit = true


## Give Godot's audio thread a chance to release the stopped streams on quit.
func quit_game(exit_code: int = 0) -> void:
	if _quitting:
		return
	_quitting = true
	set_process(false)
	var tree := get_tree()
	tree.root.gui_disable_input = true
	preparing_to_quit.emit()
	UiSounds.stop_cues()
	PoolMusic.stop_music()
	_surface.stop()
	_underwater.stop()
	if _crickets:
		_crickets.stop()
	# The mixer runs on wall time, independent of the current frame's delta.
	var drain_until := Time.get_ticks_msec() + AUDIO_DRAIN_MILLISECONDS
	while Time.get_ticks_msec() < drain_until:
		await tree.process_frame
	tree.quit(exit_code)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var submerged := camera != null and camera.global_position.y < Water.LEVEL
	if submerged != _submerged:
		_submerged = submerged
		_set_world_filter(submerged)

	var target_mix := 1.0 if submerged else 0.0
	var target_attenuation := PAUSE_ATTENUATION_DB if get_tree().paused else 0.0
	var target_evening := 0.0
	if _atmosphere and _atmosphere.has_method("get_evening_factor"):
		target_evening = float(_atmosphere.get_evening_factor())
	elif _atmosphere and _atmosphere.has_method("get_progress"):
		target_evening = smoothstep(0.55, 1.0, float(_atmosphere.get_progress()))
	var new_mix := move_toward(_underwater_mix, target_mix, delta / CROSSFADE_SECONDS)
	var new_attenuation := move_toward(_attenuation_db, target_attenuation, delta * PAUSE_ATTENUATION_DB / PAUSE_FADE_SECONDS)
	var new_evening := move_toward(_evening_mix, target_evening, delta * 0.8)
	if new_mix == _underwater_mix and new_attenuation == _attenuation_db and new_evening == _evening_mix:
		return

	_underwater_mix = new_mix
	_attenuation_db = new_attenuation
	_evening_mix = new_evening
	# Equal-power gains keep the blend even across two independent recordings.
	var angle := _underwater_mix * PI * 0.5
	var above_gain := cos(angle)
	_surface.volume_db = linear_to_db(maxf(above_gain, MINIMUM_GAIN)) - _attenuation_db
	_underwater.volume_db = linear_to_db(maxf(sin(angle), MINIMUM_GAIN)) - _attenuation_db
	if _crickets:
		var cricket_gain := above_gain * _evening_mix
		_crickets.volume_db = -80.0 if cricket_gain <= MINIMUM_GAIN else (linear_to_db(cricket_gain) + CRICKETS_PEAK_DB - _attenuation_db)


func get_crickets_db() -> float:
	return _crickets.volume_db if _crickets else -80.0


func _set_world_filter(enabled: bool) -> void:
	if _world_bus >= 0:
		AudioServer.set_bus_effect_enabled(_world_bus, 0, enabled)
