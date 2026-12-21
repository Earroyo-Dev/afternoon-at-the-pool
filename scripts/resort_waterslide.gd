extends Node3D
## Giant 7.8 m Spiral Resort Waterslide on Golden Sand Beach!
## Features a shaded summit lookout deck, chrome entry ladder, 450-degree
## helical open U-trough chute spiraling down into a straight ocean launch lip
## with rushing water-spray particles.

const BEACH_Y := 0.295
const SLIDE_POS := Vector3(-14.5, BEACH_Y, 49.5)
const HELIX_RADIUS := 2.45
const TOP_Y := 7.25
const HELIX_END_Y := 1.38
const EXIT_Y := 0.74
const RUNOUT_LEN := 5.8
const HELIX_SPLIT := 0.80
const SEGMENTS := 46

var _spray_particles: CPUParticles3D
var _ridden_once := false


func _ready() -> void:
	position = SLIDE_POS
	_build_tower_and_ladder()
	_build_spiral_chute()
	_build_exit_spray()


func get_entry_anchor() -> Vector3:
	return SLIDE_POS + Vector3(0.0, 0.0, -2.55)


func is_player_near_entry(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	var a := get_entry_anchor()
	return Vector2(swimmer.global_position.x - a.x, swimmer.global_position.z - a.z).length() <= 2.25


func mark_ridden() -> bool:
	var first := not _ridden_once
	_ridden_once = true
	return first


func sample_local_point(t: float) -> Vector3:
	var ct := clampf(t, 0.0, 1.0)
	if ct <= HELIX_SPLIT:
		var u := ct / HELIX_SPLIT
		var ang := -PI * 0.5 + u * 2.5 * PI
		var y := lerpf(TOP_Y, HELIX_END_Y, u)
		return Vector3(cos(ang) * HELIX_RADIUS, y, sin(ang) * HELIX_RADIUS)
	var v := (ct - HELIX_SPLIT) / (1.0 - HELIX_SPLIT)
	var y_out := lerpf(HELIX_END_Y, EXIT_Y, v)
	return Vector3(HELIX_RADIUS, y_out, v * RUNOUT_LEN)


func sample_world_pose(t: float) -> Dictionary:
	var ct := clampf(t, 0.0, 1.0)
	var p := global_position + sample_local_point(ct)
	var p_ahead := global_position + sample_local_point(minf(ct + 0.015, 1.0))
	if ct >= 0.985:
		p_ahead = p + Vector3(0.0, -0.10, 1.0)
	var dir := (p_ahead - p).normalized()
	var yaw := atan2(-dir.x, -dir.z)
	var pitch := atan2(dir.y, Vector2(dir.x, dir.z).length())
	return {
		"position": p + Vector3(0.0, 0.62, 0.0),
		"yaw": yaw,
		"pitch": pitch,
		"direction": dir,
	}


func get_exit_launch_velocity() -> Vector3:
	return Vector3(0.0, 2.8, 7.6)


func _build_tower_and_ladder() -> void:
	var mat_steel := _make_mat(Color(0.92, 0.94, 0.96), 0.35, 0.4)
	var mat_wood := _make_mat(Color(0.74, 0.54, 0.34), 0.76)
	var mat_coral := _make_mat(Color(0.98, 0.40, 0.32), 0.42)
	var mat_aqua := _make_mat(Color(0.14, 0.80, 0.86), 0.36)
	var mat_yellow := _make_mat(Color(1.0, 0.84, 0.24), 0.45)
	var mat_chrome := _make_mat(Color(0.86, 0.90, 0.94), 0.18, 0.85)

	# Central heavy steel mast & concrete sand footing.
	_add_solid_cyl(Vector3(0.0, 3.8, 0.0), 0.34, 0.42, 7.6, mat_steel)
	_add_solid_cyl(Vector3(0.0, 0.16, 0.0), 1.05, 1.18, 0.32, mat_wood)

	# Spiral support struts holding the chute around the tower.
	for strut_i in range(6):
		var st_t := 0.14 + float(strut_i) * 0.13
		var pt := sample_local_point(st_t)
		var arm_len := Vector2(pt.x, pt.z).length()
		var arm := _add_box(Vector3(pt.x * 0.5, pt.y - 0.16, pt.z * 0.5), Vector3(0.14, 0.14, arm_len), mat_steel)
		arm.rotation.y = atan2(-pt.x, -pt.z)

	# Exit chute support stilts planted solidly into the shore slope.
	for sz in [1.4, 3.8]:
		_add_solid_cyl(Vector3(HELIX_RADIUS, -0.45, sz), 0.12, 0.14, 2.8, mat_steel)

	# Summit timber launch platform (top at y = 7.35) + colorful striped canopy roof!
	_add_box(Vector3(0.0, TOP_Y - 0.08, -1.25), Vector3(2.8, 0.18, 3.0), mat_wood)
	for px in [-1.25, 1.25]:
		for pz in [-2.6, 0.1]:
			_add_box(Vector3(px, TOP_Y + 1.18, pz), Vector3(0.14, 2.4, 0.14), mat_steel)
	_add_box(Vector3(0.0, TOP_Y + 2.42, -1.25), Vector3(3.2, 0.18, 3.4), mat_coral)
	_add_box(Vector3(0.0, TOP_Y + 2.58, -1.25), Vector3(2.1, 0.16, 2.2), mat_yellow)

	# Chrome access ladder climbing straight up the north face (z = -2.45).
	for lx in [-0.30, 0.30]:
		_add_cyl(Vector3(lx, TOP_Y * 0.5, -2.48), 0.032, 0.032, TOP_Y + 0.6, mat_chrome)
	var rung_count := 16
	for r in range(rung_count):
		var ry := 0.42 + float(r) * (TOP_Y / float(rung_count))
		var rung := _add_cyl(Vector3(0.0, ry, -2.48), 0.022, 0.022, 0.60, mat_chrome)
		rung.rotation_degrees.z = 90.0

	# Cheerful "WATERSLIDE" resort sign arch at the ladder entrance!
	for sx in [-0.88, 0.88]:
		_add_box(Vector3(sx, 1.35, -2.55), Vector3(0.12, 2.7, 0.12), mat_aqua)
	_add_box(Vector3(0.0, 2.55, -2.55), Vector3(2.15, 0.44, 0.14), mat_coral)
	var sign_lbl := Label3D.new()
	sign_lbl.text = "WATERSLIDE"
	sign_lbl.position = Vector3(0.0, 2.55, -2.64)
	sign_lbl.rotation_degrees.y = 180.0
	sign_lbl.font_size = 44
	sign_lbl.pixel_size = 0.006
	sign_lbl.modulate = Color(1.0, 0.94, 0.42)
	sign_lbl.outline_size = 8
	add_child(sign_lbl)


func _build_spiral_chute() -> void:
	var mat_aqua := _make_mat(Color(0.12, 0.80, 0.90), 0.24)
	var mat_coral := _make_mat(Color(0.98, 0.44, 0.34), 0.28)
	var mat_yellow := _make_mat(Color(1.0, 0.84, 0.24), 0.28)
	var mat_water := StandardMaterial3D.new()
	mat_water.albedo_color = Color(0.54, 0.96, 1.0, 0.70)
	mat_water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_water.roughness = 0.08

	for i in range(SEGMENTS):
		var t0 := float(i) / float(SEGMENTS)
		var t1 := float(i + 1) / float(SEGMENTS)
		var p0 := sample_local_point(t0)
		var p1 := sample_local_point(t1)
		var mid := (p0 + p1) * 0.5
		var seg_len := p0.distance_to(p1) * 1.15

		var seg_node := Node3D.new()
		var dir := (p1 - p0).normalized()
		seg_node.transform = Transform3D(Basis.looking_at(dir, Vector3.UP), mid)
		add_child(seg_node)

		var band_mat := mat_aqua if (i % 4 < 2) else (mat_coral if i % 4 == 2 else mat_yellow)

		# Curved U-trough bed + raised left/right walls + sparkling water film.
		var floor_mi := _make_box_node(Vector3(1.16, 0.12, seg_len), band_mat)
		seg_node.add_child(floor_mi)

		var water_mi := _make_box_node(Vector3(0.96, 0.03, seg_len * 1.02), mat_water)
		water_mi.position = Vector3(0.0, 0.075, 0.0)
		water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		seg_node.add_child(water_mi)

		for sx in [-1.0, 1.0]:
			var wall := _make_box_node(Vector3(0.12, 0.54, seg_len), band_mat)
			wall.position = Vector3(sx * 0.62, 0.24, 0.0)
			wall.rotation_degrees.z = sx * -20.0
			seg_node.add_child(wall)


func _build_exit_spray() -> void:
	_spray_particles = CPUParticles3D.new()
	_spray_particles.name = "WaterslideSpray"
	_spray_particles.position = Vector3(HELIX_RADIUS, EXIT_Y + 0.12, RUNOUT_LEN)
	_spray_particles.amount = 36
	_spray_particles.lifetime = 0.75
	_spray_particles.direction = Vector3(0.0, 0.25, 1.0)
	_spray_particles.spread = 22.0
	_spray_particles.gravity = Vector3(0.0, -7.5, 0.0)
	_spray_particles.initial_velocity_min = 3.2
	_spray_particles.initial_velocity_max = 5.4

	var foam_mat := StandardMaterial3D.new()
	foam_mat.albedo_color = Color(0.92, 0.98, 1.0, 0.78)
	foam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	foam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var drop := SphereMesh.new()
	drop.radius = 0.09
	drop.height = 0.18
	drop.material = foam_mat
	_spray_particles.mesh = drop
	_spray_particles.emitting = true
	add_child(_spray_particles)


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m


func _make_box_node(size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	return mi


func _add_box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := _make_box_node(size, mat)
	mi.position = pos
	add_child(mi)
	return mi


func _add_cyl(pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	cm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	add_child(mi)
	return mi


func _add_solid_cyl(pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = maxf(r_top, r_bot)
	shape.height = h
	col.shape = shape
	body.add_child(col)
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	cm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	body.add_child(mi)
	add_child(body)
	return body
