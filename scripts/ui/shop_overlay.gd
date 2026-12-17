extends CanvasLayer
## Bilingual Surf & Shell Kiosk shop overlay where players spend collected
## sea shells to unlock and equip resort accessories, scooter paint jobs, and
## the rideable Giant Pink Flamingo Float.

signal closed
signal item_purchased(item_id: StringName)
signal outfit_updated

const CATALOG := [
	{
		"id": &"sun_hat",
		"kind": "hat",
		"cost": 4,
		"title": "Straw Sun Hat",
		"description": "Woven resort straw sun hat with a coral ribbon band.",
	},
	{
		"id": &"sunglasses",
		"kind": "glasses",
		"cost": 4,
		"title": "Retro Sunglasses",
		"description": "Cool dark resort shades for sunny boardwalk cruising.",
	},
	{
		"id": &"flamingo_float",
		"kind": "float",
		"cost": 6,
		"title": "Giant Pink Flamingo Float",
		"description": "Moors a rideable giant pink flamingo float in the turquoise ocean cove.",
	},
	{
		"id": &"crab_pet",
		"kind": "pet",
		"cost": 5,
		"title": "Coralito Beach Crab Pet",
		"description": "Loyal coral hermit crab who trots beside you on land and rides on your vehicles!",
	},
	{
		"id": &"cabana_ocean_breeze",
		"kind": "cabana_theme",
		"theme": "ocean_breeze",
		"cost": 4,
		"title": "Ocean Breeze VIP Cabana",
		"description": "Turquoise-aqua canopy, seafoam cushions, and pearl lantern for your VIP Cabana.",
	},
	{
		"id": &"cabana_neon_party",
		"kind": "cabana_theme",
		"theme": "neon_party",
		"cost": 5,
		"title": "Neon Party VIP Cabana",
		"description": "Twilight-violet canopy, electric-cyan trim, and glowing neon lantern!",
	},
	{
		"id": &"cabana_sunset_gold",
		"kind": "cabana_theme",
		"theme": "sunset_gold",
		"cost": 0,
		"title": "Sunset Gold VIP Cabana",
		"description": "Warm coral-and-gold tropical VIP Cabana finish.",
	},
	{
		"id": &"scooter_coral",
		"kind": "paint",
		"paint": "coral",
		"cost": 4,
		"title": "Sunset Coral Scooter",
		"description": "Warm coral scooter chassis with sunny gold grips.",
	},
	{
		"id": &"scooter_pineapple",
		"kind": "paint",
		"paint": "pineapple",
		"cost": 4,
		"title": "Golden Pineapple Scooter",
		"description": "Sunny pineapple-yellow scooter chassis with tropical teal grips.",
	},
	{
		"id": &"scooter_neon",
		"kind": "paint",
		"paint": "neon",
		"cost": 5,
		"title": "Midnight Neon Scooter",
		"description": "Deep twilight navy chassis with glowing electric-cyan accents.",
	},
	{
		"id": &"scooter_mint",
		"kind": "paint",
		"paint": "mint",
		"cost": 0,
		"title": "Mint Classic Scooter",
		"description": "Original mint-aqua & cedar beach cruiser finish.",
	},
]

@onready var _heading: Label = %ShopHeading
@onready var _balance: Label = %ShopBalance
@onready var _items_box: VBoxContainer = %ShopItems
@onready var _back_button: Button = %ShopBackButton


func _ready() -> void:
	_back_button.pressed.connect(close_shop)
	SaveGame.changed.connect(_render_if_open)
	GameSettings.changed.connect(_render_if_open)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_shop()


func open_shop() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_render()
	show()
	_back_button.grab_focus()


func close_shop() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false
	if not ("--autotest" in OS.get_cmdline_user_args()):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


func purchase_or_toggle(item_id: StringName) -> bool:
	for entry in CATALOG:
		if entry["id"] == item_id:
			return _activate_entry(entry)
	return false


func get_item_count() -> int:
	return _items_box.get_child_count()


func _render_if_open() -> void:
	if visible:
		_render()


func _render() -> void:
	_heading.text = Locale.t("Surf & Shell Kiosk")
	_balance.text = Locale.fmt("Shells: %d", [SaveGame.get_shells()])
	_back_button.text = Locale.t("Back")

	for child in _items_box.get_children():
		_items_box.remove_child(child)
		child.queue_free()

	for entry in CATALOG:
		_add_shop_row(entry)


func _add_shop_row(entry: Dictionary) -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.18, 0.24, 0.80)
	style.border_color = Color(0.24, 0.50, 0.58, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	panel.add_child(hbox)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 2)
	hbox.add_child(text_col)

	var title := Label.new()
	title.text = Locale.t(String(entry["title"]))
	title.add_theme_font_size_override("font_size", 16)
	text_col.add_child(title)

	var desc := Label.new()
	desc.text = Locale.t(String(entry["description"]))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.84, 0.92, 0.94, 0.92))
	desc.add_theme_font_size_override("font_size", 13)
	text_col.add_child(desc)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(146, 0)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var id: StringName = entry["id"]
	var cost := int(entry["cost"])
	var unlocked := SaveGame.is_shop_unlocked(id)

	if not unlocked:
		btn.text = Locale.fmt("Buy (%d)", [cost])
		btn.disabled = SaveGame.get_shells() < cost
	else:
		match String(entry["kind"]):
			"hat":
				btn.text = Locale.t("Unequip") if SaveGame.is_hat_equipped() else Locale.t("Equip")
			"glasses":
				btn.text = Locale.t("Unequip") if SaveGame.is_sunglasses_equipped() else Locale.t("Equip")
			"pet":
				btn.text = Locale.t("Unequip") if SaveGame.is_pet_equipped() else Locale.t("Equip")
			"paint":
				var active_paint := SaveGame.get_scooter_paint() == String(entry["paint"])
				btn.text = Locale.t("Equipped") if active_paint else Locale.t("Equip")
				btn.disabled = active_paint
			"cabana_theme":
				var active_theme := SaveGame.get_cabana_theme() == String(entry["theme"])
				btn.text = Locale.t("Equipped") if active_theme else Locale.t("Equip")
				btn.disabled = active_theme
			"float":
				btn.text = Locale.t("Moored at beach")
				btn.disabled = true

	btn.pressed.connect(func() -> void:
		_activate_entry(entry)
	)
	hbox.add_child(btn)
	_items_box.add_child(panel)


func _activate_entry(entry: Dictionary) -> bool:
	var id: StringName = entry["id"]
	var cost := int(entry["cost"])
	var kind := String(entry["kind"])
	if not SaveGame.is_shop_unlocked(id):
		if not SaveGame.buy_shop_item(id, cost):
			return false
		# Auto-equip newly bought gear!
		match kind:
			"hat":
				SaveGame.set_hat_equipped(true)
			"glasses":
				SaveGame.set_sunglasses_equipped(true)
			"pet":
				SaveGame.set_pet_equipped(true)
			"paint":
				SaveGame.set_scooter_paint(String(entry["paint"]))
			"cabana_theme":
				SaveGame.set_cabana_theme(String(entry["theme"]))
		item_purchased.emit(id)
		outfit_updated.emit()
		_render_if_open()
		return true

	match kind:
		"hat":
			SaveGame.set_hat_equipped(not SaveGame.is_hat_equipped())
			outfit_updated.emit()
		"glasses":
			SaveGame.set_sunglasses_equipped(not SaveGame.is_sunglasses_equipped())
			outfit_updated.emit()
		"pet":
			SaveGame.set_pet_equipped(not SaveGame.is_pet_equipped())
			outfit_updated.emit()
		"paint":
			SaveGame.set_scooter_paint(String(entry["paint"]))
			outfit_updated.emit()
		"cabana_theme":
			SaveGame.set_cabana_theme(String(entry["theme"]))
			outfit_updated.emit()
		_:
			return false
	_render_if_open()
	return true
