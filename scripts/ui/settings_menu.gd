extends Control
## Reusable camera, display, audio, and language preferences.

signal closed

@onready var sensitivity: HSlider = %MouseSensitivity
@onready var gamepad_sensitivity: HSlider = %GamepadSensitivity
@onready var fov: HSlider = %FieldOfView
@onready var text_size: HSlider = %TextSize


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
	text_size.min_value = GameSettings.MIN_TEXT_SCALE * 100.0
	text_size.max_value = GameSettings.MAX_TEXT_SCALE * 100.0
	text_size.step = 5.0

	sensitivity.value_changed.connect(func(value: float): GameSettings.set_preference("mouse_sensitivity", value))
	gamepad_sensitivity.value_changed.connect(func(value: float): GameSettings.set_preference("gamepad_sensitivity", value))
	fov.value_changed.connect(func(value: float): GameSettings.set_preference("field_of_view", value))
	%MasterVolume.value_changed.connect(func(value: float): GameSettings.set_preference("master_volume", value / 100.0))
	%MusicVolume.value_changed.connect(func(value: float): GameSettings.set_preference("music_volume", value / 100.0))
	%AmbienceVolume.value_changed.connect(func(value: float): GameSettings.set_preference("ambience_volume", value / 100.0))
	%EffectsVolume.value_changed.connect(func(value: float): GameSettings.set_preference("effects_volume", value / 100.0))
	text_size.value_changed.connect(func(value: float): GameSettings.set_preference("text_scale", value / 100.0))
	%LanguageButton.pressed.connect(_toggle_language)
	%TimeOfDayButton.pressed.connect(_cycle_time_of_day)
	%WeatherButton.pressed.connect(_cycle_weather)
	%SwimsuitButton.pressed.connect(_cycle_swimmer_style)
	%InvertLook.toggled.connect(func(value: bool): GameSettings.set_preference("invert_look", value))
	%Fullscreen.toggled.connect(func(value: bool): GameSettings.set_preference("fullscreen", value))
	%Shadows.toggled.connect(func(value: bool): GameSettings.set_preference("shadows", value))
	%GlintAssist.toggled.connect(func(value: bool): GameSettings.set_preference("glint_assist", value))
	%MinimapCheck.toggled.connect(func(value: bool): GameSettings.set_preference("minimap_enabled", value))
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


func _toggle_language() -> void:
	var next_lang := "es" if GameSettings.language == "en" else "en"
	GameSettings.set_preference("language", next_lang)


func _cycle_time_of_day() -> void:
	var options := GameSettings.SUPPORTED_TIME_OF_DAY
	var idx := options.find(GameSettings.time_of_day)
	GameSettings.set_preference("time_of_day", options[(idx + 1) % options.size()])


func _cycle_weather() -> void:
	var options := GameSettings.SUPPORTED_WEATHER
	var idx := options.find(GameSettings.weather)
	GameSettings.set_preference("weather", options[(idx + 1) % options.size()])


func _cycle_swimmer_style() -> void:
	var options := GameSettings.SUPPORTED_SWIMMER_STYLES
	var idx := options.find(GameSettings.swimmer_style)
	GameSettings.set_preference("swimmer_style", options[(idx + 1) % options.size()])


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
	_refresh_volume(text_size, %TextSizeValue, GameSettings.text_scale)
	%InvertLook.set_pressed_no_signal(GameSettings.invert_look)
	%Fullscreen.set_pressed_no_signal(GameSettings.fullscreen)
	%Shadows.set_pressed_no_signal(GameSettings.shadows)
	%GlintAssist.set_pressed_no_signal(GameSettings.glint_assist)
	%MinimapCheck.set_pressed_no_signal(GameSettings.minimap_enabled)
	_refresh_locale()


func _refresh_locale() -> void:
	%Heading.text = Locale.t("Settings")
	$Center/Panel/Options/Columns/ControlsColumn/ControlsHeading.text = Locale.t("Camera & Display")
	$Center/Panel/Options/Columns/ControlsColumn/MouseSensitivityRow/Label.text = Locale.t("Mouse sensitivity")
	$Center/Panel/Options/Columns/ControlsColumn/GamepadSensitivityRow/Label.text = Locale.t("Gamepad sensitivity")
	$Center/Panel/Options/Columns/ControlsColumn/FieldOfViewRow/Label.text = Locale.t("Field of view")
	%InvertLook.text = Locale.t("Invert vertical look")
	%Fullscreen.text = Locale.t("Fullscreen")
	%Shadows.text = Locale.t("Shadows")
	%GlintAssist.text = Locale.t("Glint assist")
	$Center/Panel/Options/Columns/ControlsColumn/TimeOfDayRow/Label.text = Locale.t("Time of day")
	%TimeOfDayButton.text = Locale.t(str(GameSettings.TIME_OF_DAY_LABELS.get(GameSettings.time_of_day, "Auto")))
	$Center/Panel/Options/Columns/ControlsColumn/WeatherRow/Label.text = Locale.t("Weather")
	%WeatherButton.text = Locale.t(str(GameSettings.WEATHER_LABELS.get(GameSettings.weather, "Sunny")))

	$Center/Panel/Options/Columns/AudioColumn/AudioHeading.text = Locale.t("Audio & Language")
	$Center/Panel/Options/Columns/AudioColumn/MasterVolumeRow/Label.text = Locale.t("Master volume")
	$Center/Panel/Options/Columns/AudioColumn/MusicVolumeRow/Label.text = Locale.t("Music volume")
	$Center/Panel/Options/Columns/AudioColumn/AmbienceVolumeRow/Label.text = Locale.t("Ambience volume")
	$Center/Panel/Options/Columns/AudioColumn/EffectsVolumeRow/Label.text = Locale.t("Effects volume")
	$Center/Panel/Options/Columns/AudioColumn/TextSizeRow/Label.text = Locale.t("Text size")
	$Center/Panel/Options/Columns/AudioColumn/LanguageRow/Label.text = Locale.t("Language")
	%LanguageButton.text = Locale.language_display_name(Locale.current_language())
	$Center/Panel/Options/Columns/AudioColumn/SwimsuitRow/Label.text = Locale.t("Swimsuit")
	var style_info: Dictionary = GameSettings.SWIMMER_STYLES.get(GameSettings.swimmer_style, GameSettings.SWIMMER_STYLES["classic"])
	%SwimsuitButton.text = Locale.t(str(style_info["label"]))
	%MinimapCheck.text = Locale.t("Coastal minimap (M)")
	%BackButton.text = Locale.t("Back")


func _refresh_volume(slider: HSlider, label: Label, volume: float) -> void:
	var percentage := volume * 100.0
	slider.set_value_no_signal(percentage)
	label.text = "%d%%" % roundi(percentage)
