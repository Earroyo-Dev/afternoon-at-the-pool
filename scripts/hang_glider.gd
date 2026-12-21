extends Node3D
## Lighthouse Island Tropical Hang Glider Launch Ramp & Flying Delta Wing!
## Perched on Lighthouse Island's elevated rocky bluff facing north over the
## Turquoise Ocean, Sunset Pier, Golden Beach, and Pool Courtyard.

const BLUFF_Y := 1.52
const LAUNCH_POS := Vector3(21.2, BLUFF_Y, 105.6)

var _time := 0.0
var _flying := false
var _flown_once := false
var _windsock: Node3D
var _wing_root: Node3D
var _trail_left: CPUParticles3D
var _trail_right: CPUParticles3D


func _ready() -> void:
	_build_launch_ramp()
	_build_delta_wing()
	_reset_wing_to_ramp()


func _process(delta: float) -> void:
	_time += delta
	if _windsock:
		_windsock.rotation_degrees.y = sin(_time * 2.4) * 14.0
		_windsock.rotation_degrees.x = 76.0 + cos(_time * 4.2) * 8.0


func get_launch_anchor() -> Vector3:
	return LAUNCH_POS + Vector3(0.0, 0.0, 0.55)


func get_takeoff_position() -> Vector3:
	return LAUNCH_POS + Vector3(0.0, 1.55, -1.5)


func is_player_near_launch(swimmer: Node3D) -> bool:
	if swimmer == null or _flying:
		return false
	var a := get_launch_anchor()
	return Vector2(swimmer.global_position.x - a.x, swimmer.global_position.z - a.z).length() <= 2.65 and swimmer.global_position.y >= 1.2


func mark_flown() -> bool:
	var first := not _flown_once
	_flown_once = true
	return first


func is_flying() -> bool:
	return _flying


func set_flying(active: bool) -> void:
	_flying = active
	if _trail_left:
		_trail_left.emitting = active
	if _trail_right:
		_trail_right.emitting = active
	if not active:
		_reset_wing_to_ramp()


func sync_with_rider(rider_pos: Vector3, yaw: float, bank_roll: float, pitch_angle: float) -> void:
	if _wing_root == null:
		return
	_wing_root.global_position = rider_pos + Vector3(0.0, 0.92, 0.0)
	_wing_root.rotation = Vector3(pitch_angle, yaw, bank_roll)


func _reset_wing_to_ramp() -> void:
	if _wing_root == null:
		return
	_wing_root.global_position = LAUNCH_POS + Vector3(0.0, 1.28, -0.55)
	_wing_root.rotation = Vector3(deg_to_rad(8.0), 0.0, 0.0)


func _build_launch_ramp() -> void:
	var mat_wood := _make_mat(Color(0.76, 0.57, 0.37), 0.76)
	var mat_wood_dark := _make_mat(Color(0.44, 0.29, 0.18), 0.82)
	var mat_coral := _make_mat(Color(0.98, 0.40, 0.30), 0.48)
	var mat_white := _make_mat(Color(0.98, 0.98, 0.96), 0.48)

	var ramp_root := Node3D.new()
	ramp_root.position = LAUNCH_POS
	add_child(ramp_root)

	# Solid timber takeoff deck extending north off Lighthouse Island bluff.
	_add_solid_box(ramp_root, Vector3(0.0, 0.08, 0.0), Vector3(2.8, 0.16, 3.8), mat_wood)
	for sx in [-1.15, 1.15]:
		for sz in [-1.55, 0.2]:
			_add_cyl(ramp_root, Vector3(sx, -0.62, sz), 0.11, 0.13, 1.4, mat_wood_dark)

	# Painted white-and-coral takeoff chevrons pointing north toward the resort!
	for cz in [0.5, -0.5, -1.35]:
		_add_box(ramp_root, Vector3(0.0, 0.17, cz), Vector3(1.4, 0.02, 0.26), mat_coral)

	# Wooden launch rack holding the glider wing at rest.
	for sx in [-0.75, 0.75]:
		_add_box(ramp_root, Vector3(sx, 0.62, -0.55), Vector3(0.09, 1.12, 0.09), mat_wood_dark)

	# Fluttering coastal windsock pole on the east side of the ramp!
	_add_cyl(ramp_root, Vector3(1.25, 1.35, -1.6), 0.032, 0.042, 2.7, mat_white)
	_windsock = Node3D.new()
	_windsock.position = Vector3(1.25, 2.55, -1.6)
	ramp_root.add_child(_windsock)
	_add_cyl(_windsock, Vector3(0.0, -0.22, 0.0), 0.12, 0.10, 0.34, mat_coral)
	_add_cyl(_windsock, Vector3(0.0, -0.54, 0.0), 0.10, 0.075, 0.32, mat_white)
	_add_cyl(_windsock, Vector3(0.0, -0.82, 0.0), 0.075, 0.05, 0.26, mat_coral)

	# Golden "GLIDER" plaque facing the bluff approach!
	_add_box(ramp_root, Vector3(-1.25, 1.15, 1.45), Vector3(0.10, 2.1, 0.10), mat_wood_dark)
	_add_box(ramp_root, Vector3(-1.25, 2.05, 1.45), Vector3(1.55, 0.38, 0.12), mat_wood_dark)
	var lbl := Label3D.new()
	lbl.text = "GLIDER"
	lbl.position = Vector3(-1.25, 2.05, 1.53)
	lbl.font_size = 44
	lbl.pixel_size = 0.006
	lbl.modulate = Color(1.0, 0.90, 0.38)
	lbl.outline_size = 8
	ramp_root.add_child(lbl)


func _build_delta_wing() -> void:
	var mat_coral := _make_mat(Color(0.98, 0.36, 0.28), 0.36)
	var mat_gold := _make_mat(Color(1.0, 0.84, 0.22), 0.36)
	var mat_aqua := _make_mat(Color(0.14, 0.84, 0.90), 0.36)
	var mat_frame := _make_mat(Color(0.92, 0.94, 0.96), 0.22, 0.65)

	_wing_root = Node3D.new()
	_wing_root.name = "DeltaWingGlider"
	add_child(_wing_root)

	# Swept tropical 3-color delta sail (nose at -Z, trailing edge at +Z, span ~4.0 m).
	var center_sail := _add_box(_wing_root, Vector3(0.0, 0.0, -0.15), Vector3(0.75, 0.05, 1.65), mat_gold)
	center_sail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	for sx in [-1.0, 1.0]:
		var inner_wing := _add_box(_wing_root, Vector3(sx * 0.78, -0.04, 0.08), Vector3(1.22, 0.045, 1.28), mat_coral)
		inner_wing.rotation_degrees = Vector3(0.0, sx * -24.0, sx * -6.0)
		var outer_wing := _add_box(_wing_root, Vector3(sx * 1.62, -0.11, 0.42), Vector3(0.98, 0.04, 0.86), mat_aqua)
		outer_wing.rotation_degrees = Vector3(0.0, sx * -28.0, sx * -9.0)
		var leading_bar := _add_cyl(_wing_root, Vector3(sx * 1.05, -0.05, -0.08), 0.024, 0.024, 2.38, mat_frame)
		leading_bar.rotation_degrees = Vector3(90.0, sx * -62.0, 0.0)
		# Aluminum trapeze control frame hanging underneath for the pilot's hands.
		var strut := _add_cyl(_wing_root, Vector3(sx * 0.26, -0.36, -0.18), 0.018, 0.018, 0.74, mat_frame)
		strut.rotation_degrees.z = sx * -20.0

	var handle_bar := _add_cyl(_wing_root, Vector3(0.0, -0.70, -0.18), 0.020, 0.020, 0.82, mat_frame)
	handle_bar.rotation_degrees.z = 90.0

	# White coastal wind-ribbon particle trails off both wingtips!
	_trail_left = _make_wingtip_trail(Vector3(-2.05, -0.15, 0.70))
	_trail_right = _make_wingtip_trail(Vector3(2.05, -0.15, 0.70))
	_wing_root.add_child(_trail_left)
	_wing_root.add_child(_trail_right)


func _make_wingtip_trail(pos: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = 24
	p.lifetime = 0.55
	p.direction = Vector3(0.0, 0.0, 1.0)
	p.spread = 4.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 1.0, 1.0, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sm := SphereMesh.new()
	sm.radius = 0.055
	sm.height = 0.11
	sm.material = mat
	p.mesh = sm
	p.emitting = false
	return p


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_solid_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> StaticBody3D:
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
	body.add_child(mi)
	parent.add_child(body)
	return body


func _add_cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 12
	cm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	parent.add_child(mi)
	return mi
