extends CanvasLayer
## Owns the pause state while the player is in the pool.

signal resumed
signal quit_requested

func _ready() -> void:
	%ResumeButton.pressed.connect(_resume)
	%SettingsButton.pressed.connect(_open_settings)
	%SettingsMenu.closed.connect(_return_from_settings)
	%QuitToTitleButton.pressed.connect(_quit_to_title)
	%QuitButton.pressed.connect(func() -> void: quit_requested.emit())


func _input(event: InputEvent) -> void:
	if %SettingsMenu.is_visible_in_tree():
		return
	if event.is_action_pressed("pause") or (visible and event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if visible:
			_resume()
		else:
			_pause()


func _pause() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	%ResumeButton.grab_focus()


func _resume() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	resumed.emit()


func _open_settings() -> void:
	%Overlay.hide()
	%SettingsMenu.open()


func _return_from_settings() -> void:
	%Overlay.show()
	%SettingsButton.grab_focus()


func _quit_to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
