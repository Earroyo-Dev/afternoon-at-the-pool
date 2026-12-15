extends Node3D
## Rideable giant pink inflatable flamingo float moored in the turquoise ocean
## cove once unlocked at the Surf & Shell Kiosk.

var _time := 0.0
var _is_ridden := false


func _ready() -> void:
	_build_mesh()


func _process(delta: float) -> void:
	_time += delta
	if not _is_ridden:
		position.y = Water.LEVEL + 0.08 + sin(_time * 1.6) * 0.035
		rotation.x = sin(_time * 1.2) * 0.025
		rotation.z = cos(_time * 1.1) * 0.028


func set_ridden(active: bool) -> void:
	_is_ridden = active
	if not active:
		rotation.x = 0.0
		rotation.z = 0.0


func is_ridden() -> bool:
	return _is_ridden


func sync_with_rider(rider_pos: Vector3, yaw: float, _speed: float, steer: float, _delta: float) -> void:
	var bob := sin(_time * 2.0) * 0.03
	global_position = Vector3(rider_pos.x, Water.LEVEL + 0.08 + bob, rider_pos.z)
	rotation = Vector3(0.0, yaw, clampf(-steer * 0.12, -0.16, 0.16))


func _build_mesh() -> void:
	var pink := _make_mat(Color(0.98, 0.36, 0.62), 0.26)
	var light_pink := _make_mat(Color(1.0, 0.64, 0.78), 0.30)
	var white := _make_mat(Color(0.98, 0.98, 0.98), 0.25)
	var dark := _make_mat(Color(0.12, 0.12, 0.15), 0.20)

	# Plump inflatable ring tube.
	var ring := TorusMesh.new()
	ring.inner_radius = 0.42
	ring.outer_radius = 0.88
	ring.rings = 24
	ring.ring_segments = 14
	ring.material = pink
	_add_mesh(ring, Vector3(0.0, 0.14, 0.0))

	# Side wing cushions.
	var wing := CapsuleMesh.new()
	wing.radius = 0.16
	wing.height = 0.82
	wing.material = light_pink
	for sx in [-0.74, 0.74]:
		var w := _add_mesh(wing, Vector3(sx, 0.30, 0.06))
		w.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	# Tail feather tuft at +Z.
	var tail := PrismMesh.new()
	tail.size = Vector3(0.36, 0.34, 0.28)
	tail.material = light_pink
	var t_inst := _add_mesh(tail, Vector3(0.0, 0.34, 0.80))
	t_inst.rotation_degrees.x = -24.0

	# Tall graceful flamingo neck at -Z front.
	var neck_low := CylinderMesh.new()
	neck_low.top_radius = 0.11
	neck_low.bottom_radius = 0.15
	neck_low.height = 0.78
	neck_low.material = pink
	var nl := _add_mesh(neck_low, Vector3(0.0, 0.56, -0.70))
	nl.rotation_degrees.x = -14.0

	var head := SphereMesh.new()
	head.radius = 0.17
	head.height = 0.34
	head.material = pink
	_add_mesh(head, Vector3(0.0, 0.98, -0.80))

	# Two-tone white & dark curved flamingo beak.
	var beak_base := SphereMesh.new()
	beak_base.radius = 0.085
	beak_base.height = 0.20
	beak_base.material = white
	var bb := _add_mesh(beak_base, Vector3(0.0, 0.95, -0.96))
	bb.rotation_degrees.x = 65.0

	var beak_tip := CylinderMesh.new()
	beak_tip.top_radius = 0.02
	beak_tip.bottom_radius = 0.065
	beak_tip.height = 0.16
	beak_tip.material = dark
	var bt := _add_mesh(beak_tip, Vector3(0.0, 0.87, -1.03))
	bt.rotation_degrees.x = 150.0

	# Cheerful eyes.
	var eye := SphereMesh.new()
	eye.radius = 0.028
	eye.height = 0.056
	eye.material = dark
	for sx in [-0.13, 0.13]:
		_add_mesh(eye, Vector3(sx, 1.01, -0.86))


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
