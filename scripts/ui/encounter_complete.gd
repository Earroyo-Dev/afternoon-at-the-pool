extends Control
## Encounter-complete card shown after returning the lost bracelet.

signal return_to_title_requested
signal keep_swimming_requested


func _ready() -> void:
	%ReturnToTitleButton.pressed.connect(func() -> void: return_to_title_requested.emit())
	%KeepSwimmingButton.pressed.connect(func() -> void: keep_swimming_requested.emit())


func configure(heading_text: String, summary_text: String) -> void:
	$Card/Content/Heading.text = heading_text
	$Card/Content/SummaryLabel.text = summary_text


func open() -> void:
	show()
	restore_focus()


func close() -> void:
	hide()


func restore_focus() -> void:
	if not visible:
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner != %ReturnToTitleButton and focus_owner != %KeepSwimmingButton:
		%ReturnToTitleButton.grab_focus()
