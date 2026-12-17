extends Node3D
## High-speed rideable turquoise-and-gold Jet Ski moored beside the Sunset Pier
## with steering handlebars, wave bobbing, airborne pitch, and rooster-tail wake.

var _time := 0.0
var _is_ridden := false
var _stem: Node3D
var _wake_spray: CPUParticles3D


func _ready() -> void:
	_build_mesh()


func _process(delta: float) -> void:
	_time += delta
	if not _is_ridden:
		position.y = Water.LEVEL + 0.08 + sin(_time * 1.9) * 0.035
		rotation.x = sin(_time * 1.4) * 0.025
		rotation.z = cos(_time * 1.2) * 0.03
		if _wake_spray and _wake_spray.emitting:
			_wake_spray.emitting = false


func set_ridden(active: bool) -> void:
	_is_ridden = active
	if not active:
		rotation.x = 0.0
		rotation.z = 0.0
		if _stem:
			_stem.rotation.y = 0.0
		if _wake_spray:
			_wake_spray.emitting = false


func is_ridden() -> bool:
	return _is_ridden


func sync_with_rider(rider_pos: Vector3, yaw: float, speed: float, steer: float, air_height: float, vy: float, delta: float) -> void:
	var wave_bob := (sin(_time * 2.8) * 0.03) if air_height <= 0.02 else 0.0
	global_position = Vector3(rider_pos.x, Water.LEVEL + 0.08 + air_height + wave_bob, rider_pos.z)
	var nose_pitch := clampf(vy * 0.055, -0.32, 0.42) if air_height > 0.04 else clampf(speed / 17.2, 0.0, 1.0) * 0.085
	rotation = Vector3(nose_pitch, yaw, clampf(-steer * 0.22, -0.28, 0.28))
	if _stem:
		_stem.rotation.y = lerpf(_stem.rotation.y, clampf(steer * 0.35, -0.40, 0.40), 1.0 - exp(-12.0 * delta))
	if _wake_spray:
		_wake_spray.emitting = speed > 1.6 and air_height < 0.22


func _build_mesh() -> void:
	var mat_aqua := _make_mat(Color(0.10, 0.76, 0.82), 0.22, 0.25)
	var mat_white := _make_mat(Color(0.97, 0.98, 0.99), 0.26)
	var mat_gold := _make_mat(Color(0.99, 0.78, 0.18), 0.30, 0.20)
	var mat_seat := _make_mat(Color(0.15, 0.17, 0.22), 0.75)
	var mat_chrome := _make_mat(Color(0.86, 0.90, 0.94), 0.16, 0.88)

	# Lower white V-hull + upper turquoise deck cowling (local -Z is forward bow!).
	var lower_hull := BoxMesh.new()
	lower_hull.size = Vector3(0.86, 0.22, 2.05)
	lower_hull.material = mat_white
	_add_mesh(self, lower_hull, Vector3(0.0, 0.06, 0.05))

	var bow := PrismMesh.new()
	bow.size = Vector3(0.84, 0.55, 0.24)
	bow.material = mat_aqua
	var bow_inst := _add_mesh(self, bow, Vector3(0.0, 0.12, -1.18))
	bow_inst.rotation_degrees.x = -90.0

	var upper_body := BoxMesh.new()
	upper_body.size = Vector3(0.76, 0.22, 1.78)
	upper_body.material = mat_aqua
	_add_mesh(self, upper_body, Vector3(0.0, 0.24, 0.02))

	# Sporty golden racing stripe along both flanks.
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.80, 0.06, 1.65)
	stripe.material = mat_gold
	_add_mesh(self, stripe, Vector3(0.0, 0.20, 0.02))

	# Padded straddle saddle.
	var saddle := CapsuleMesh.new()
	saddle.radius = 0.20
	saddle.height = 0.96
	saddle.material = mat_seat
	var sad_inst := _add_mesh(self, saddle, Vector3(0.0, 0.38, 0.24))
	sad_inst.rotation_degrees.x = 90.0

	# Front steering cowling & handlebars.
	_stem = Node3D.new()
	_stem.position = Vector3(0.0, 0.36, -0.46)
	add_child(_stem)

	var shroud := BoxMesh.new()
	shroud.size = Vector3(0.36, 0.32, 0.38)
	shroud.material = mat_white
	var sh_inst := _add_mesh(_stem, shroud, Vector3(0.0, 0.14, 0.0))
	sh_inst.rotation_degrees.x = 22.0

	var bar := CylinderMesh.new()
	bar.top_radius = 0.022
	bar.bottom_radius = 0.022
	bar.height = 0.64
	bar.material = mat_chrome
	var bar_inst := _add_mesh(_stem, bar, Vector3(0.0, 0.34, 0.10))
	bar_inst.rotation_degrees.z = 90.0

	var grip := CylinderMesh.new()
	grip.top_radius = 0.032
	grip.bottom_radius = 0.032
	grip.height = 0.16
	grip.material = mat_gold
	for sx in [-0.26, 0.26]:
		var g := _add_mesh(_stem, grip, Vector3(sx, 0.34, 0.10))
		g.rotation_degrees.z = 90.0

	# Frothy white stern rooster-tail spray (+Z stern).
	var foam_mat := StandardMaterial3D.new()
	foam_mat.albedo_color = Color(0.95, 0.99, 1.0, 0.82)
	foam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var foam_drop := SphereMesh.new()
	foam_drop.radius = 0.075
	foam_drop.height = 0.15
	foam_drop.radial_segments = 6
	foam_drop.rings = 4
	foam_drop.material = foam_mat

	_wake_spray = CPUParticles3D.new()
	_wake_spray.name = "RoosterTailWake"
	_wake_spray.position = Vector3(0.0, 0.08, 1.15)
	_wake_spray.local_coords = false
	_wake_spray.amount = 36
	_wake_spray.lifetime = 0.55
	_wake_spray.emitting = false
	_wake_spray.mesh = foam_drop
	_wake_spray.direction = Vector3(0.0, 0.45, 1.0)
	_wake_spray.spread = 22.0
	_wake_spray.gravity = Vector3(0.0, -7.5, 0.0)
	_wake_spray.initial_velocity_min = 3.2
	_wake_spray.initial_velocity_max = 5.4
	add_child(_wake_spray)


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	parent.add_child(inst)
	return inst


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat
