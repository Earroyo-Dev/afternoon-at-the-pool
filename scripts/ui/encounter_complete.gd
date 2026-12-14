extends Control
## Encounter-complete card shown after returning the lost treasures.

signal return_to_title_requested
signal keep_swimming_requested

var _heading_key := "Encounter complete"
var _summary_key := "You returned the blue fish bracelet to its owner."


func _ready() -> void:
	%ReturnToTitleButton.pressed.connect(func() -> void: return_to_title_requested.emit())
	%KeepSwimmingButton.pressed.connect(func() -> void: keep_swimming_requested.emit())
	%CreditsButton.pressed.connect(_open_credits)
	%CreditsOverlay.closed.connect(_return_from_credits)
	GameSettings.changed.connect(_refresh_locale)
	_refresh_locale()


func configure(heading_text: String, summary_text: String) -> void:
	_heading_key = heading_text
	_summary_key = summary_text
	_refresh_locale()


func open() -> void:
	_refresh_locale()
	show()
	restore_focus()


func close() -> void:
	%CreditsOverlay.hide()
	$Card.show()
	hide()


func restore_focus() -> void:
	if not visible:
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if %CreditsOverlay.visible:
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner != %ReturnToTitleButton and focus_owner != %KeepSwimmingButton and focus_owner != %CreditsButton:
		%ReturnToTitleButton.grab_focus()


func _open_credits() -> void:
	$Card.hide()
	%CreditsOverlay.open()


func _return_from_credits() -> void:
	$Card.show()
	%CreditsButton.grab_focus()


func _refresh_locale() -> void:
	$Card/Content/Heading.text = Locale.t(_heading_key)
	$Card/Content/SummaryLabel.text = Locale.t(_summary_key)
	%ReturnToTitleButton.text = Locale.t("Return to title")
	%KeepSwimmingButton.text = Locale.t("Keep swimming")
	%CreditsButton.text = Locale.t("Credits")
