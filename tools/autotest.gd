extends Node
## Plays through the discovery encounter with simulated input and saves a
## screenshot at each step. Run with:
##   godot --path . --always-on-top -- --autotest --shots=/some/folder
## Keep the window visible: a hidden window may stop drawing and stall the run.
## This replaces neither a human playtest nor the issue's acceptance checks.

var _shots_dir := "user://autotest"
var _approached := false

@onready var _main: Node3D = get_parent()
@onready var _bracelet: Node3D = _main.get_node("Bracelet")
@onready var _swimmer: CharacterBody3D = _main.get_node("Swimmer")
@onready var _rig: Node3D = _main.get_node("CameraRig")
@onready var _discovery_label: Label = _main.get_node("HUD/DiscoveryLabel")
@onready var _prompt_label: Label = _main.get_node("HUD/PromptLabel")
@onready var _carrying_label: Label = _main.get_node("HUD/CarryingLabel")


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots_dir = arg.trim_prefix("--shots=")
	DirAccess.make_dir_recursive_absolute(_shots_dir)
	_bracelet.swimmer_approached.connect(func() -> void: _approached = true)
	_run.call_deferred()


func _run() -> void:
	await _wait(1.0)
	await _shot("01_start_surface")

	await _hold(["move_forward"], 5.5)
	await _shot("02_surface_near_board")

	await _hold(["dive"], 0.35)
	await _shot("03_going_under")

	await _hold(["dive", "move_forward"], 0.8)
	await _hold(["dive"], 1.0)
	await _wait(0.6)
	await _shot("04_at_bracelet")
	if not _approached or _prompt_label.text == "" or _carrying_label.visible:
		push_error("Expected bracelet recognition prompt before pickup.")
		get_tree().quit(1)
		return
	if not await _check_pause():
		get_tree().quit(1)
		return

	# Tap interact twice rapidly to verify pickup and duplicate-press safety.
	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.2)
	await _shot("05_picked_up")
	if not _bracelet.is_collected() or _bracelet.visible or not _carrying_label.visible or _prompt_label.text != "":
		push_error("Bracelet pickup did not update floor and HUD state cleanly.")
		get_tree().quit(1)
		return

	_rig.pitch = 0.5
	await _wait(0.5)
	await _shot("05b_looking_up")

	_rig.pitch = -0.3
	await _hold(["rise"], 1.3)
	await _shot("06_coming_up")

	await _hold(["rise"], 1.5)
	await _wait(0.5)
	await _shot("07_resurfaced")

	print("AUTOTEST bracelet_recognized=%s picked_up=%s fps=%d" % [_approached, _bracelet.is_collected(), Engine.get_frames_per_second()])
	get_tree().quit()


## Exercise the pause action through the same input path as the player.
func _check_pause() -> bool:
	await _tap_action("pause")
	if not get_tree().paused:
		push_error("The pause action did not freeze the encounter.")
		return false
	var position_before := _swimmer.global_position
	await _wait(0.25)
	await _shot("04b_paused")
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
