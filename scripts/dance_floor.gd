extends Node3D
## Illuminated 4x4 Sunset Bar Dance Floor with color-pulsing neon tiles,
## twin stereo beach speaker towers, and a spinning overhead disco ball!

const LAWN_Y := 0.30
const FLOOR_POS := Vector3(-19.2, LAWN_Y + 0.03, 2.8)
const TILE_COLORS := [
	Color(0.98, 0.36, 0.56),
	Color(0.16, 0.90, 0.96),
	Color(1.00, 0.84, 0.24),
	Color(0.68, 0.34, 0.98),
	Color(0.28, 0.96, 0.58),
]

var _time := 0.0
var _party_active := false
var _danced_once := false
var _tile_mats: Array[StandardMaterial3D] = []
var _disco_ball: Node3D
var _floor_light: OmniLight3D


func _ready() -> void:
	position = FLOOR_POS
	_build_dance_floor()


func _process(delta: float) -> void:
	_time += delta
	var speed := 3.8 if _party_active else 1.8
	var base_glow := 2.4 if _party_active else 1.25
	for i in range(_tile_mats.size()):
		var col_idx := (i + int(_time * speed)) % TILE_COLORS.size()
		var c: Color = TILE_COLORS[col_idx]
		var pulse := 0.78 + 0.22 * sin(_time * speed * 2.0 + float(i) * 0.7)
		_tile_mats[i].albedo_color = c
		_tile_mats[i].emission = c
		_tile_mats[i].emission_energy_multiplier = base_glow * pulse
	if _disco_ball:
		_disco_ball.rotation.y = fmod(_disco_ball.rotation.y + delta * (2.6 if _party_active else 1.1), TAU)
	if _floor_light:
		var lc: Color = TILE_COLORS[int(_time * speed) % TILE_COLORS.size()]
		_floor_light.light_color = lc
		_floor_light.light_energy = 1.9 if _party_active else 0.95


func get_floor_center() -> Vector3:
	return FLOOR_POS + Vector3(0.0, 0.06, 0.0)


func is_player_on_floor(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	return absf(swimmer.global_position.x - FLOOR_POS.x) <= 2.35 and absf(swimmer.global_position.z - FLOOR_POS.z) <= 2.35


func set_party_active(active: bool) -> void:
	_party_active = active


func mark_danced() -> bool:
	var first := not _danced_once
	_danced_once = true
	return first


func _build_dance_floor() -> void:
	var mat_frame := _make_mat(Color(0.14, 0.16, 0.22), 0.55)
	var mat_wood := _make_mat(Color(0.46, 0.30, 0.18), 0.78)
	var mat_chrome := _make_mat(Color(0.92, 0.94, 0.98), 0.12, 0.90)
	var mat_cone := _make_mat(Color(0.24, 0.26, 0.32), 0.65)

	# Dark slate platform frame (4.0 x 0.08 x 4.0).
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(4.0, 0.08, 4.0)
	col.shape = shape
	body.add_child(col)
	var fm := BoxMesh.new()
	fm.size = Vector3(4.0, 0.08, 4.0)
	fm.material = mat_frame
	var fmi := MeshInstance3D.new()
	fmi.mesh = fm
	fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(fmi)
	add_child(body)

	# 4x4 grid of glowing color-cycling disco-tropical floor tiles!
	for gx in range(4):
		for gz in range(4):
			var tmat := StandardMaterial3D.new()
			var c: Color = TILE_COLORS[(gx + gz) % TILE_COLORS.size()]
			tmat.albedo_color = c
			tmat.roughness = 0.22
			tmat.emission_enabled = true
			tmat.emission = c
			tmat.emission_energy_multiplier = 1.25
			_tile_mats.append(tmat)

			var tm := BoxMesh.new()
			tm.size = Vector3(0.84, 0.025, 0.84)
			tm.material = tmat
			var tmi := MeshInstance3D.new()
			tmi.mesh = tm
			tmi.position = Vector3(-1.38 + float(gx) * 0.92, 0.048, -1.38 + float(gz) * 0.92)
			tmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(tmi)

	# Twin beach stereo speaker towers on the north-west & south-west corners!
	for sz in [-1.85, 1.85]:
		var sp_box := _add_box(Vector3(-2.15, 0.65, sz), Vector3(0.55, 1.25, 0.55), mat_frame)
		sp_box.rotation_degrees.y = -20.0 if sz < 0.0 else 20.0
		for wy in [0.42, 0.88]:
			var woofer := _add_cyl(Vector3(-1.86, wy, sz), 0.16, 0.16, 0.06, mat_cone)
			woofer.rotation_degrees.z = 90.0

	# Overhead tropical party arch & spinning silver-gold disco ball!
	for sx in [-1.95, 1.95]:
		_add_cyl(Vector3(sx, 1.55, 0.0), 0.06, 0.075, 3.1, mat_wood)
	_add_box(Vector3(0.0, 3.12, 0.0), Vector3(4.1, 0.12, 0.14), mat_wood)

	_disco_ball = Node3D.new()
	_disco_ball.position = Vector3(0.0, 2.72, 0.0)
	add_child(_disco_ball)
	var sm := SphereMesh.new()
	sm.radius = 0.26
	sm.height = 0.52
	sm.radial_segments = 12
	sm.rings = 6
	sm.material = mat_chrome
	var dmi := MeshInstance3D.new()
	dmi.mesh = sm
	_disco_ball.add_child(dmi)

	_floor_light = OmniLight3D.new()
	_floor_light.position = Vector3(0.0, 2.25, 0.0)
	_floor_light.omni_range = 9.5
	_floor_light.shadow_enabled = false
	add_child(_floor_light)


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m


func _add_box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	add_child(mi)
	return mi


func _add_cyl(pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 12
	cm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	add_child(mi)
	return mi
