extends Node3D
## Playful inflatable beach ball that bobs on the pool surface, rolls and spins
## when bumped by the swimmer, hops slightly on impact, and bounces off walls.

const RADIUS := 0.34
const CONTACT_RADIUS := 0.92
const MAX_SPEED := 5.2
const WATER_DRAG := 1.45
const GRAVITY := 11.0
const WALL_X := 5.45
const WALL_Z := 11.8
const WALL_BOUNCE := 0.68
const BOUNCE_AUDIO_COOLDOWN := 0.36

var _time := 0.0
var _base_y := 0.0
var _vel_xz := Vector2.ZERO
var _vel_y := 0.0
var _height := 0.0
var _audio_cooldown := 0.0
var _swimmer: CharacterBody3D
var _ball_mesh: Node3D
var _bounce_audio: AudioStreamPlayer3D


func _ready() -> void:
	_base_y = Water.LEVEL + 0.24
	_ball_mesh = get_node_or_null("BallMesh") as Node3D
	_swimmer = get_tree().current_scene.get_node_or_null("Swimmer") as CharacterBody3D if get_tree().current_scene else null
	_bounce_audio = AudioStreamPlayer3D.new()
	_bounce_audio.name = "ToyBounce"
	_bounce_audio.stream = load("res://assets/audio/toy_bounce.wav")
	_bounce_audio.unit_size = 4.0
	_bounce_audio.max_distance = 14.0
	_bounce_audio.bus = &"Effects"
	add_child(_bounce_audio)
	_bounce_audio.tree_exiting.connect(_bounce_audio.stop)
	var ambience := get_node_or_null("../../PoolAmbience")
	if ambience and ambience.has_signal("preparing_to_quit"):
		ambience.preparing_to_quit.connect(_bounce_audio.stop)


func _process(delta: float) -> void:
	_time += delta
	_audio_cooldown = maxf(0.0, _audio_cooldown - delta)
	_handle_swimmer_contact(delta)

	if _vel_xz.length_squared() > 0.0001:
		var move := _vel_xz * delta
		position.x += move.x
		position.z += move.y
		_vel_xz *= exp(-WATER_DRAG * delta)
		_clamp_to_basin()
		if _ball_mesh:
			var roll_axis := Vector3(move.y, 0.0, -move.x)
			var dist := move.length()
			if dist > 0.0001:
				_ball_mesh.rotate(roll_axis.normalized(), dist / RADIUS)
	else:
		_vel_xz = Vector2.ZERO

	if _height > 0.0 or _vel_y > 0.0:
		_vel_y -= GRAVITY * delta
		_height += _vel_y * delta
		if _height <= 0.0:
			_height = 0.0
			if absf(_vel_y) > 0.8:
				_vel_y = -_vel_y * 0.32
			else:
				_vel_y = 0.0

	var bob := sin(_time * 2.1 + 1.3) * 0.032
	position.y = _base_y + bob + _height


func apply_bump(impulse_xz: Vector2, pop_y: float = 1.6) -> void:
	_vel_xz = (_vel_xz + impulse_xz).limit_length(MAX_SPEED)
	_vel_y = maxf(_vel_y, pop_y)
	if _audio_cooldown <= 0.0 and _bounce_audio and impulse_xz.length() > 0.15:
		_audio_cooldown = BOUNCE_AUDIO_COOLDOWN
		_bounce_audio.pitch_scale = 0.96 + 0.12 * absf(sin(_time * 3.7))
		_bounce_audio.play()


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
	var impulse := push_dir * (approach * 0.95 + overlap * 5.2) * clampf(delta * 12.0, 0.08, 1.0)
	apply_bump(impulse, 1.1 + minf(approach * 0.35, 1.4))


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
