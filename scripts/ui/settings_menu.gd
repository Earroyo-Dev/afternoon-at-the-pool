extends Control
## Reusable camera, display, and audio preferences. The opening menu owns navigation.

signal closed

@onready var sensitivity: HSlider = %MouseSensitivity
@onready var gamepad_sensitivity: HSlider = %GamepadSensitivity
@onready var fov: HSlider = %FieldOfView


func _ready() -> void:
	sensitivity.min_value = GameSettings.MIN_SENSITIVITY
	sensitivity.max_value = GameSettings.MAX_SENSITIVITY
	sensitivity.step = 0.0005
	gamepad_sensitivity.min_value = GameSettings.MIN_GAMEPAD_SENSITIVITY
	gamepad_sensitivity.max_value = GameSettings.MAX_GAMEPAD_SENSITIVITY
	gamepad_sensitivity.step = 0.25
	fov.min_value = GameSettings.MIN_FOV
	fov.max_value = GameSettings.MAX_FOV
	fov.step = 1.0
	sensitivity.value_changed.connect(func(value: float): GameSettings.set_preference("mouse_sensitivity", value))
	gamepad_sensitivity.value_changed.connect(func(value: float): GameSettings.set_preference("gamepad_sensitivity", value))
	fov.value_changed.connect(func(value: float): GameSettings.set_preference("field_of_view", value))
	%MasterVolume.value_changed.connect(func(value: float): GameSettings.set_preference("master_volume", value / 100.0))
	%MusicVolume.value_changed.connect(func(value: float): GameSettings.set_preference("music_volume", value / 100.0))
	%AmbienceVolume.value_changed.connect(func(value: float): GameSettings.set_preference("ambience_volume", value / 100.0))
	%EffectsVolume.value_changed.connect(func(value: float): GameSettings.set_preference("effects_volume", value / 100.0))
	%InvertLook.toggled.connect(func(value: bool): GameSettings.set_preference("invert_look", value))
	%Fullscreen.toggled.connect(func(value: bool): GameSettings.set_preference("fullscreen", value))
	%Shadows.toggled.connect(func(value: bool): GameSettings.set_preference("shadows", value))
	%BackButton.pressed.connect(_close)
	GameSettings.changed.connect(_refresh)
	_refresh()
	if is_visible_in_tree():
		sensitivity.grab_focus()


func open() -> void:
	show()
	_refresh()
	sensitivity.grab_focus()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	hide()
	closed.emit()


func _refresh() -> void:
	sensitivity.set_value_no_signal(GameSettings.mouse_sensitivity)
	gamepad_sensitivity.set_value_no_signal(GameSettings.gamepad_sensitivity)
	fov.set_value_no_signal(GameSettings.field_of_view)
	%MouseSensitivityValue.text = "%.1f" % (GameSettings.mouse_sensitivity * 1000.0)
	%GamepadSensitivityValue.text = "%.2f" % GameSettings.gamepad_sensitivity
	%FieldOfViewValue.text = "%d°" % roundi(GameSettings.field_of_view)
	_refresh_volume(%MasterVolume, %MasterVolumeValue, GameSettings.master_volume)
	_refresh_volume(%MusicVolume, %MusicVolumeValue, GameSettings.music_volume)
	_refresh_volume(%AmbienceVolume, %AmbienceVolumeValue, GameSettings.ambience_volume)
	_refresh_volume(%EffectsVolume, %EffectsVolumeValue, GameSettings.effects_volume)
	%InvertLook.set_pressed_no_signal(GameSettings.invert_look)
	%Fullscreen.set_pressed_no_signal(GameSettings.fullscreen)
	%Shadows.set_pressed_no_signal(GameSettings.shadows)


func _refresh_volume(slider: HSlider, label: Label, volume: float) -> void:
	var percentage := volume * 100.0
	slider.set_value_no_signal(percentage)
	label.text = "%d%%" % roundi(percentage)
