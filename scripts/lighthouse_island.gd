extends Node3D
## Offshore Tropical Lighthouse Island, Bioluminescent Sea Cave with Sunken
## Captain's Treasure Chest, Island Dock Ladder, and 2 Floating Ocean Wave Ramps.

signal chest_opened

const ISLAND_Y := 0.38
const BLUFF_Y := 1.52
const SEABED_Y := -2.45
const CHEST_POS := Vector3(10.8, -2.35, 107.5)
const WAVE_RAMPS := [
	{"pos": Vector3(10.5, 0.0, 80.0), "yaw": PI},
	{"pos": Vector3(-8.5, 0.0, 86.0), "yaw": 0.0},
]

var _time := 0.0
var _evening_intensity := 0.0
var _chest_opened := false
var _beacon_pivot: Node3D
var _beacon_cone: MeshInstance3D
var _beacon_light: OmniLight3D
var _mat_beacon: StandardMaterial3D
var _chest_lid: Node3D
var _chest_gold: Node3D
var _ramp_nodes: Array[Node3D] = []
var _island_bench: Dictionary = {}


func _ready() -> void:
	_build_island_terrain_and_dock()
	_build_lighthouse()
	_build_bioluminescent_sea_cave()
	_build_wave_ramps()
	if SaveGame.is_cave_chest_opened():
		restore_chest_opened()


func _process(delta: float) -> void:
	_time += delta
	if _beacon_pivot:
		_beacon_pivot.rotation.y = fmod(_beacon_pivot.rotation.y + delta * 0.95, TAU)
	for i in range(_ramp_nodes.size()):
		var r := _ramp_nodes[i]
		r.position.y = Water.LEVEL + 0.04 + sin(_time * 1.8 + float(i) * 1.3) * 0.03


func set_evening_intensity(intensity: float) -> void:
	_evening_intensity = clampf(intensity, 0.0, 1.0)
	var active := maxf(_evening_intensity, 0.18)
	if _mat_beacon:
		_mat_beacon.albedo_color.a = _evening_intensity * 0.32
		_mat_beacon.emission_energy_multiplier = 0.6 + _evening_intensity * 3.2
	if _beacon_cone:
		_beacon_cone.visible = _evening_intensity > 0.08
	if _beacon_light:
		_beacon_light.light_energy = active * 1.8
		_beacon_light.visible = _evening_intensity > 0.05


func get_island_bench() -> Dictionary:
	return _island_bench


func get_island_ladder() -> Dictionary:
	return {
		"water": Vector3(13.1, -0.1, 95.5),
		"deck": Vector3(15.2, 0.49 + 1.08, 95.5),
		"yaw": -PI * 0.5,
	}


func get_chest_position() -> Vector3:
	return CHEST_POS


func is_chest_opened() -> bool:
	return _chest_opened


func is_player_near_chest(swimmer: Node3D) -> bool:
	if _chest_opened or swimmer == null:
		return false
	return swimmer.global_position.distance_to(CHEST_POS) <= 3.1


func open_treasure_chest() -> bool:
	if _chest_opened:
		return false
	_chest_opened = true
	if _chest_lid:
		_chest_lid.rotation_degrees.x = -65.0
	if _chest_gold:
		_chest_gold.visible = true
	SaveGame.set_cave_chest_opened(true)
	chest_opened.emit()
	return true


func restore_chest_opened() -> void:
	_chest_opened = true
	if _chest_lid:
		_chest_lid.rotation_degrees.x = -65.0
	if _chest_gold:
		_chest_gold.visible = true


func is_near_wave_ramp(pos: Vector3) -> bool:
	for ramp_cfg in WAVE_RAMPS:
		var rp: Vector3 = ramp_cfg["pos"]
		if Vector2(pos.x - rp.x, pos.z - rp.z).length() <= 2.65:
			return true
	return false


func is_on_island(pos: Vector3) -> bool:
	return pos.x >= 9.0 and pos.x <= 27.5 and pos.z >= 93.0 and pos.z <= 116.5


func _build_island_terrain_and_dock() -> void:
	var mat_sand := _make_mat(Color(0.95, 0.86, 0.65), 0.92)
	var mat_rock := _make_mat(Color(0.46, 0.44, 0.42), 0.88)
	var mat_wood := _make_mat(Color(0.76, 0.57, 0.38), 0.76)
	var mat_wood_dark := _make_mat(Color(0.46, 0.31, 0.20), 0.82)
	var mat_chrome := _make_mat(Color(0.84, 0.88, 0.92), 0.18, 0.85)
	var mat_trunk := _make_mat(Color(0.54, 0.38, 0.25), 0.88)
	var mat_leaf := _make_mat(Color(0.22, 0.60, 0.28), 0.76)

	# Main golden-sand island plateau (top at y = ISLAND_Y = 0.38).
	_add_solid_box(Vector3(18.5, 0.10, 107.5), Vector3(16.0, 0.56, 14.0), mat_sand, true)
	# Underwater island foundation skirt down to seabed so there's no floating gap underwater.
	_add_solid_box(Vector3(19.8, -1.30, 107.5), Vector3(13.4, 2.30, 13.4), mat_sand, true)

	# Gentle sloped sandy north landing cove ramp (z=95.2 at y=-1.3 down to z=101.0 at y=0.38).
	var cove_ramp := _add_solid_box(Vector3(18.5, -0.56, 98.1), Vector3(14.0, 0.26, 6.4), mat_sand, true)
	cove_ramp.rotation_degrees.x = -17.5

	# Timber landing dock jetty & chrome Island Dock Ladder on north cove.
	_add_solid_box(Vector3(15.2, 0.42, 97.2), Vector3(2.8, 0.14, 7.2), mat_wood, true)
	for dz in [94.2, 97.2, 100.0]:
		for dx in [14.0, 16.4]:
			_add_cylinder(Vector3(dx, -0.95, dz), 0.13, 0.15, 2.8, mat_wood_dark)
	for dz in [-0.25, 0.25]:
		_add_cylinder(Vector3(13.78, -0.05, 95.5 + dz), 0.026, 0.026, 1.95, mat_chrome)
	for ry in [-0.70, -0.35, 0.0, 0.35]:
		var rung := _add_cylinder(Vector3(13.76, ry, 95.5), 0.02, 0.02, 0.50, mat_chrome)
		rung.rotation_degrees.x = 90.0

	# Raised rocky eastern lighthouse bluff (top at y = BLUFF_Y = 1.52) + wooden access ramp.
	_add_solid_box(Vector3(22.8, 0.95, 110.2), Vector3(6.2, 1.14, 6.2), mat_rock, true)
	var bluff_ramp := _add_solid_box(Vector3(18.5, 0.94, 110.2), Vector3(3.4, 0.16, 2.4), mat_wood, true)
	bluff_ramp.rotation_degrees.z = 19.5

	# Scenic lookout bench on Lighthouse Island facing north back toward the Resort & Sunset Pier!
	var bpos := Vector3(19.2, ISLAND_Y, 102.6)
	_add_solid_box(bpos + Vector3(0.0, 0.44, 0.0), Vector3(1.85, 0.09, 0.56), mat_wood, true)
	_add_solid_box(bpos + Vector3(0.0, 0.78, 0.24), Vector3(1.85, 0.42, 0.08), mat_wood, true)
	_island_bench = {
		"seat": bpos + Vector3(0.0, 0.86, 0.0),
		"yaw": 0.0,
		"stand": bpos + Vector3(0.0, 1.08, -1.15),
	}

	# Three swaying island palm trees.
	for p_spot in [Vector3(13.2, ISLAND_Y, 103.5), Vector3(24.2, ISLAND_Y, 104.2), Vector3(15.0, ISLAND_Y, 112.5)]:
		var trunk := _add_cylinder(p_spot + Vector3(0.0, 2.1, 0.0), 0.16, 0.24, 4.2, mat_trunk)
		trunk.rotation_degrees.z = 5.0
		for f in range(5):
			var leaf_box := BoxMesh.new()
			leaf_box.size = Vector3(0.42, 0.06, 2.1)
			leaf_box.material = mat_leaf
			var li := MeshInstance3D.new()
			li.mesh = leaf_box
			var ang := float(f) * TAU / 5.0
			li.position = p_spot + Vector3(sin(ang) * 0.9, 4.15, cos(ang) * 0.9)
			li.rotation = Vector3(deg_to_rad(22.0), ang, 0.0)
			add_child(li)


func _build_lighthouse() -> void:
	var base := Vector3(22.8, BLUFF_Y, 110.2)
	var mat_red := _make_mat(Color(0.90, 0.24, 0.22), 0.48)
	var mat_white := _make_mat(Color(0.97, 0.97, 0.96), 0.45)
	var mat_iron := _make_mat(Color(0.16, 0.18, 0.22), 0.55, 0.4)
	var mat_glass := StandardMaterial3D.new()
	mat_glass.albedo_color = Color(1.0, 0.94, 0.68)
	mat_glass.emission_enabled = true
	mat_glass.emission = Color(1.0, 0.86, 0.42)
	mat_glass.emission_energy_multiplier = 2.4

	# 4 alternating white & red striped lighthouse tower tiers.
	var tier_h := 1.95
	for i in range(4):
		var r_bot := lerpf(1.38, 0.92, float(i) / 4.0)
		var r_top := lerpf(1.38, 0.92, float(i + 1) / 4.0)
		var tmat := mat_white if i % 2 == 0 else mat_red
		var cyl := _add_cylinder(base + Vector3(0.0, tier_h * (float(i) + 0.5), 0.0), r_top, r_bot, tier_h, tmat)
		if i == 0:
			var body := StaticBody3D.new()
			body.position = cyl.position
			var col := CollisionShape3D.new()
			var cshape := CylinderShape3D.new()
			cshape.radius = 1.38
			cshape.height = tier_h * 4.0
			col.shape = cshape
			col.position = Vector3(0.0, tier_h * 1.5, 0.0)
			body.add_child(col)
			add_child(body)

	var top_y := base.y + tier_h * 4.0
	# Iron gallery walkway + glowing lantern room + peaked red roof cap.
	_add_cylinder(Vector3(base.x, top_y + 0.08, base.z), 1.18, 1.12, 0.16, mat_iron)
	_add_cylinder(Vector3(base.x, top_y + 0.62, base.z), 0.72, 0.72, 0.92, mat_glass)
	_add_cylinder(Vector3(base.x, top_y + 1.32, base.z), 0.06, 0.92, 0.55, mat_red)

	# Rotating golden evening lighthouse beacon beam!
	_beacon_pivot = Node3D.new()
	_beacon_pivot.position = Vector3(base.x, top_y + 0.62, base.z)
	add_child(_beacon_pivot)

	_mat_beacon = StandardMaterial3D.new()
	_mat_beacon.albedo_color = Color(1.0, 0.92, 0.56, 0.0)
	_mat_beacon.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_beacon.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_beacon.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_beacon.emission_enabled = true
	_mat_beacon.emission = Color(1.0, 0.88, 0.45)

	var cone := CylinderMesh.new()
	cone.top_radius = 0.28
	cone.bottom_radius = 2.6
	cone.height = 22.0
	cone.radial_segments = 12
	cone.material = _mat_beacon
	_beacon_cone = MeshInstance3D.new()
	_beacon_cone.mesh = cone
	_beacon_cone.position = Vector3(0.0, -0.8, -11.4)
	_beacon_cone.rotation_degrees.x = 86.0
	_beacon_cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beacon_cone.visible = false
	_beacon_pivot.add_child(_beacon_cone)

	_beacon_light = OmniLight3D.new()
	_beacon_light.position = Vector3(base.x, top_y + 0.65, base.z)
	_beacon_light.light_color = Color(1.0, 0.88, 0.52)
	_beacon_light.omni_range = 26.0
	_beacon_light.shadow_enabled = false
	_beacon_light.visible = false
	add_child(_beacon_light)


func _build_bioluminescent_sea_cave() -> void:
	var mat_cave_rock := _make_mat(Color(0.42, 0.40, 0.38), 0.90)
	var mat_cyan := StandardMaterial3D.new()
	mat_cyan.albedo_color = Color(0.18, 0.96, 0.92)
	mat_cyan.emission_enabled = true
	mat_cyan.emission = Color(0.14, 0.95, 0.90)
	mat_cyan.emission_energy_multiplier = 2.2
	var mat_violet := StandardMaterial3D.new()
	mat_violet.albedo_color = Color(0.74, 0.42, 1.0)
	mat_violet.emission_enabled = true
	mat_violet.emission = Color(0.68, 0.36, 0.98)
	mat_violet.emission_energy_multiplier = 2.0

	# Underwater sea-cave stone arch framing CHEST_POS (10.8, -2.35, 107.5), open to the west/north ocean.
	_add_visual_box(Vector3(10.8, -0.55, 104.2), Vector3(4.0, 3.8, 1.2), mat_cave_rock)
	_add_visual_box(Vector3(10.8, -0.55, 110.8), Vector3(4.0, 3.8, 1.2), mat_cave_rock)
	_add_visual_box(Vector3(10.8, 1.05, 107.5), Vector3(4.2, 0.75, 7.6), mat_cave_rock)
	for b_spot in [Vector3(11.1, 1.38, 105.6), Vector3(10.7, 1.52, 107.6), Vector3(11.2, 1.34, 109.5)]:
		var sp := SphereMesh.new()
		sp.radius = 1.45
		sp.height = 1.65
		sp.material = mat_cave_rock
		var bi := MeshInstance3D.new()
		bi.mesh = sp
		bi.position = b_spot
		add_child(bi)

	# Glowing bioluminescent crystal clusters inside the cave walls & ceiling!
	var crystal_spots := [
		[Vector3(11.8, -1.9, 105.4), mat_cyan],
		[Vector3(11.9, -1.8, 109.6), mat_violet],
		[Vector3(9.6, -2.1, 105.2), mat_violet],
		[Vector3(9.7, -2.1, 109.8), mat_cyan],
		[Vector3(10.8, 0.65, 106.2), mat_cyan],
		[Vector3(10.8, 0.65, 108.8), mat_violet],
	]
	for cs in crystal_spots:
		var cp: Vector3 = cs[0]
		var cm: Material = cs[1]
		var spire := _add_cylinder(cp, 0.02, 0.14, 0.62, cm)
		spire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spire.rotation_degrees = Vector3(16.0, 0.0, -18.0)

	var cave_light := OmniLight3D.new()
	cave_light.position = Vector3(10.4, -1.25, 107.5)
	cave_light.light_color = Color(0.24, 0.94, 0.96)
	cave_light.light_energy = 1.65
	cave_light.omni_range = 8.5
	cave_light.shadow_enabled = false
	add_child(cave_light)

	# Sunken Captain's Treasure Chest!
	var wood_mat := _make_mat(Color(0.44, 0.26, 0.14), 0.75)
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(1.0, 0.84, 0.22)
	gold_mat.metallic = 0.75
	gold_mat.roughness = 0.20
	gold_mat.emission_enabled = true
	gold_mat.emission = Color(1.0, 0.80, 0.18)
	gold_mat.emission_energy_multiplier = 1.2

	var chest_root := Node3D.new()
	chest_root.position = CHEST_POS
	chest_root.rotation.y = -PI * 0.5
	add_child(chest_root)

	var base_box := BoxMesh.new()
	base_box.size = Vector3(0.92, 0.44, 0.60)
	base_box.material = wood_mat
	var bi := MeshInstance3D.new()
	bi.mesh = base_box
	bi.position = Vector3(0.0, 0.22, 0.0)
	chest_root.add_child(bi)

	var clasp := BoxMesh.new()
	clasp.size = Vector3(0.14, 0.18, 0.64)
	clasp.material = gold_mat
	var ci := MeshInstance3D.new()
	ci.mesh = clasp
	ci.position = Vector3(0.0, 0.36, 0.0)
	chest_root.add_child(ci)

	_chest_lid = Node3D.new()
	_chest_lid.position = Vector3(0.0, 0.44, -0.28)
	chest_root.add_child(_chest_lid)
	var lid_box := BoxMesh.new()
	lid_box.size = Vector3(0.94, 0.22, 0.62)
	lid_box.material = wood_mat
	var li := MeshInstance3D.new()
	li.mesh = lid_box
	li.position = Vector3(0.0, 0.11, 0.28)
	_chest_lid.add_child(li)

	_chest_gold = Node3D.new()
	_chest_gold.position = Vector3(0.0, 0.44, 0.0)
	_chest_gold.visible = false
	chest_root.add_child(_chest_gold)
	var treasure_mound := SphereMesh.new()
	treasure_mound.radius = 0.28
	treasure_mound.height = 0.24
	treasure_mound.material = gold_mat
	var tm := MeshInstance3D.new()
	tm.mesh = treasure_mound
	tm.scale = Vector3(1.3, 0.6, 0.85)
	_chest_gold.add_child(tm)


func _build_wave_ramps() -> void:
	var mat_yellow := _make_mat(Color(0.99, 0.82, 0.20), 0.38)
	var mat_coral := _make_mat(Color(0.96, 0.40, 0.34), 0.40)

	for i in range(WAVE_RAMPS.size()):
		var cfg: Dictionary = WAVE_RAMPS[i]
		var ramp := Node3D.new()
		ramp.name = "WaveRamp_%d" % (i + 1)
		ramp.position = cfg["pos"]
		ramp.rotation.y = float(cfg["yaw"])
		add_child(ramp)

		var deck := BoxMesh.new()
		deck.size = Vector3(3.6, 0.14, 4.4)
		deck.material = mat_yellow
		var di := MeshInstance3D.new()
		di.mesh = deck
		di.position = Vector3(0.0, 0.36, 0.0)
		di.rotation_degrees.x = 16.0
		ramp.add_child(di)

		for sx in [-1.72, 1.72]:
			var rail := BoxMesh.new()
			rail.size = Vector3(0.18, 0.22, 4.4)
			rail.material = mat_coral
			var ri := MeshInstance3D.new()
			ri.mesh = rail
			ri.position = Vector3(sx, 0.44, 0.0)
			ri.rotation_degrees.x = 16.0
			ramp.add_child(ri)

		_ramp_nodes.append(ramp)


func _add_solid_box(pos: Vector3, size: Vector3, mat: Material, with_col: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	body.add_child(inst)
	if with_col:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
	return body


func _add_visual_box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	add_child(inst)
	return inst


func _add_cylinder(pos: Vector3, top_r: float, bot_r: float, h: float, mat: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = h
	mesh.radial_segments = 14
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	add_child(inst)
	return inst


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat
