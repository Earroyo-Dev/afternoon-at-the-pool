extends CanvasLayer
## Owns the pause state while the player is in the pool.

signal resumed
signal quit_requested

var _journal_opened_directly := false


func _ready() -> void:
	%ResumeButton.pressed.connect(_resume)
	%JournalButton.pressed.connect(_open_journal_from_pause)
	%JournalOverlay.closed.connect(_on_journal_closed)
	%ControlsButton.pressed.connect(_open_controls)
	%ControlsBackButton.pressed.connect(_close_controls)
	%SettingsButton.pressed.connect(_open_settings)
	%SettingsMenu.closed.connect(_return_from_settings)
	%QuitToTitleButton.pressed.connect(_quit_to_title)
	%QuitButton.pressed.connect(func() -> void: quit_requested.emit())


func _input(event: InputEvent) -> void:
	if %SettingsMenu.is_visible_in_tree():
		return
	if %JournalOverlay.is_visible_in_tree():
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") or event.is_action_pressed("journal"):
			get_viewport().set_input_as_handled()
			_close_journal()
		return
	if %ControlsOverlay.is_visible_in_tree():
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			_close_controls()
		return
	if not visible and event.is_action_pressed("journal"):
		get_viewport().set_input_as_handled()
		_open_journal_direct()
		return
	if event.is_action_pressed("pause") or (visible and event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if visible:
			_resume()
		else:
			_pause()


func _pause() -> void:
	_journal_opened_directly = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	%ControlsOverlay.hide()
	%JournalOverlay.hide()
	%Overlay.show()
	show()
	%ResumeButton.grab_focus()


func _resume() -> void:
	_journal_opened_directly = false
	%ControlsOverlay.hide()
	%JournalOverlay.hide()
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	resumed.emit()


func _open_journal_direct() -> void:
	_journal_opened_directly = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	%Overlay.hide()
	%ControlsOverlay.hide()
	show()
	_populate_and_open_journal()


func _open_journal_from_pause() -> void:
	_journal_opened_directly = false
	%Overlay.hide()
	%ControlsOverlay.hide()
	_populate_and_open_journal()


func _populate_and_open_journal() -> void:
	var host := get_parent()
	var entries: Array[Dictionary] = host.get_journal_entries() if host and host.has_method("get_journal_entries") else []
	var returned: int = host.get_returned_count() if host and host.has_method("get_returned_count") else 0
	var total: int = host.get_total_encounters() if host and host.has_method("get_total_encounters") else entries.size()
	%JournalOverlay.open(entries, returned, total)


func _close_journal() -> void:
	%JournalOverlay.hide()
	_on_journal_closed()


func _on_journal_closed() -> void:
	if _journal_opened_directly:
		_resume()
	else:
		%Overlay.show()
		%JournalButton.grab_focus()


func _open_controls() -> void:
	%Overlay.hide()
	%JournalOverlay.hide()
	%ControlsOverlay.show()
	%ControlsBackButton.grab_focus()


func _close_controls() -> void:
	%ControlsOverlay.hide()
	%Overlay.show()
	%ControlsButton.grab_focus()


func _open_settings() -> void:
	%Overlay.hide()
	%ControlsOverlay.hide()
	%JournalOverlay.hide()
	%SettingsMenu.open()


func _return_from_settings() -> void:
	%Overlay.show()
	%SettingsButton.grab_focus()


func _quit_to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
