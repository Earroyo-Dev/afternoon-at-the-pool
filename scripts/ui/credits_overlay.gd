extends Control
## Localized Credits overlay crediting the creator, Godot 4, and CC0 audio artists.

signal closed


func _ready() -> void:
	%CreditsBackButton.pressed.connect(_close)
	GameSettings.changed.connect(_refresh_locale)
	_refresh_locale()


func open() -> void:
	_refresh_locale()
	show()
	%CreditsBackButton.grab_focus()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	hide()
	closed.emit()


func _refresh_locale() -> void:
	%CreditsHeading.text = Locale.t("Credits")
	%RoleCreated.text = Locale.t("Created by")
	%RoleEngine.text = Locale.t("Engine")
	%RoleMusic.text = Locale.t("Pool music (CC0 1.0)")
	%RoleAudio.text = Locale.t("Ambience, water & UI audio (CC0 1.0)")
	%CreditsFooter.text = Locale.t("Thank you for spending an afternoon at the pool.")
	%CreditsBackButton.text = Locale.t("Back")
