extends CharacterBody3D
## The player's swimmer. Floats at the surface, dives, sprints, launches off
## the diving board, and animates limb strokes and kicks in response to movement.

signal diving_board_splashed

const SURFACE_SPEED := 3.0
const SURFACE_SPRINT_SPEED := 4.5
const UNDERWATER_SPEED := 2.6
const UNDERWATER_SPRINT_SPEED := 3.8
const VERTICAL_SPEED := 2.0
const ACCELERATION := 5.0
## Gentle upward drift when underwater with no vertical input.
const BUOYANCY := 0.25
## How far the body's center sits below the waterline while floating.
const FLOAT_DEPTH := 0.1
const TURN_SPEED := 8.0
const MAX_PITCH := 1.3

const BOARD_RUN_DURATION := 0.45
const BOARD_AIR_DURATION := 0.85
const BOARD_PLUNGE_DURATION := 0.35

## The camera rig whose yaw turns movement input into world directions.
@export var camera_rig: Node3D

var controls_enabled := true
var _stroke_phase := 0.0
var _idle_phase := 0.0
var _board_diving := false
var _board_time := 0.0
var _board_splashed := false

@onready var _model: Node3D = $Model
@onready var _left_hip: Node3D = $Model/LeftHip
@onready var _right_hip: Node3D = $Model/RightHip
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder


## Height of the body's center while floating at the surface.
func float_height() -> float:
	return Water.LEVEL - FLOAT_DEPTH


func is_at_surface() -> bool:
	if _board_diving:
		return false
	return global_position.y >= float_height() - 0.05


func is_underwater() -> bool:
	return global_position.y < Water.LEVEL - 0.5


func is_diving_from_board() -> bool:
	return _board_diving


func is_sprinting() -> bool:
	return controls_enabled and not _board_diving and Input.is_action_pressed("sprint")


func start_diving_board_jump() -> void:
	if _board_diving:
		return
	_board_diving = true
	_board_time = 0.0
	_board_splashed = false
	velocity = Vector3.ZERO
	global_position = Vector3(0.0, 1.38, -12.4)
	_model.rotation = Vector3(0.0, PI, 0.0)


func _physics_process(delta: float) -> void:
	if _board_diving:
		_step_diving_board_jump(delta)
		return

	var at_surface := is_at_surface()
	var blend := 1.0 - exp(-ACCELERATION * delta)

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var sprinting := is_sprinting()
	var speed := (SURFACE_SPRINT_SPEED if sprinting else SURFACE_SPEED) if at_surface else (UNDERWATER_SPRINT_SPEED if sprinting else UNDERWATER_SPEED)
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


func _step_diving_board_jump(delta: float) -> void:
	_board_time += delta
	var prev_pos := global_position

	if _board_time <= BOARD_RUN_DURATION:
		var t := _board_time / BOARD_RUN_DURATION
		var bounce := sin(t * PI) * 0.14
		global_position = Vector3(0.0, 1.38 + 0.1 * t + bounce, lerpf(-12.4, -10.1, t))
		_model.rotation_degrees = Vector3(lerpf(0.0, 22.0, t), 180.0, 0.0)
		_left_shoulder.rotation_degrees = Vector3(lerpf(10.0, 75.0, t), 14.0, 0.0)
		_right_shoulder.rotation_degrees = Vector3(lerpf(10.0, 75.0, t), -14.0, 0.0)
		_left_hip.rotation_degrees.x = sin(t * TAU * 1.5) * 20.0
		_right_hip.rotation_degrees.x = -sin(t * TAU * 1.5) * 20.0
	elif _board_time <= BOARD_RUN_DURATION + BOARD_AIR_DURATION:
		var t := (_board_time - BOARD_RUN_DURATION) / BOARD_AIR_DURATION
		var z := lerpf(-10.1, -6.7, t)
		# Parabolic arc: takeoff y=1.48, apex ~2.68, water entry y=-0.15
		var y := lerpf(1.48, -0.15, t) + sin(t * PI) * 1.85
		global_position = Vector3(0.0, y, z)
		_model.rotation_degrees = Vector3(lerpf(30.0, -68.0, t), 180.0, 0.0)
		_left_shoulder.rotation_degrees = Vector3(72.0, 8.0, 0.0)
		_right_shoulder.rotation_degrees = Vector3(72.0, -8.0, 0.0)
		_left_hip.rotation_degrees.x = -8.0
		_right_hip.rotation_degrees.x = -8.0
		if not _board_splashed and global_position.y <= Water.LEVEL:
			_board_splashed = true
			diving_board_splashed.emit()
	elif _board_time <= BOARD_RUN_DURATION + BOARD_AIR_DURATION + BOARD_PLUNGE_DURATION:
		if not _board_splashed:
			_board_splashed = true
			diving_board_splashed.emit()
		var t := (_board_time - BOARD_RUN_DURATION - BOARD_AIR_DURATION) / BOARD_PLUNGE_DURATION
		var ease_out := 1.0 - (1.0 - t) * (1.0 - t)
		global_position = Vector3(0.0, lerpf(-0.15, -1.75, ease_out), lerpf(-6.7, -5.6, ease_out))
		_model.rotation_degrees = Vector3(lerpf(-68.0, -18.0, t), 180.0, 0.0)
	else:
		_board_diving = false
		velocity = Vector3(0.0, -0.3, 2.2)
		return

	if delta > 0.0:
		velocity = (global_position - prev_pos) / delta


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
	var swim_weight := clampf(move_speed / SURFACE_SPEED, 0.0, 1.35)
	_idle_phase = fmod(_idle_phase + delta * 2.1, TAU)
	_stroke_phase = fmod(_stroke_phase + delta * lerpf(2.2, 7.6, clampf(swim_weight, 0.0, 1.35)), TAU)

	var kick_amp := lerpf(4.5, 25.0, minf(swim_weight, 1.25))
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
		target_roll = s * 9.5 * minf(swim_weight, 1.25)
		left_arm_rot = Vector3(s * 44.0, 14.0 + c * 22.0, 0.0)
		right_arm_rot = Vector3(-s * 44.0, -14.0 + c * 22.0, 0.0)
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
