extends ColorRect
## Cozy Pool Journal listing every swimmer around the pool, their live status,
## and their hint once met.

signal closed

const COLOR_NOT_MET := Color(0.64, 0.78, 0.82, 1.0)
const COLOR_LOOKING := Color(0.56, 0.88, 0.98, 1.0)
const COLOR_CARRYING := Color(1.0, 0.86, 0.44, 1.0)
const COLOR_RETURNED := Color(0.58, 0.95, 0.72, 1.0)

@onready var _heading: Label = %JournalHeading
@onready var _summary: Label = %JournalSummary
@onready var _entries_box: VBoxContainer = %JournalEntries
@onready var _back_button: Button = %JournalBackButton


func _ready() -> void:
	_back_button.pressed.connect(_close)


func open(entries: Array[Dictionary], returned_count: int, total_count: int) -> void:
	populate(entries, returned_count, total_count)
	show()
	_back_button.grab_focus()


func populate(entries: Array[Dictionary], returned_count: int, total_count: int) -> void:
	_heading.text = Locale.t("Pool Journal")
	_summary.text = Locale.fmt("Returned: %d / %d", [returned_count, total_count])
	_back_button.text = Locale.t("Back")

	for child in _entries_box.get_children():
		child.queue_free()

	for entry in entries:
		var panel := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.06, 0.18, 0.24, 0.78)
		style.border_color = Color(0.24, 0.48, 0.56, 0.7)
		style.set_border_width_all(1)
		style.set_corner_radius_all(8)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 8
		style.content_margin_bottom = 8
		panel.add_theme_stylebox_override("panel", style)

		var row_box := VBoxContainer.new()
		row_box.add_theme_constant_override("separation", 3)
		panel.add_child(row_box)

		var top_row := HBoxContainer.new()
		row_box.add_child(top_row)

		var title := Label.new()
		title.text = Locale.t(String(entry.get("swimmer_label", "Swimmer")))
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.add_theme_font_size_override("font_size", 18)
		top_row.add_child(title)

		var badge := Label.new()
		var status_info := _status_text_and_color(entry)
		badge.text = status_info["text"]
		badge.add_theme_color_override("font_color", status_info["color"])
		badge.add_theme_font_size_override("font_size", 16)
		top_row.add_child(badge)

		var note := Label.new()
		note.text = _note_text(entry)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_color_override("font_color", Color(0.84, 0.92, 0.94, 0.92))
		note.add_theme_font_size_override("font_size", 15)
		row_box.add_child(note)

		_entries_box.add_child(panel)


func get_entry_count() -> int:
	return _entries_box.get_child_count()


func _status_text_and_color(entry: Dictionary) -> Dictionary:
	var state: String = String(entry.get("state", "looking"))
	var met: bool = bool(entry.get("met", false))
	match state:
		"returned":
			return {"text": Locale.t("Returned"), "color": COLOR_RETURNED}
		"carrying":
			return {"text": Locale.t("Carrying"), "color": COLOR_CARRYING}
		_:
			if met:
				return {"text": Locale.t("Looking"), "color": COLOR_LOOKING}
			return {"text": Locale.t("Not met yet"), "color": COLOR_NOT_MET}


func _note_text(entry: Dictionary) -> String:
	var state: String = String(entry.get("state", "looking"))
	var met: bool = bool(entry.get("met", false))
	var item_name: String = Locale.t(String(entry.get("item_name", "Treasure")))
	var hint: String = String(entry.get("hint", ""))
	match state:
		"returned":
			return Locale.fmt("Returned %s.", [item_name])
		"carrying":
			return Locale.fmt("Carrying %s — return it at the surface.", [item_name])
		_:
			if met and not hint.is_empty():
				return "“%s”" % Locale.t(hint)
			return Locale.t("Swim along the pool edges to meet this swimmer.")


func _close() -> void:
	hide()
	closed.emit()
