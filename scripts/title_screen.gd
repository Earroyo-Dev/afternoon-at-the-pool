extends Node3D
## Title camera and menu over the same pool used for the encounter.

const POOL_SCENE := "res://scenes/main.tscn"
const LOOP_SECONDS := 60.0

var _phase := 0.0


func _ready() -> void:
	if "--autotest" in OS.get_cmdline_user_args():
		_start_game.call_deferred()
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_position_camera()
	%PlayButton.pressed.connect(_start_game)
	%SettingsButton.pressed.connect(_open_settings)
	%QuitButton.pressed.connect($PoolEnvironment/PoolAmbience.quit_game)
	%SettingsMenu.closed.connect(_return_from_settings)
	%PlayButton.grab_focus()


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * TAU / LOOP_SECONDS, TAU)
	_position_camera()


func _position_camera() -> void:
	var camera: Camera3D = $TitleCamera
	var angle := _phase + 0.72
	camera.position = Vector3(13.0 * cos(angle), 7.0 + 1.5 * sin(angle), 16.0 * sin(angle) - 3.0)
	camera.look_at(Vector3(0, 0, -4.0), Vector3.UP)


func _open_settings() -> void:
	%Card.hide()
	%SettingsMenu.open()


func _return_from_settings() -> void:
	%Card.show()
	%SettingsButton.grab_focus()


func _start_game() -> void:
	get_tree().change_scene_to_file(POOL_SCENE)
