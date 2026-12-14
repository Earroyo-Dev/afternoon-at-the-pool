extends Node3D
## Title camera and menu over the same pool used for the encounter.

const POOL_SCENE := "res://scenes/main.tscn"
const LOOP_SECONDS := 60.0

var _phase := 0.0


func _ready() -> void:
	if "--autotest" in OS.get_cmdline_user_args():
		SaveGame.prepare_new_swim()
		_start_game.call_deferred()
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_position_camera()
	%ContinueButton.pressed.connect(_continue_game)
	%PlayButton.pressed.connect(_on_play_or_new_swim_pressed)
	%ConfirmNewSwimButton.pressed.connect(_confirm_new_swim)
	%CancelNewSwimButton.pressed.connect(_cancel_new_swim)
	%SettingsButton.pressed.connect(_open_settings)
	%CreditsButton.pressed.connect(_open_credits)
	%QuitButton.pressed.connect($PoolEnvironment/PoolAmbience.quit_game)
	%SettingsMenu.closed.connect(_return_from_settings)
	%CreditsOverlay.closed.connect(_return_from_credits)
	GameSettings.changed.connect(_refresh_locale)
	_refresh_save_ui()
	_refresh_locale()


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * TAU / LOOP_SECONDS, TAU)
	_position_camera()


func _input(event: InputEvent) -> void:
	if %SettingsMenu.is_visible_in_tree() or %CreditsOverlay.is_visible_in_tree():
		return
	if %ConfirmNewSwimCard.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel_new_swim()


func _position_camera() -> void:
	var camera: Camera3D = $TitleCamera
	var angle := _phase + 0.72
	camera.position = Vector3(13.0 * cos(angle), 7.0 + 1.5 * sin(angle), 16.0 * sin(angle) - 3.0)
	camera.look_at(Vector3(0, 0, -4.0), Vector3.UP)


func _refresh_save_ui() -> void:
	var has_save := SaveGame.has_save()
	%ContinueButton.visible = has_save
	%PlayButton.text = Locale.t("New swim") if has_save else Locale.t("Play")
	for child in $PoolEnvironment.get_children():
		if child is PoolsideOwner and child.encounter_id != &"":
			if SaveGame.get_encounter_state(child.encounter_id) == "returned":
				child.restore_returned()
	if has_save:
		%ContinueButton.grab_focus()
	else:
		%PlayButton.grab_focus()


func _refresh_locale() -> void:
	var has_save := SaveGame.has_save()
	%ContinueButton.text = Locale.t("Continue")
	%PlayButton.text = Locale.t("New swim") if has_save else Locale.t("Play")
	%SettingsButton.text = Locale.t("Settings")
	%CreditsButton.text = Locale.t("Credits")
	%QuitButton.text = Locale.t("Quit")
	$Menu/ConfirmNewSwimCard/Content/Heading.text = Locale.t("Start a new swim?")
	$Menu/ConfirmNewSwimCard/Content/Body.text = Locale.t("This clears your saved progress. Settings are kept.")
	%ConfirmNewSwimButton.text = Locale.t("Start new swim")
	%CancelNewSwimButton.text = Locale.t("Cancel")


func _open_settings() -> void:
	%Card.hide()
	%ConfirmNewSwimCard.hide()
	%SettingsMenu.open()


func _return_from_settings() -> void:
	%Card.show()
	%SettingsButton.grab_focus()


func _open_credits() -> void:
	%Card.hide()
	%ConfirmNewSwimCard.hide()
	%CreditsOverlay.open()


func _return_from_credits() -> void:
	%Card.show()
	%CreditsButton.grab_focus()


func _on_play_or_new_swim_pressed() -> void:
	if SaveGame.has_save():
		%Card.hide()
		%ConfirmNewSwimCard.show()
		%CancelNewSwimButton.grab_focus()
	else:
		SaveGame.prepare_new_swim()
		_start_game()


func _confirm_new_swim() -> void:
	SaveGame.clear_save()
	SaveGame.prepare_new_swim()
	_start_game()


func _cancel_new_swim() -> void:
	%ConfirmNewSwimCard.hide()
	%Card.show()
	%PlayButton.grab_focus()


func _continue_game() -> void:
	SaveGame.prepare_continue()
	_start_game()


func _start_game() -> void:
	get_tree().change_scene_to_file(POOL_SCENE)
