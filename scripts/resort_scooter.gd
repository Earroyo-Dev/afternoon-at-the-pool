extends Node3D
## Rideable mint-aqua & cedar beach cruiser scooter parked outside the pool's
## South Beach Gate for fast open-world cruising around the Beach Club & Resort.

var _front_wheel: Node3D
var _rear_wheel: Node3D
var _stem: Node3D
var _mat_frame: StandardMaterial3D
var _mat_grip: StandardMaterial3D
var _is_ridden := false

const PAINTS := {
	"mint": {"frame": Color(0.18, 0.78, 0.76), "grip": Color(0.96, 0.44, 0.34), "emit": 0.0},
	"coral": {"frame": Color(0.96, 0.40, 0.34), "grip": Color(0.99, 0.82, 0.22), "emit": 0.0},
	"pineapple": {"frame": Color(0.98, 0.80, 0.18), "grip": Color(0.14, 0.68, 0.58), "emit": 0.0},
	"neon": {"frame": Color(0.14, 0.18, 0.36), "grip": Color(0.18, 0.96, 0.96), "emit": 1.3},
}


func _ready() -> void:
	_build_mesh()
	apply_paint(SaveGame.get_scooter_paint())


func apply_paint(paint_id: String) -> void:
	var p: Dictionary = PAINTS.get(paint_id, PAINTS["mint"])
	if _mat_frame:
		_mat_frame.albedo_color = p["frame"]
	if _mat_grip:
		_mat_grip.albedo_color = p["grip"]
		var em := float(p["emit"])
		_mat_grip.emission_enabled = em > 0.01
		_mat_grip.emission = p["grip"]
		_mat_grip.emission_energy_multiplier = em


func set_ridden(active: bool) -> void:
	_is_ridden = active
	if not active and _stem:
		_stem.rotation.y = 0.0


func is_ridden() -> bool:
	return _is_ridden


func sync_with_rider(rider_feet_pos: Vector3, yaw: float, speed: float, steer: float, delta: float) -> void:
	global_position = Vector3(rider_feet_pos.x, rider_feet_pos.y + 0.02, rider_feet_pos.z)
	rotation = Vector3(0.0, yaw, clampf(-steer * 0.16, -0.22, 0.22))
	if _stem:
		_stem.rotation.y = lerpf(_stem.rotation.y, clampf(steer * 0.35, -0.42, 0.42), 1.0 - exp(-12.0 * delta))
	var wheel_spin := speed * delta / 0.16
	if _front_wheel:
		_front_wheel.rotation.x -= wheel_spin
	if _rear_wheel:
		_rear_wheel.rotation.x -= wheel_spin


func _build_mesh() -> void:
	_mat_frame = _make_mat(Color(0.18, 0.78, 0.76), 0.26, 0.25)
	var mat_wood := _make_mat(Color(0.78, 0.58, 0.38), 0.72)
	var mat_chrome := _make_mat(Color(0.86, 0.90, 0.94), 0.16, 0.88)
	var mat_tire := _make_mat(Color(0.14, 0.15, 0.17), 0.82)
	var mat_rim := _make_mat(Color(0.96, 0.96, 0.94), 0.35)
	_mat_grip = _make_mat(Color(0.96, 0.44, 0.34), 0.42)

	# Cedar deck footboard (local -Z is forward!).
	var deck := BoxMesh.new()
	deck.size = Vector3(0.32, 0.06, 0.92)
	deck.material = mat_wood
	_add_mesh(self, deck, Vector3(0.0, 0.18, 0.02))

	# Painted lower chassis rails.
	var frame := BoxMesh.new()
	frame.size = Vector3(0.36, 0.05, 0.96)
	frame.material = _mat_frame
	_add_mesh(self, frame, Vector3(0.0, 0.14, 0.02))

	# Front & rear wheels.
	_front_wheel = _build_wheel(Vector3(0.0, 0.16, -0.46), mat_tire, mat_rim)
	_rear_wheel = _build_wheel(Vector3(0.0, 0.16, 0.46), mat_tire, mat_rim)

	# Steering column & handlebars at -Z front.
	_stem = Node3D.new()
	_stem.position = Vector3(0.0, 0.20, -0.42)
	add_child(_stem)

	var post := CylinderMesh.new()
	post.top_radius = 0.028
	post.bottom_radius = 0.032
	post.height = 0.98
	post.radial_segments = 10
	post.material = mat_chrome
	var post_inst := _add_mesh(_stem, post, Vector3(0.0, 0.48, 0.06))
	post_inst.rotation_degrees.x = 12.0

	var bar := CylinderMesh.new()
	bar.top_radius = 0.022
	bar.bottom_radius = 0.022
	bar.height = 0.62
	bar.radial_segments = 10
	bar.material = mat_chrome
	var bar_inst := _add_mesh(_stem, bar, Vector3(0.0, 0.95, 0.16))
	bar_inst.rotation_degrees.z = 90.0

	var grip := CylinderMesh.new()
	grip.top_radius = 0.032
	grip.bottom_radius = 0.032
	grip.height = 0.16
	grip.radial_segments = 10
	grip.material = _mat_grip
	for side in [-0.26, 0.26]:
		var g := _add_mesh(_stem, grip, Vector3(side, 0.95, 0.16))
		g.rotation_degrees.z = 90.0

	# Cheerful front headlight lamp.
	var lamp_mat := StandardMaterial3D.new()
	lamp_mat.albedo_color = Color(1.0, 0.95, 0.78)
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color(1.0, 0.92, 0.68)
	lamp_mat.emission_energy_multiplier = 1.6
	var lamp := SphereMesh.new()
	lamp.radius = 0.065
	lamp.height = 0.13
	lamp.material = lamp_mat
	_add_mesh(_stem, lamp, Vector3(0.0, 0.80, 0.06))


func _build_wheel(pos: Vector3, mat_tire: Material, mat_rim: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	add_child(pivot)

	var tire := CylinderMesh.new()
	tire.top_radius = 0.16
	tire.bottom_radius = 0.16
	tire.height = 0.11
	tire.radial_segments = 14
	tire.material = mat_tire
	var t := _add_mesh(pivot, tire, Vector3.ZERO)
	t.rotation_degrees.z = 90.0

	var rim := CylinderMesh.new()
	rim.top_radius = 0.095
	rim.bottom_radius = 0.095
	rim.height = 0.12
	rim.radial_segments = 12
	rim.material = mat_rim
	var r := _add_mesh(pivot, rim, Vector3.ZERO)
	r.rotation_degrees.z = 90.0
	return pivot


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
