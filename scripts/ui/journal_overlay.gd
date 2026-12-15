extends ColorRect
## Cozy Pool Journal listing poolside swimmers (Swimmers tab), open-resort
## friends & coastal records (Resort tab), and postcard memories (Memories tab).

signal closed

enum Tab {
	SWIMMERS,
	RESORT,
	MEMORIES,
}

const COLOR_NOT_MET := Color(0.64, 0.78, 0.82, 1.0)
const COLOR_LOOKING := Color(0.56, 0.88, 0.98, 1.0)
const COLOR_CARRYING := Color(1.0, 0.86, 0.44, 1.0)
const COLOR_RETURNED := Color(0.58, 0.95, 0.72, 1.0)
const COLOR_LOCKED := Color(0.62, 0.74, 0.78, 0.86)

var _swimmer_entries: Array[Dictionary] = []
var _resort_entries: Array[Dictionary] = []
var _resort_records: Array[Dictionary] = []
var _memory_entries: Array[Dictionary] = []
var _returned_count := 0
var _total_count := 0
var _active_tab: Tab = Tab.SWIMMERS

@onready var _heading: Label = %JournalHeading
@onready var _summary: Label = %JournalSummary
@onready var _swimmers_tab: Button = %SwimmersTabButton
@onready var _resort_tab: Button = %ResortTabButton
@onready var _memories_tab: Button = %MemoriesTabButton
@onready var _entries_box: VBoxContainer = %JournalEntries
@onready var _back_button: Button = %JournalBackButton


func _ready() -> void:
	_back_button.pressed.connect(_close)
	_swimmers_tab.pressed.connect(show_swimmers_tab)
	_resort_tab.pressed.connect(show_resort_tab)
	_memories_tab.pressed.connect(show_memories_tab)


func open(
	entries: Array[Dictionary],
	returned_count: int,
	total_count: int,
	memories: Array[Dictionary] = [],
	resort_entries: Array[Dictionary] = [],
	resort_records: Array[Dictionary] = []
) -> void:
	_swimmer_entries = entries
	_returned_count = returned_count
	_total_count = total_count
	_memory_entries = memories
	_resort_entries = resort_entries
	_resort_records = resort_records
	_active_tab = Tab.SWIMMERS
	_render_current_tab()
	show()
	_back_button.grab_focus()


func show_swimmers_tab() -> void:
	_active_tab = Tab.SWIMMERS
	_render_current_tab()


func show_resort_tab() -> void:
	_active_tab = Tab.RESORT
	_render_current_tab()


func show_memories_tab() -> void:
	_active_tab = Tab.MEMORIES
	_render_current_tab()


func is_showing_resort() -> bool:
	return _active_tab == Tab.RESORT


func is_showing_memories() -> bool:
	return _active_tab == Tab.MEMORIES


func get_entry_count() -> int:
	return _entries_box.get_child_count()


func _render_current_tab() -> void:
	_heading.text = Locale.t("Pool Journal")
	_swimmers_tab.text = Locale.t("Swimmers")
	_resort_tab.text = Locale.t("Resort")
	_memories_tab.text = Locale.t("Memories")
	_back_button.text = Locale.t("Back")
	_swimmers_tab.disabled = _active_tab == Tab.SWIMMERS
	_resort_tab.disabled = _active_tab == Tab.RESORT
	_memories_tab.disabled = _active_tab == Tab.MEMORIES

	for child in _entries_box.get_children():
		_entries_box.remove_child(child)
		child.queue_free()

	match _active_tab:
		Tab.MEMORIES:
			var unlocked := 0
			for mem in _memory_entries:
				if bool(mem.get("unlocked", false)):
					unlocked += 1
			_summary.text = Locale.fmt("Memories: %d / %d", [unlocked, _memory_entries.size()])
			for mem in _memory_entries:
				var is_open := bool(mem.get("unlocked", false))
				_add_card(
					Locale.t(String(mem.get("title", "Memory"))),
					Locale.t("Unlocked") if is_open else Locale.t("Not yet"),
					COLOR_RETURNED if is_open else COLOR_LOCKED,
					Locale.t(String(mem.get("description", "")))
				)
		Tab.RESORT:
			var done := 0
			for q in _resort_entries:
				if String(q.get("state", "looking")) == "returned":
					done += 1
			_summary.text = Locale.fmt("Resort: %d / %d", [done, _resort_entries.size()])
			for q in _resort_entries:
				var status_info := _status_text_and_color(q)
				_add_card(
					Locale.t(String(q.get("swimmer_label", "Resort friend"))),
					status_info["text"],
					status_info["color"],
					_resort_note_text(q)
				)
			for rec in _resort_records:
				_add_card(
					Locale.t(String(rec.get("title", "Record"))),
					String(rec.get("badge", "")),
					rec.get("color", COLOR_LOOKING),
					String(rec.get("note", ""))
				)
		_:
			_summary.text = Locale.fmt("Returned: %d / %d", [_returned_count, _total_count])
			for entry in _swimmer_entries:
				var status_info := _status_text_and_color(entry)
				_add_card(
					Locale.t(String(entry.get("swimmer_label", "Swimmer"))),
					status_info["text"],
					status_info["color"],
					_note_text(entry)
				)


func _add_card(title_text: String, badge_text: String, badge_color: Color, note_text: String) -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.18, 0.24, 0.78)
	style.border_color = Color(0.24, 0.48, 0.56, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)

	var row_box := VBoxContainer.new()
	row_box.add_theme_constant_override("separation", 2)
	panel.add_child(row_box)

	var top_row := HBoxContainer.new()
	row_box.add_child(top_row)

	var title := Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	top_row.add_child(title)

	var badge := Label.new()
	badge.text = badge_text
	badge.add_theme_color_override("font_color", badge_color)
	badge.add_theme_font_size_override("font_size", 14)
	top_row.add_child(badge)

	var note := Label.new()
	note.text = note_text
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color(0.84, 0.92, 0.94, 0.92))
	note.add_theme_font_size_override("font_size", 13)
	row_box.add_child(note)

	_entries_box.add_child(panel)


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


func _resort_note_text(entry: Dictionary) -> String:
	var state: String = String(entry.get("state", "looking"))
	var met: bool = bool(entry.get("met", false))
	var item_name: String = Locale.t(String(entry.get("item_name", "Treasure")))
	var hint: String = String(entry.get("hint", ""))
	match state:
		"returned":
			return Locale.fmt("Returned %s.", [item_name])
		"carrying":
			return Locale.fmt("Carrying %s — bring it back to them in the resort.", [item_name])
		_:
			if met and not hint.is_empty():
				return "“%s”" % Locale.t(hint)
			return Locale.t("Explore the bar, cabanas, and sunset pier to meet this friend.")


func _close() -> void:
	hide()
	closed.emit()
