extends Node3D
## Evening & daytime Beach Bonfire on Golden Sand Beach!
## Features a coastal stone fire ring, 3 sit-on driftwood log benches,
## a leaning acoustic beach guitar, flickering flames + rising golden embers,
## and marshmallow skewer roasting.

const BEACH_Y := 0.295
const BONFIRE_POS := Vector3(13.5, BEACH_Y, 45.5)

var _time := 0.0
var _evening_intensity := 0.0
var _outer_flame: MeshInstance3D
var _inner_flame: MeshInstance3D
var _fire_light: OmniLight3D
var _embers: CPUParticles3D
var _bonfire_benches: Array[Dictionary] = []
var _roasted_once := false


func _ready() -> void:
	position = BONFIRE_POS
	_build_fire_ring_and_flames()
	_build_driftwood_logs_and_guitar()


func _process(delta: float) -> void:
	_time += delta
	var flicker := 1.0 + 0.14 * sin(_time * 9.5) + 0.08 * cos(_time * 15.2)
	if _outer_flame:
		_outer_flame.scale = Vector3(1.0 + 0.06 * sin(_time * 7.0), flicker, 1.0 + 0.06 * cos(_time * 8.3))
		_outer_flame.rotation.y = _time * 0.9
	if _inner_flame:
		_inner_flame.scale = Vector3(1.0, 0.92 + 0.16 * cos(_time * 11.4), 1.0)
	if _fire_light:
		var base_energy := lerpf(1.15, 2.35, _evening_intensity)
		_fire_light.light_energy = base_energy * flicker


func set_evening_intensity(intensity: float) -> void:
	_evening_intensity = clampf(intensity, 0.0, 1.0)


func get_bonfire_anchor() -> Vector3:
	return BONFIRE_POS


func get_bonfire_benches() -> Array[Dictionary]:
	return _bonfire_benches


func mark_roasted() -> bool:
	var first := not _roasted_once
	_roasted_once = true
	return first


func is_embers_emitting() -> bool:
	return _embers != null and _embers.emitting


func _build_fire_ring_and_flames() -> void:
	var mat_stone := _make_mat(Color(0.52, 0.50, 0.47), 0.88)
	var mat_char_wood := _make_mat(Color(0.26, 0.17, 0.11), 0.90)

	# 10 smooth river stones forming the beach fire pit ring.
	for i in range(10):
		var ang := float(i) * TAU / 10.0
		var stone := SphereMesh.new()
		stone.radius = 0.20
		stone.height = 0.24
		stone.material = mat_stone
		var si := MeshInstance3D.new()
		si.mesh = stone
		si.position = Vector3(cos(ang) * 0.82, 0.08, sin(ang) * 0.82)
		si.rotation.y = ang
		add_child(si)

	# Crisscrossed campfire logs in the center.
	for i in range(4):
		var log_cyl := CylinderMesh.new()
		log_cyl.top_radius = 0.075
		log_cyl.bottom_radius = 0.09
		log_cyl.height = 1.15
		log_cyl.material = mat_char_wood
		var li := MeshInstance3D.new()
		li.mesh = log_cyl
		li.position = Vector3(0.0, 0.18, 0.0)
		li.rotation_degrees = Vector3(72.0, float(i) * 45.0, 0.0)
		add_child(li)

	# Outer coral-orange & inner golden-yellow flickering flames.
	var mat_outer := StandardMaterial3D.new()
	mat_outer.albedo_color = Color(1.0, 0.44, 0.12, 0.88)
	mat_outer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_outer.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 0.03
	outer_mesh.bottom_radius = 0.42
	outer_mesh.height = 0.92
	outer_mesh.radial_segments = 10
	outer_mesh.material = mat_outer
	_outer_flame = MeshInstance3D.new()
	_outer_flame.mesh = outer_mesh
	_outer_flame.position = Vector3(0.0, 0.52, 0.0)
	_outer_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_outer_flame)

	var mat_inner := StandardMaterial3D.new()
	mat_inner.albedo_color = Color(1.0, 0.92, 0.36, 0.94)
	mat_inner.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_inner.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 0.02
	inner_mesh.bottom_radius = 0.24
	inner_mesh.height = 0.64
	inner_mesh.radial_segments = 8
	inner_mesh.material = mat_inner
	_inner_flame = MeshInstance3D.new()
	_inner_flame.mesh = inner_mesh
	_inner_flame.position = Vector3(0.0, 0.42, 0.0)
	_inner_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_inner_flame)

	# Rising glowing golden embers!
	_embers = CPUParticles3D.new()
	_embers.name = "BonfireEmbers"
	_embers.position = Vector3(0.0, 0.55, 0.0)
	_embers.amount = 28
	_embers.lifetime = 1.6
	_embers.direction = Vector3(0.08, 1.0, 0.05)
	_embers.spread = 22.0
	_embers.gravity = Vector3(0.0, 0.65, 0.0)
	_embers.initial_velocity_min = 0.75
	_embers.initial_velocity_max = 1.45
	_embers.scale_amount_min = 0.6
	_embers.scale_amount_max = 1.2
	var ember_mat := StandardMaterial3D.new()
	ember_mat.albedo_color = Color(1.0, 0.76, 0.22)
	ember_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ember_box := BoxMesh.new()
	ember_box.size = Vector3(0.045, 0.045, 0.045)
	ember_box.material = ember_mat
	_embers.mesh = ember_box
	_embers.emitting = true
	add_child(_embers)

	_fire_light = OmniLight3D.new()
	_fire_light.position = Vector3(0.0, 0.95, 0.0)
	_fire_light.light_color = Color(1.0, 0.66, 0.28)
	_fire_light.light_energy = 1.35
	_fire_light.omni_range = 12.5
	_fire_light.shadow_enabled = false
	add_child(_fire_light)


func _build_driftwood_logs_and_guitar() -> void:
	var mat_driftwood := _make_mat(Color(0.68, 0.56, 0.42), 0.84)
	var mat_spruce := _make_mat(Color(0.88, 0.64, 0.32), 0.46)
	var mat_mahogany := _make_mat(Color(0.36, 0.20, 0.12), 0.58)
	var mat_ivory := _make_mat(Color(0.98, 0.96, 0.90), 0.45)

	# 3 sit-on driftwood log seats arranged at 2.45 m radius (north, west, east) facing the fire!
	var log_configs := [
		{"offset": Vector3(0.0, 0.0, -2.55), "rot_y": 0.0, "seat_yaw": PI, "stand_dir": Vector3(0.0, 0.0, -1.0)},
		{"offset": Vector3(-2.55, 0.0, 0.15), "rot_y": PI * 0.5, "seat_yaw": -PI * 0.5, "stand_dir": Vector3(-1.0, 0.0, 0.0)},
		{"offset": Vector3(2.55, 0.0, 0.15), "rot_y": -PI * 0.5, "seat_yaw": PI * 0.5, "stand_dir": Vector3(1.0, 0.0, 0.0)},
	]
	for cfg in log_configs:
		var off: Vector3 = cfg["offset"]
		var body := StaticBody3D.new()
		body.position = off + Vector3(0.0, 0.22, 0.0)
		body.rotation.y = float(cfg["rot_y"])
		var col := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = Vector3(1.85, 0.42, 0.46)
		col.shape = box_shape
		body.add_child(col)

		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.21
		log_mesh.bottom_radius = 0.23
		log_mesh.height = 1.88
		log_mesh.radial_segments = 12
		log_mesh.material = mat_driftwood
		var lmi := MeshInstance3D.new()
		lmi.mesh = log_mesh
		lmi.rotation_degrees.z = 90.0
		body.add_child(lmi)
		add_child(body)

		var sdir: Vector3 = cfg["stand_dir"]
		_bonfire_benches.append({
			"seat": BONFIRE_POS + off + Vector3(0.0, 0.80, 0.0),
			"yaw": float(cfg["seat_yaw"]),
			"stand": BONFIRE_POS + off + sdir * 0.95 + Vector3(0.0, 1.08, 0.0),
		})

	# Leaning acoustic beach guitar beside the east driftwood log!
	var guitar := Node3D.new()
	guitar.position = Vector3(2.15, 0.36, -0.78)
	guitar.rotation_degrees = Vector3(-22.0, -35.0, 12.0)
	add_child(guitar)

	var lower_bout := CylinderMesh.new()
	lower_bout.top_radius = 0.21
	lower_bout.bottom_radius = 0.21
	lower_bout.height = 0.09
	lower_bout.material = mat_spruce
	var lb := MeshInstance3D.new()
	lb.mesh = lower_bout
	lb.rotation_degrees.x = 90.0
	guitar.add_child(lb)

	var upper_bout := CylinderMesh.new()
	upper_bout.top_radius = 0.16
	upper_bout.bottom_radius = 0.16
	upper_bout.height = 0.09
	upper_bout.material = mat_spruce
	var ub := MeshInstance3D.new()
	ub.mesh = upper_bout
	ub.position = Vector3(0.0, 0.22, 0.0)
	ub.rotation_degrees.x = 90.0
	guitar.add_child(ub)

	var hole := CylinderMesh.new()
	hole.top_radius = 0.065
	hole.bottom_radius = 0.065
	hole.height = 0.10
	hole.material = mat_mahogany
	var hi := MeshInstance3D.new()
	hi.mesh = hole
	hi.position = Vector3(0.0, 0.12, 0.0)
	hi.rotation_degrees.x = 90.0
	guitar.add_child(hi)

	var neck := BoxMesh.new()
	neck.size = Vector3(0.065, 0.52, 0.035)
	neck.material = mat_mahogany
	var ni := MeshInstance3D.new()
	ni.mesh = neck
	ni.position = Vector3(0.0, 0.54, 0.0)
	guitar.add_child(ni)

	# Cozy wicker marshmallow basket beside the north-west side of the fire ring.
	var basket := CylinderMesh.new()
	basket.top_radius = 0.20
	basket.bottom_radius = 0.15
	basket.height = 0.22
	basket.material = mat_spruce
	var bi := MeshInstance3D.new()
	bi.mesh = basket
	bi.position = Vector3(-1.15, 0.11, -1.05)
	add_child(bi)
	for mx in [-0.06, 0.05]:
		for mz in [-0.05, 0.05]:
			var m_mesh := CylinderMesh.new()
			m_mesh.top_radius = 0.042
			m_mesh.bottom_radius = 0.042
			m_mesh.height = 0.07
			m_mesh.material = mat_ivory
			var mmi := MeshInstance3D.new()
			mmi.mesh = m_mesh
			mmi.position = Vector3(-1.15 + mx, 0.23, -1.05 + mz)
			add_child(mmi)


func _make_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m
