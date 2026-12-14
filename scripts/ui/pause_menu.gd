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
	GameSettings.changed.connect(_refresh_locale)
	_refresh_locale()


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


func _refresh_locale() -> void:
	$Overlay/Center/Card/Buttons/Heading.text = Locale.t("Paused")
	%ResumeButton.text = Locale.t("Resume")
	%JournalButton.text = Locale.t("Journal")
	%ControlsButton.text = Locale.t("Controls")
	%SettingsButton.text = Locale.t("Settings")
	%QuitToTitleButton.text = Locale.t("Quit to title")
	%QuitButton.text = Locale.t("Quit game")

	$ControlsOverlay/Center/Card/Content/Heading.text = Locale.t("Controls")
	var grid := $ControlsOverlay/Center/Card/Content/Grid
	grid.get_node("ColAction").text = Locale.t("Action")
	grid.get_node("ColKeyboard").text = Locale.t("Keyboard & mouse")
	grid.get_node("ColGamepad").text = Locale.t("Gamepad")
	grid.get_node("R1A").text = Locale.t("Swim")
	grid.get_node("R1K").text = Locale.t("WASD or arrow keys")
	grid.get_node("R1G").text = Locale.t("Left stick")
	grid.get_node("R2A").text = Locale.t("Look around")
	grid.get_node("R2K").text = Locale.t("Mouse")
	grid.get_node("R2G").text = Locale.t("Right stick")
	grid.get_node("R3A").text = Locale.t("Dive")
	grid.get_node("R3K").text = Locale.t("Ctrl or C")
	grid.get_node("R3G").text = Locale.t("B or right trigger")
	grid.get_node("R4A").text = Locale.t("Rise")
	grid.get_node("R4K").text = Locale.t("Space")
	grid.get_node("R4G").text = Locale.t("A")
	grid.get_node("R5A").text = Locale.t("Interact")
	grid.get_node("R6A").text = Locale.t("Journal")
	grid.get_node("R7A").text = Locale.t("Pause / resume")
	%ControlsBackButton.text = Locale.t("Back")
