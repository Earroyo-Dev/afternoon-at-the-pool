extends Node3D
## Player's personal oceanfront VIP Cabana overlooking Golden Beach.
## Features a restable oceanfront bench, customizable decor themes unlocked at
## the Surf & Shell Kiosk, and 4 physical 3D trophies synced to SaveGame feats.

const BEACH_Y := 0.295
const CABANA_POS := Vector3(-12.5, BEACH_Y, 31.5)
const THEMES := {
	"sunset_gold": {
		"canopy": Color(0.95, 0.42, 0.30),
		"trim": Color(0.99, 0.84, 0.34),
		"cushion": Color(0.98, 0.76, 0.30),
		"rug": Color(0.94, 0.56, 0.36),
		"lantern": Color(1.0, 0.90, 0.58),
		"always_lit": false,
	},
	"ocean_breeze": {
		"canopy": Color(0.14, 0.76, 0.84),
		"trim": Color(0.90, 0.98, 0.98),
		"cushion": Color(0.24, 0.84, 0.86),
		"rug": Color(0.18, 0.66, 0.78),
		"lantern": Color(0.68, 0.96, 1.0),
		"always_lit": false,
	},
	"neon_party": {
		"canopy": Color(0.42, 0.18, 0.76),
		"trim": Color(0.14, 0.96, 0.92),
		"cushion": Color(0.94, 0.28, 0.78),
		"rug": Color(0.26, 0.14, 0.52),
		"lantern": Color(0.98, 0.38, 0.92),
		"always_lit": true,
	},
}

var _current_theme := "sunset_gold"
var _evening_intensity := 0.0
var _mat_canopy: StandardMaterial3D
var _mat_trim: StandardMaterial3D
var _mat_cushion: StandardMaterial3D
var _mat_rug: StandardMaterial3D
var _mat_lantern: StandardMaterial3D
var _cabana_light: OmniLight3D
var _vip_bench: Dictionary = {}
var _trophy_pool: Node3D
var _trophy_scooter: Node3D
var _trophy_soccer: Node3D
var _trophy_lighthouse: Node3D


func _ready() -> void:
	position = CABANA_POS
	_build_cabana_structure()
	_build_trophy_shelf()
	SaveGame.changed.connect(_on_save_changed)
	apply_theme(SaveGame.get_cabana_theme())
	refresh_trophies()


func get_vip_bench() -> Dictionary:
	return _vip_bench


func get_current_theme() -> String:
	return _current_theme


func get_visible_trophy_count() -> int:
	var count := 0
	for t in [_trophy_pool, _trophy_scooter, _trophy_soccer, _trophy_lighthouse]:
		if t and t.visible:
			count += 1
	return count


func set_evening_intensity(intensity: float) -> void:
	_evening_intensity = clampf(intensity, 0.0, 1.0)
	_update_lantern_glow()


func apply_theme(theme_id: String) -> void:
	var key := theme_id if THEMES.has(theme_id) else "sunset_gold"
	_current_theme = key
	var cfg: Dictionary = THEMES[key]
	if _mat_canopy:
		_mat_canopy.albedo_color = cfg["canopy"]
	if _mat_trim:
		_mat_trim.albedo_color = cfg["trim"]
	if _mat_cushion:
		_mat_cushion.albedo_color = cfg["cushion"]
	if _mat_rug:
		_mat_rug.albedo_color = cfg["rug"]
	if _mat_lantern:
		_mat_lantern.albedo_color = cfg["lantern"]
		_mat_lantern.emission = cfg["lantern"]
	_update_lantern_glow()


func refresh_trophies() -> void:
	var all_pool := SaveGame.has_memory(&"all_returned")
	if not all_pool:
		all_pool = (
			SaveGame.get_encounter_state(&"fish_bracelet") == "returned"
			and SaveGame.get_encounter_state(&"red_goggles") == "returned"
			and SaveGame.get_encounter_state(&"brass_key") == "returned"
			and SaveGame.get_encounter_state(&"starfish_charm") == "returned"
			and SaveGame.get_encounter_state(&"painted_shell") == "returned"
		)
	if _trophy_pool:
		_trophy_pool.visible = all_pool
	if _trophy_scooter:
		_trophy_scooter.visible = SaveGame.get_best_scooter_time() > 0.0
	if _trophy_soccer:
		_trophy_soccer.visible = SaveGame.get_soccer_goals() > 0
	if _trophy_lighthouse:
		_trophy_lighthouse.visible = SaveGame.is_cave_chest_opened()


func _on_save_changed() -> void:
	apply_theme(SaveGame.get_cabana_theme())
	refresh_trophies()


func _update_lantern_glow() -> void:
	var cfg: Dictionary = THEMES.get(_current_theme, THEMES["sunset_gold"])
	var always_lit := bool(cfg["always_lit"])
	var level := maxf(_evening_intensity, 0.72 if always_lit else 0.15)
	if _mat_lantern:
		_mat_lantern.emission_energy_multiplier = 0.7 + level * 3.0
	if _cabana_light:
		_cabana_light.light_color = cfg["lantern"]
		_cabana_light.light_energy = level * 1.45
		_cabana_light.visible = always_lit or _evening_intensity > 0.04


func _build_cabana_structure() -> void:
	var mat_wood := _make_mat(Color(0.76, 0.56, 0.36), 0.74)
	var mat_wood_dark := _make_mat(Color(0.42, 0.28, 0.18), 0.80)
	var mat_white := _make_mat(Color(0.96, 0.96, 0.94), 0.55)
	_mat_canopy = _make_mat(Color(0.95, 0.42, 0.30), 0.58)
	_mat_trim = _make_mat(Color(0.99, 0.84, 0.34), 0.52)
	_mat_cushion = _make_mat(Color(0.98, 0.76, 0.30), 0.65)
	_mat_rug = _make_mat(Color(0.94, 0.56, 0.36), 0.85)
	_mat_lantern = StandardMaterial3D.new()
	_mat_lantern.albedo_color = Color(1.0, 0.90, 0.58)
	_mat_lantern.emission_enabled = true
	_mat_lantern.emission = Color(1.0, 0.90, 0.58)
	_mat_lantern.emission_energy_multiplier = 1.2

	# Raised cedar platform & decorative woven floor rug.
	_add_solid_box(Vector3(0.0, 0.06, 0.0), Vector3(5.2, 0.12, 4.6), mat_wood, false)
	_add_visual_box(Vector3(0.0, 0.128, 0.35), Vector3(3.2, 0.015, 2.4), _mat_rug)

	# 4 corner timber posts + slatted north backdrop wall (leaving ocean +Z & side entrances open!).
	for px in [-2.35, 2.35]:
		for pz in [-2.05, 2.05]:
			_add_solid_box(Vector3(px, 1.42, pz), Vector3(0.20, 2.72, 0.20), mat_wood_dark, true)
	_add_solid_box(Vector3(0.0, 1.25, -2.05), Vector3(4.5, 2.26, 0.14), mat_white, true)

	# Two-tier tropical canopy roof + decorative front valence.
	_add_visual_box(Vector3(0.0, 2.82, 0.0), Vector3(5.6, 0.18, 5.0), _mat_canopy)
	_add_visual_box(Vector3(0.0, 2.98, 0.0), Vector3(3.6, 0.16, 3.1), _mat_trim)
	_add_visual_box(Vector3(0.0, 2.66, 2.46), Vector3(5.4, 0.14, 0.10), _mat_trim)

	# Golden "VIP CABANA" sign plaque on the oceanfront header beam (visible from boardwalk & beach).
	_add_visual_box(Vector3(0.0, 2.52, 2.12), Vector3(2.15, 0.38, 0.10), mat_wood_dark)
	var sign_front := Label3D.new()
	sign_front.text = "VIP CABANA"
	sign_front.position = Vector3(0.0, 2.52, 2.19)
	sign_front.font_size = 44
	sign_front.pixel_size = 0.006
	sign_front.modulate = Color(1.0, 0.90, 0.42)
	sign_front.outline_size = 8
	add_child(sign_front)

	var sign_east := Label3D.new()
	sign_east.text = "VIP CABANA"
	sign_east.position = Vector3(2.46, 2.48, 0.0)
	sign_east.rotation_degrees.y = 90.0
	sign_east.font_size = 40
	sign_east.pixel_size = 0.006
	sign_east.modulate = Color(1.0, 0.90, 0.42)
	sign_east.outline_size = 8
	add_child(sign_east)

	# Plush oceanfront lounge bench facing south (+Z) toward the ocean & Lighthouse Island!
	var bpos := Vector3(-1.1, 0.12, 0.15)
	_add_solid_box(bpos + Vector3(0.0, 0.38, 0.0), Vector3(1.95, 0.12, 0.68), mat_wood, true)
	_add_visual_box(bpos + Vector3(0.0, 0.47, 0.0), Vector3(1.88, 0.08, 0.62), _mat_cushion)
	_add_solid_box(bpos + Vector3(0.0, 0.76, -0.28), Vector3(1.95, 0.44, 0.10), mat_wood, true)
	_vip_bench = {
		"seat": CABANA_POS + bpos + Vector3(0.0, 0.88, 0.0),
		"yaw": PI,
		"stand": CABANA_POS + bpos + Vector3(0.0, 1.08, 1.15),
	}

	# Warm hanging VIP lantern & OmniLight3D.
	var bulb := _add_sphere(Vector3(0.0, 2.48, 0.25), 0.14, _mat_lantern)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cabana_light = OmniLight3D.new()
	_cabana_light.position = Vector3(0.0, 2.32, 0.35)
	_cabana_light.omni_range = 11.0
	_cabana_light.shadow_enabled = false
	add_child(_cabana_light)


func _build_trophy_shelf() -> void:
	var mat_wood_dark := _make_mat(Color(0.38, 0.24, 0.15), 0.72)
	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(1.0, 0.84, 0.24)
	mat_gold.metallic = 0.82
	mat_gold.roughness = 0.18
	var mat_aqua := StandardMaterial3D.new()
	mat_aqua.albedo_color = Color(0.18, 0.90, 0.94)
	mat_aqua.emission_enabled = true
	mat_aqua.emission = Color(0.12, 0.82, 0.90)
	mat_aqua.emission_energy_multiplier = 1.2
	var mat_red := _make_mat(Color(0.90, 0.24, 0.22), 0.45)
	var mat_white := _make_mat(Color(0.97, 0.97, 0.96), 0.45)
	var mat_dark := _make_mat(Color(0.14, 0.16, 0.20), 0.45)

	# Cedar trophy display console along the right-back interior wall.
	var shelf_pos := Vector3(0.85, 0.94, -1.66)
	_add_solid_box(shelf_pos, Vector3(2.45, 0.10, 0.56), mat_wood_dark, true)
	for sx in [-1.05, 1.05]:
		_add_solid_box(Vector3(shelf_pos.x + sx, 0.52, shelf_pos.z), Vector3(0.14, 0.84, 0.46), mat_wood_dark, true)

	var slot_xs := [-0.84, -0.28, 0.28, 0.84]
	for sx in slot_xs:
		_add_cylinder(Vector3(shelf_pos.x + sx, shelf_pos.y + 0.08, shelf_pos.z), 0.13, 0.15, 0.06, mat_wood_dark)

	# 1. Golden Pool Chalice (all 5 pool treasures returned).
	_trophy_pool = Node3D.new()
	_trophy_pool.position = Vector3(shelf_pos.x + slot_xs[0], shelf_pos.y + 0.11, shelf_pos.z)
	add_child(_trophy_pool)
	_trophy_pool.add_child(_make_cyl_node(Vector3(0.0, 0.08, 0.0), 0.04, 0.09, 0.16, mat_gold))
	_trophy_pool.add_child(_make_cyl_node(Vector3(0.0, 0.24, 0.0), 0.13, 0.06, 0.20, mat_gold))

	# 2. Aqua Scooter Trophy (Scooter Time Trial record).
	_trophy_scooter = Node3D.new()
	_trophy_scooter.position = Vector3(shelf_pos.x + slot_xs[1], shelf_pos.y + 0.11, shelf_pos.z)
	add_child(_trophy_scooter)
	_trophy_scooter.add_child(_make_cyl_node(Vector3(0.0, 0.05, 0.0), 0.09, 0.10, 0.10, mat_gold))
	var wheel := _make_cyl_node(Vector3(0.0, 0.22, 0.0), 0.12, 0.12, 0.06, mat_aqua)
	wheel.rotation_degrees.x = 90.0
	_trophy_scooter.add_child(wheel)

	# 3. Golden Soccer Ball Trophy (Beach Soccer goal scored).
	_trophy_soccer = Node3D.new()
	_trophy_soccer.position = Vector3(shelf_pos.x + slot_xs[2], shelf_pos.y + 0.11, shelf_pos.z)
	add_child(_trophy_soccer)
	_trophy_soccer.add_child(_make_cyl_node(Vector3(0.0, 0.05, 0.0), 0.08, 0.10, 0.10, mat_dark))
	var ball := SphereMesh.new()
	ball.radius = 0.12
	ball.height = 0.24
	ball.material = mat_gold
	var ball_mi := MeshInstance3D.new()
	ball_mi.mesh = ball
	ball_mi.position = Vector3(0.0, 0.21, 0.0)
	_trophy_soccer.add_child(ball_mi)

	# 4. Crystal Lighthouse Miniature (Bioluminescent Sea Cave chest opened).
	_trophy_lighthouse = Node3D.new()
	_trophy_lighthouse.position = Vector3(shelf_pos.x + slot_xs[3], shelf_pos.y + 0.11, shelf_pos.z)
	add_child(_trophy_lighthouse)
	_trophy_lighthouse.add_child(_make_cyl_node(Vector3(0.0, 0.07, 0.0), 0.085, 0.10, 0.14, mat_white))
	_trophy_lighthouse.add_child(_make_cyl_node(Vector3(0.0, 0.20, 0.0), 0.07, 0.085, 0.12, mat_red))
	_trophy_lighthouse.add_child(_make_cyl_node(Vector3(0.0, 0.31, 0.0), 0.055, 0.055, 0.10, mat_aqua))
	_trophy_lighthouse.add_child(_make_cyl_node(Vector3(0.0, 0.39, 0.0), 0.01, 0.075, 0.07, mat_red))


func _make_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m


func _add_visual_box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	add_child(mi)
	return mi


func _add_solid_box(pos: Vector3, size: Vector3, mat: Material, cast_shadow: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	if not cast_shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(mi)
	add_child(body)
	return body


func _add_cylinder(pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> MeshInstance3D:
	var mi := _make_cyl_node(pos, r_top, r_bot, h, mat)
	add_child(mi)
	return mi


func _make_cyl_node(pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	cm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	return mi


func _add_sphere(pos: Vector3, radius: float, mat: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.position = pos
	add_child(mi)
	return mi
