extends Node
## Plays the poolside afternoon music loop continuously across scenes,
## softening gently underwater and ducking while paused or during chimes.

const STREAM_PATH := "res://assets/audio/music_afternoon.ogg"
const BASE_VOLUME_DB := -10.0
const UNDERWATER_ATTENUATION_DB := 2.5
const UNDERWATER_FADE_SECONDS := 0.35
const PAUSE_ATTENUATION_DB := 6.0
const PAUSE_FADE_SECONDS := 0.16
const CUE_DUCK_DB := 4.0
const CUE_DUCK_SECONDS := 1.8
const CUE_FADE_SECONDS := 0.20

var _music_bus := -1
var _submerged := false
var _stopped := false
var _radio_muted := false
var _underwater_db := 0.0
var _pause_db := 0.0
var _cue_duck_db := 0.0
var _cue_hold_remaining := 0.0
var _track: AudioStreamPlayer


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_music_bus = AudioServer.get_bus_index(&"Music")
	_set_underwater_filter(false)

	_track = AudioStreamPlayer.new()
	_track.name = "Track"
	_track.bus = &"Music"
	_track.volume_db = BASE_VOLUME_DB
	_track.stream = load(STREAM_PATH) as AudioStream
	_track.tree_exiting.connect(_track.stop)
	add_child(_track)
	if _track.stream != null:
		_track.play()


func _exit_tree() -> void:
	_set_underwater_filter(false)


func _process(delta: float) -> void:
	if _stopped:
		return
	var camera := get_viewport().get_camera_3d()
	var submerged := camera != null and camera.global_position.y < Water.LEVEL
	if submerged != _submerged:
		_submerged = submerged
		_set_underwater_filter(submerged)

	if _cue_hold_remaining > 0.0:
		_cue_hold_remaining = maxf(0.0, _cue_hold_remaining - delta)

	var target_underwater := UNDERWATER_ATTENUATION_DB if submerged else 0.0
	var target_pause := PAUSE_ATTENUATION_DB if get_tree().paused else 0.0
	var target_cue := CUE_DUCK_DB if _cue_hold_remaining > 0.0 else 0.0

	var new_underwater := move_toward(_underwater_db, target_underwater, delta * UNDERWATER_ATTENUATION_DB / UNDERWATER_FADE_SECONDS)
	var new_pause := move_toward(_pause_db, target_pause, delta * PAUSE_ATTENUATION_DB / PAUSE_FADE_SECONDS)
	var new_cue := move_toward(_cue_duck_db, target_cue, delta * CUE_DUCK_DB / CUE_FADE_SECONDS)

	if new_underwater == _underwater_db and new_pause == _pause_db and new_cue == _cue_duck_db:
		return

	_underwater_db = new_underwater
	_pause_db = new_pause
	_cue_duck_db = new_cue
	_track.volume_db = BASE_VOLUME_DB - _underwater_db - _pause_db - _cue_duck_db


func is_playing() -> bool:
	return _track != null and _track.playing and not _radio_muted


func set_radio_muted(muted: bool) -> void:
	_radio_muted = muted
	if _track != null:
		_track.stream_paused = _radio_muted


func is_radio_muted() -> bool:
	return _radio_muted


func get_track_volume_db() -> float:
	return _track.volume_db if _track != null else BASE_VOLUME_DB


## Gently dips the music while a short encounter chime plays.
func duck_for_cue(_cue: StringName = &"", duration: float = CUE_DUCK_SECONDS) -> void:
	if _stopped:
		return
	_cue_hold_remaining = maxf(_cue_hold_remaining, duration)


## Stops playback and prevents updates while the audio mixer drains on quit.
func stop_music() -> void:
	_stopped = true
	set_process(false)
	_set_underwater_filter(false)
	if _track != null:
		_track.stop()


func _set_underwater_filter(enabled: bool) -> void:
	if _music_bus >= 0:
		AudioServer.set_bus_effect_enabled(_music_bus, 0, enabled)
