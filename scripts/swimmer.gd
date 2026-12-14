extends CharacterBody3D
## The player's swimmer. Floats at the surface, dives, swims underwater,
## and animates limb strokes and kicks in response to movement.

const SURFACE_SPEED := 3.0
const UNDERWATER_SPEED := 2.6
const VERTICAL_SPEED := 2.0
const ACCELERATION := 5.0
## Gentle upward drift when underwater with no vertical input.
const BUOYANCY := 0.25
## How far the body's center sits below the waterline while floating.
const FLOAT_DEPTH := 0.1
const TURN_SPEED := 8.0
const MAX_PITCH := 1.3

## The camera rig whose yaw turns movement input into world directions.
@export var camera_rig: Node3D

var controls_enabled := true
var _stroke_phase := 0.0
var _idle_phase := 0.0

@onready var _model: Node3D = $Model
@onready var _left_hip: Node3D = $Model/LeftHip
@onready var _right_hip: Node3D = $Model/RightHip
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder


## Height of the body's center while floating at the surface.
func float_height() -> float:
	return Water.LEVEL - FLOAT_DEPTH


func is_at_surface() -> bool:
	return global_position.y >= float_height() - 0.05


func is_underwater() -> bool:
	return global_position.y < Water.LEVEL - 0.5


func _physics_process(delta: float) -> void:
	var at_surface := is_at_surface()
	var blend := 1.0 - exp(-ACCELERATION * delta)

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var speed := SURFACE_SPEED if at_surface else UNDERWATER_SPEED
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * speed, blend)

	var vertical_input := Input.get_axis("dive", "rise") if controls_enabled else 0.0
	var target_vertical: float
	if vertical_input != 0.0:
		target_vertical = vertical_input * VERTICAL_SPEED
	elif at_surface:
		target_vertical = (float_height() - global_position.y) * 4.0
	else:
		target_vertical = BUOYANCY

	velocity = Vector3(horizontal.x, lerpf(velocity.y, target_vertical, blend), horizontal.z)
	move_and_slide()

	# The swimmer cannot rise out of the water.
	if global_position.y > float_height():
		global_position.y = float_height()
		velocity.y = minf(velocity.y, 0.0)

	_orient_model(horizontal, delta)
	_animate_limbs(delta)


func _orient_model(horizontal: Vector3, delta: float) -> void:
	var turn := 1.0 - exp(-TURN_SPEED * delta)
	if horizontal.length() > 0.2:
		var target_yaw := atan2(-horizontal.x, -horizontal.z)
		_model.rotation.y = lerp_angle(_model.rotation.y, target_yaw, turn)

	var target_pitch := 0.0
	if not is_at_surface() and velocity.length() > 0.3:
		target_pitch = clampf(atan2(velocity.y, horizontal.length()), -MAX_PITCH, MAX_PITCH)
	_model.rotation.x = lerpf(_model.rotation.x, target_pitch, turn)


func _animate_limbs(delta: float) -> void:
	var blend := 1.0 - exp(-10.0 * delta)
	var move_speed := velocity.length()
	var swim_weight := clampf(move_speed / SURFACE_SPEED, 0.0, 1.0)
	_idle_phase = fmod(_idle_phase + delta * 2.1, TAU)
	_stroke_phase = fmod(_stroke_phase + delta * lerpf(2.2, 6.4, swim_weight), TAU)

	var kick_amp := lerpf(4.5, 22.0, swim_weight)
	var kick := sin(_stroke_phase * 2.0) * kick_amp
	_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, kick, blend)
	_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -kick, blend)

	var target_roll: float
	var left_arm_rot: Vector3
	var right_arm_rot: Vector3
	if swim_weight < 0.15:
		var sway := sin(_idle_phase)
		target_roll = sway * 2.5
		left_arm_rot = Vector3(sway * 5.0, 8.0 + sway * 6.0, 0.0)
		right_arm_rot = Vector3(-sway * 5.0, -8.0 - sway * 6.0, 0.0)
	elif is_at_surface():
		# Alternating relaxed freestyle stroke with gentle torso roll.
		var s := sin(_stroke_phase)
		var c := cos(_stroke_phase)
		target_roll = s * 9.0 * swim_weight
		left_arm_rot = Vector3(s * 42.0, 14.0 + c * 22.0, 0.0)
		right_arm_rot = Vector3(-s * 42.0, -14.0 + c * 22.0, 0.0)
	else:
		# Symmetrical underwater breaststroke sweep.
		var sweep := sin(_stroke_phase)
		var pull := cos(_stroke_phase)
		target_roll = 0.0
		left_arm_rot = Vector3(pull * 14.0, 26.0 + sweep * 36.0, 0.0)
		right_arm_rot = Vector3(pull * 14.0, -26.0 - sweep * 36.0, 0.0)

	_model.rotation_degrees.z = lerpf(_model.rotation_degrees.z, target_roll, blend)
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(left_arm_rot, blend)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(right_arm_rot, blend)
