extends CanvasLayer
## Owns the pause state while the player is in the pool.

signal resumed
signal quit_requested
signal photo_mode_changed(active: bool)
signal photo_saved

const PHOTO_HINT_KEY := "Mouse / Right stick: orbit    Scroll: zoom    Space / F12: photo    H: hide hint    Esc / B: back"

var _journal_opened_directly := false
var _photo_mode := false
var _capturing_photo := false
var _toast_remaining := 0.0


func _ready() -> void:
	%ResumeButton.pressed.connect(_resume)
	%JournalButton.pressed.connect(_open_journal_from_pause)
	%JournalOverlay.closed.connect(_on_journal_closed)
	%PhotoModeButton.pressed.connect(enter_photo_mode)
	%ControlsButton.pressed.connect(_open_controls)
	%ControlsBackButton.pressed.connect(_close_controls)
	%SettingsButton.pressed.connect(_open_settings)
	%SettingsMenu.closed.connect(_return_from_settings)
	%QuitToTitleButton.pressed.connect(_quit_to_title)
	%QuitButton.pressed.connect(func() -> void: quit_requested.emit())
	GameSettings.changed.connect(_refresh_locale)
	_refresh_locale()


func _process(delta: float) -> void:
	if _toast_remaining > 0.0:
		_toast_remaining = maxf(0.0, _toast_remaining - delta)
		if _toast_remaining == 0.0:
			%PhotoToast.hide()


func is_in_photo_mode() -> bool:
	return _photo_mode


func enter_photo_mode() -> void:
	if _photo_mode:
		return
	_photo_mode = true
	%Overlay.hide()
	%ControlsOverlay.hide()
	%JournalOverlay.hide()
	%PhotoHint.show()
	%PhotoToast.hide()
	%PhotoOverlay.show()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	photo_mode_changed.emit(true)


func exit_photo_mode() -> void:
	if not _photo_mode:
		return
	_photo_mode = false
	_toast_remaining = 0.0
	%PhotoOverlay.hide()
	%PhotoToast.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	photo_mode_changed.emit(false)
	%Overlay.show()
	%PhotoModeButton.grab_focus()


func _input(event: InputEvent) -> void:
	if _photo_mode:
		if _capturing_photo:
			return
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			exit_photo_mode()
			return
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode == KEY_H:
				get_viewport().set_input_as_handled()
				%PhotoHint.visible = not %PhotoHint.visible
				return
			if event.physical_keycode == KEY_F12 or event.physical_keycode == KEY_SPACE:
				get_viewport().set_input_as_handled()
				_capture_photo()
				return
		elif event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			_capture_photo()
			return
		return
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
	var memories: Array[Dictionary] = host.get_memory_entries() if host and host.has_method("get_memory_entries") else []
	var resort_entries: Array[Dictionary] = host.get_resort_journal_entries() if host and host.has_method("get_resort_journal_entries") else []
	var resort_records: Array[Dictionary] = host.get_resort_records() if host and host.has_method("get_resort_records") else []
	var returned: int = host.get_returned_count() if host and host.has_method("get_returned_count") else 0
	var total: int = host.get_total_encounters() if host and host.has_method("get_total_encounters") else entries.size()
	%JournalOverlay.open(entries, returned, total, memories, resort_entries, resort_records)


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
	if _photo_mode:
		exit_photo_mode()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


func _capture_photo() -> void:
	_capturing_photo = true
	var hint_was_visible: bool = %PhotoHint.visible
	%PhotoHint.hide()
	%PhotoToast.hide()
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var saved := _save_photo_image(image)
	if saved:
		photo_saved.emit()
	%PhotoHint.visible = hint_was_visible
	%PhotoToast.text = Locale.t("Photo saved!") if saved else Locale.t("Could not save photo.")
	%PhotoToast.show()
	_toast_remaining = 2.0
	_capturing_photo = false


func _save_photo_image(image: Image) -> bool:
	var pictures_dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var folder := pictures_dir.path_join("Afternoon at the Pool") if not pictures_dir.is_empty() else ProjectSettings.globalize_path("user://screenshots")
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		folder = ProjectSettings.globalize_path("user://screenshots")
		DirAccess.make_dir_recursive_absolute(folder)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var path := folder.path_join("pool_%s.png" % stamp)
	return image.save_png(path) == OK


func _refresh_locale() -> void:
	$Overlay/Center/Card/Buttons/Heading.text = Locale.t("Paused")
	%ResumeButton.text = Locale.t("Resume")
	%JournalButton.text = Locale.t("Journal")
	%PhotoModeButton.text = Locale.t("Photo mode")
	%ControlsButton.text = Locale.t("Controls")
	%SettingsButton.text = Locale.t("Settings")
	%QuitToTitleButton.text = Locale.t("Quit to title")
	%QuitButton.text = Locale.t("Quit game")
	%PhotoHint.text = Locale.t(PHOTO_HINT_KEY)

	$ControlsOverlay/Center/Card/Content/Heading.text = Locale.t("Controls")
	var grid := $ControlsOverlay/Center/Card/Content/Grid
	grid.get_node("ColAction").text = Locale.t("Action")
	grid.get_node("ColKeyboard").text = Locale.t("Keyboard & mouse")
	grid.get_node("ColGamepad").text = Locale.t("Gamepad")
	grid.get_node("R1A").text = Locale.t("Swim")
	grid.get_node("R1K").text = Locale.t("WASD or arrow keys")
	grid.get_node("R1G").text = Locale.t("Left stick")
	grid.get_node("R1bA").text = Locale.t("Swim fast")
	grid.get_node("R1bK").text = Locale.t("Shift")
	grid.get_node("R1bG").text = Locale.t("Left trigger")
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
