extends Node3D
## Cheerful yellow rubber duck that floats on the pool surface, bobs and spins
## when nudged by the swimmer, and lets out a cute squeak.

signal duck_squeaked

const CONTACT_RADIUS := 0.88
const MAX_SPEED := 3.6
const WATER_DRAG := 1.9
const WALL_X := 5.35
const WALL_Z := 11.7
const WALL_BOUNCE := 0.55
const SQUEAK_COOLDOWN := 0.55

var _time := 0.0
var _base_y := 0.0
var _vel_xz := Vector2.ZERO
var _spin_vel := 0.0
var _squish := 0.0
var _squeak_cooldown := 0.0
var _squeak_count := 0
var _swimmer: CharacterBody3D
var _visual: Node3D
var _squeak_audio: AudioStreamPlayer3D


func _ready() -> void:
	_base_y = Water.LEVEL + 0.06
	_build_mesh()
	_swimmer = get_tree().current_scene.get_node_or_null("Swimmer") as CharacterBody3D if get_tree().current_scene else null
	_squeak_audio = AudioStreamPlayer3D.new()
	_squeak_audio.name = "DuckSqueak"
	_squeak_audio.stream = load("res://assets/audio/duck_squeak.wav")
	_squeak_audio.unit_size = 4.0
	_squeak_audio.max_distance = 14.0
	_squeak_audio.bus = &"Effects"
	add_child(_squeak_audio)
	_squeak_audio.tree_exiting.connect(_squeak_audio.stop)
	var ambience := get_node_or_null("../../PoolAmbience")
	if ambience and ambience.has_signal("preparing_to_quit"):
		ambience.preparing_to_quit.connect(_squeak_audio.stop)


func _process(delta: float) -> void:
	_time += delta
	_squeak_cooldown = maxf(0.0, _squeak_cooldown - delta)
	_handle_swimmer_contact(delta)

	if _vel_xz.length_squared() > 0.0001:
		position.x += _vel_xz.x * delta
		position.z += _vel_xz.y * delta
		_vel_xz *= exp(-WATER_DRAG * delta)
		_clamp_to_basin()
	else:
		_vel_xz = Vector2.ZERO

	rotation.y += _spin_vel * delta
	_spin_vel *= exp(-2.4 * delta)
	_squish = move_toward(_squish, 0.0, delta * 3.8)

	position.y = _base_y + sin(_time * 2.4 + 0.5) * 0.025
	if _visual:
		var sq := sin(_squish * PI) * 0.18
		_visual.scale = Vector3(1.0 + sq, 1.0 - sq * 0.85, 1.0 + sq)
		_visual.rotation_degrees.z = sin(_time * 2.0) * 4.5


func nudge(impulse_xz: Vector2) -> void:
	_vel_xz = (_vel_xz + impulse_xz).limit_length(MAX_SPEED)
	_spin_vel = clampf(_spin_vel + 4.2, -9.0, 9.0)
	if _squeak_cooldown <= 0.0:
		_squeak_cooldown = SQUEAK_COOLDOWN
		_squish = 1.0
		_squeak_count += 1
		if _squeak_audio:
			_squeak_audio.pitch_scale = 0.94 + 0.14 * absf(sin(_time * 4.1))
			_squeak_audio.play()
		duck_squeaked.emit()


func get_squeak_count() -> int:
	return _squeak_count


func _handle_swimmer_contact(delta: float) -> void:
	if _swimmer == null or not is_instance_valid(_swimmer):
		return
	if _swimmer.global_position.y < Water.LEVEL - 0.75:
		return
	var offset := Vector2(global_position.x - _swimmer.global_position.x, global_position.z - _swimmer.global_position.z)
	var dist := offset.length()
	if dist >= CONTACT_RADIUS:
		return
	var push_dir := offset.normalized() if dist > 0.01 else Vector2(1.0, 0.0)
	var overlap := CONTACT_RADIUS - dist
	var swim_vel := Vector2(_swimmer.velocity.x, _swimmer.velocity.z)
	var approach := maxf(swim_vel.dot(push_dir), 0.0)
	var impulse := push_dir * (approach * 0.85 + overlap * 4.6) * clampf(delta * 12.0, 0.08, 1.0)
	nudge(impulse)


func _clamp_to_basin() -> void:
	if position.x < -WALL_X:
		position.x = -WALL_X
		_vel_xz.x = absf(_vel_xz.x) * WALL_BOUNCE
	elif position.x > WALL_X:
		position.x = WALL_X
		_vel_xz.x = -absf(_vel_xz.x) * WALL_BOUNCE
	if position.z < -WALL_Z:
		position.z = -WALL_Z
		_vel_xz.y = absf(_vel_xz.y) * WALL_BOUNCE
	elif position.z > WALL_Z:
		position.z = WALL_Z
		_vel_xz.y = -absf(_vel_xz.y) * WALL_BOUNCE


func _build_mesh() -> void:
	_visual = Node3D.new()
	add_child(_visual)

	var mat_yellow := StandardMaterial3D.new()
	mat_yellow.albedo_color = Color(0.99, 0.84, 0.14)
	mat_yellow.roughness = 0.25

	var mat_beak := StandardMaterial3D.new()
	mat_beak.albedo_color = Color(0.96, 0.46, 0.12)
	mat_beak.roughness = 0.35

	var mat_eye := StandardMaterial3D.new()
	mat_eye.albedo_color = Color(0.08, 0.08, 0.10)
	mat_eye.roughness = 0.15

	var body := SphereMesh.new()
	body.radius = 0.16
	body.height = 0.24
	body.radial_segments = 14
	body.rings = 8
	body.material = mat_yellow
	var body_inst := _add_part(body, Vector3(0.0, 0.02, 0.02))
	body_inst.scale = Vector3(1.0, 0.9, 1.25)

	var head := SphereMesh.new()
	head.radius = 0.115
	head.height = 0.22
	head.radial_segments = 12
	head.rings = 8
	head.material = mat_yellow
	_add_part(head, Vector3(0.0, 0.18, -0.10))

	var beak := BoxMesh.new()
	beak.size = Vector3(0.09, 0.045, 0.10)
	beak.material = mat_beak
	_add_part(beak, Vector3(0.0, 0.165, -0.22))

	var tail := BoxMesh.new()
	tail.size = Vector3(0.09, 0.07, 0.11)
	tail.material = mat_yellow
	var tail_inst := _add_part(tail, Vector3(0.0, 0.09, 0.19))
	tail_inst.rotation_degrees.x = 28.0

	var wing := SphereMesh.new()
	wing.radius = 0.08
	wing.height = 0.16
	wing.radial_segments = 10
	wing.rings = 6
	wing.material = mat_yellow
	for side in [-1.0, 1.0]:
		var w := _add_part(wing, Vector3(side * 0.145, 0.05, 0.03))
		w.scale = Vector3(0.45, 0.72, 1.15)

	var eye := SphereMesh.new()
	eye.radius = 0.02
	eye.height = 0.04
	eye.radial_segments = 8
	eye.rings = 4
	eye.material = mat_eye
	for side in [-1.0, 1.0]:
		_add_part(eye, Vector3(side * 0.072, 0.21, -0.185))


func _add_part(mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	_visual.add_child(inst)
	return inst
