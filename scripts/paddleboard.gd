extends Node3D
## Rideable coral-and-cream stand-up paddleboard moored in the shallow turquoise
## ocean cove beside Golden Beach and the Sunset Pier.

var _time := 0.0
var _is_ridden := false
var _home_xz := Vector2.ZERO


func _ready() -> void:
	_home_xz = Vector2(position.x, position.z)
	_build_mesh()


func _process(delta: float) -> void:
	_time += delta
	if not _is_ridden:
		position.y = Water.LEVEL + 0.05 + sin(_time * 1.75) * 0.03
		rotation.x = sin(_time * 1.35) * 0.025
		rotation.z = cos(_time * 1.15) * 0.03


func set_ridden(active: bool) -> void:
	_is_ridden = active
	if not active:
		rotation.x = 0.0
		rotation.z = 0.0


func is_ridden() -> bool:
	return _is_ridden


func sync_with_rider(rider_feet_pos: Vector3, yaw: float, speed: float, steer: float, _delta: float) -> void:
	var wave_bob := sin(_time * 2.2) * 0.024
	var nose_lift := clampf(speed / 8.2, 0.0, 1.0) * 0.045
	global_position = Vector3(rider_feet_pos.x, Water.LEVEL + 0.05 + wave_bob, rider_feet_pos.z)
	rotation = Vector3(nose_lift, yaw, clampf(-steer * 0.14, -0.20, 0.20))


func _build_mesh() -> void:
	var mat_cream := _make_mat(Color(0.98, 0.95, 0.86), 0.34)
	var mat_coral := _make_mat(Color(0.96, 0.42, 0.34), 0.36)
	var mat_aqua := _make_mat(Color(0.16, 0.74, 0.76), 0.36)
	var mat_pad := _make_mat(Color(0.22, 0.25, 0.28), 0.88)

	# Main hull board (local -Z is forward nose).
	var body := BoxMesh.new()
	body.size = Vector3(0.84, 0.11, 2.05)
	body.material = mat_cream
	_add_mesh(body, Vector3(0.0, 0.0, 0.0))

	# Rounded nose (-Z) and tail (+Z) caps.
	var nose := CylinderMesh.new()
	nose.top_radius = 0.42
	nose.bottom_radius = 0.40
	nose.height = 0.11
	nose.radial_segments = 16
	nose.material = mat_coral
	_add_mesh(nose, Vector3(0.0, 0.0, -1.02))

	var tail := CylinderMesh.new()
	tail.top_radius = 0.40
	tail.bottom_radius = 0.38
	tail.height = 0.11
	tail.radial_segments = 16
	tail.material = mat_aqua
	_add_mesh(tail, Vector3(0.0, 0.0, 1.02))

	# Racing coral center stripe & non-slip traction pad.
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.16, 0.015, 2.15)
	stripe.material = mat_coral
	_add_mesh(stripe, Vector3(0.0, 0.058, 0.0))

	var pad := BoxMesh.new()
	pad.size = Vector3(0.58, 0.018, 1.18)
	pad.material = mat_pad
	_add_mesh(pad, Vector3(0.0, 0.060, 0.08))

	# Underwater rear skeg fin.
	var fin := BoxMesh.new()
	fin.size = Vector3(0.03, 0.22, 0.28)
	fin.material = mat_aqua
	var fin_inst := _add_mesh(fin, Vector3(0.0, -0.14, 0.95))
	fin_inst.rotation_degrees.x = -18.0


func _add_mesh(mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	add_child(inst)
	return inst


func _make_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat
