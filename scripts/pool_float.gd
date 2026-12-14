extends Node3D
## Gently bobs and tilts an inflatable pool ring on the water surface, and
## drifts softly with water drag when the swimmer nudges into it.

const CONTACT_RADIUS := 1.25
const MAX_SPEED := 3.2
const WATER_DRAG := 2.2
const WALL_X := 4.95
const WALL_Z := 11.3
const WALL_BOUNCE := 0.45
const BOUNCE_AUDIO_COOLDOWN := 0.48

@export var bob_amplitude := 0.035
@export var bob_speed := 1.45
@export var tilt_degrees := 4.0

var _time := 0.0
var _base_y := 0.0
var _velocity_xz := Vector2.ZERO
var _wobble_tilt := Vector2.ZERO
var _audio_cooldown := 0.0
var _swimmer: CharacterBody3D
var _bounce_audio: AudioStreamPlayer3D


func _ready() -> void:
	_base_y = Water.LEVEL + 0.04
	_swimmer = get_tree().current_scene.get_node_or_null("Swimmer") as CharacterBody3D if get_tree().current_scene else null
	_bounce_audio = AudioStreamPlayer3D.new()
	_bounce_audio.name = "ToyBounce"
	_bounce_audio.stream = load("res://assets/audio/toy_bounce.wav")
	_bounce_audio.unit_size = 4.0
	_bounce_audio.max_distance = 14.0
	_bounce_audio.volume_db = -3.0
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

	if _velocity_xz.length_squared() > 0.0001:
		position.x += _velocity_xz.x * delta
		position.z += _velocity_xz.y * delta
		_velocity_xz *= exp(-WATER_DRAG * delta)
		_clamp_to_basin()
	else:
		_velocity_xz = Vector2.ZERO

	_wobble_tilt = _wobble_tilt.lerp(Vector2.ZERO, 1.0 - exp(-4.5 * delta))

	position.y = _base_y + sin(_time * bob_speed) * bob_amplitude
	rotation_degrees.x = sin(_time * bob_speed * 0.8 + 0.7) * tilt_degrees + _wobble_tilt.y * 10.0
	rotation_degrees.z = cos(_time * bob_speed * 0.65) * tilt_degrees - _wobble_tilt.x * 10.0
	rotation_degrees.y = fmod(_time * 4.5, 360.0)


func apply_nudge(impulse_xz: Vector2) -> void:
	_velocity_xz = (_velocity_xz + impulse_xz).limit_length(MAX_SPEED)
	_wobble_tilt = (_wobble_tilt + impulse_xz * 0.45).limit_length(1.4)
	if _audio_cooldown <= 0.0 and _bounce_audio and impulse_xz.length() > 0.14:
		_audio_cooldown = BOUNCE_AUDIO_COOLDOWN
		_bounce_audio.pitch_scale = 0.80 + 0.10 * absf(sin(_time * 2.9))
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
	var nudge := push_dir * (approach * 0.65 + overlap * 4.2) * clampf(delta * 10.0, 0.05, 1.0)
	apply_nudge(nudge)


func _clamp_to_basin() -> void:
	if position.x < -WALL_X:
		position.x = -WALL_X
		_velocity_xz.x = absf(_velocity_xz.x) * WALL_BOUNCE
	elif position.x > WALL_X:
		position.x = WALL_X
		_velocity_xz.x = -absf(_velocity_xz.x) * WALL_BOUNCE
	if position.z < -WALL_Z:
		position.z = -WALL_Z
		_velocity_xz.y = absf(_velocity_xz.y) * WALL_BOUNCE
	elif position.z > WALL_Z:
		position.z = WALL_Z
		_velocity_xz.y = -absf(_velocity_xz.y) * WALL_BOUNCE
