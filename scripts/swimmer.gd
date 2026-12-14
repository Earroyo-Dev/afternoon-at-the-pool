extends CharacterBody3D
## The player's swimmer. Floats at the surface, dives, sprints, climbs and
## launches off the diving board with realistic parabolic physics, and
## animates limb strokes and kicks in response to movement.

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

const BOARD_CLIMB_DURATION := 0.65
const BOARD_WALK_DURATION := 0.75
const BOARD_CROUCH_DURATION := 0.42
const BOARD_PLUNGE_DURATION := 0.50
const BOARD_TOP_Y := 1.08
## Vertical offset from the feet to Swimmer origin when standing upright (+90 deg pitch).
const STAND_CENTER_OFFSET := 1.08
const BOARD_GRAVITY := 9.8

enum BoardPhase {
	NONE,
	CLIMB,
	WALK,
	CROUCH,
	AIRBORNE,
	PLUNGE,
}

## The camera rig whose yaw turns movement input into world directions.
@export var camera_rig: Node3D

var controls_enabled := true
var _stroke_phase := 0.0
var _idle_phase := 0.0

var _board_phase: BoardPhase = BoardPhase.NONE
var _board_phase_time := 0.0
var _board_start_pos := Vector3.ZERO
var _board_start_rot := Vector3.ZERO
var _board_vel := Vector3.ZERO
var _diving_board_mesh: Node3D
var _board_rest_y := 1.04

@onready var _model: Node3D = $Model
@onready var _left_hip: Node3D = $Model/LeftHip
@onready var _right_hip: Node3D = $Model/RightHip
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder


func _ready() -> void:
	var root := get_parent()
	if root:
		_diving_board_mesh = root.get_node_or_null("PoolEnvironment/Pool/DivingBoard") as Node3D
		if _diving_board_mesh:
			_board_rest_y = _diving_board_mesh.position.y


## Height of the body's center while floating at the surface.
func float_height() -> float:
	return Water.LEVEL - FLOAT_DEPTH


func is_at_surface() -> bool:
	if _board_phase != BoardPhase.NONE:
		return false
	return global_position.y >= float_height() - 0.05


func is_underwater() -> bool:
	return global_position.y < Water.LEVEL - 0.5


func is_diving_from_board() -> bool:
	return _board_phase != BoardPhase.NONE


func is_sprinting() -> bool:
	return controls_enabled and _board_phase == BoardPhase.NONE and Input.is_action_pressed("sprint")


func start_diving_board_jump() -> void:
	if _board_phase != BoardPhase.NONE:
		return
	_board_phase = BoardPhase.CLIMB
	_board_phase_time = 0.0
	_board_start_pos = global_position
	_board_start_rot = _model.rotation_degrees
	_board_vel = Vector3.ZERO
	velocity = Vector3.ZERO


func _physics_process(delta: float) -> void:
	if _board_phase != BoardPhase.NONE:
		_step_diving_board(delta)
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


func _step_diving_board(delta: float) -> void:
	_board_phase_time += delta
	var prev_pos := global_position
	var stand_y := BOARD_TOP_Y + STAND_CENTER_OFFSET

	match _board_phase:
		BoardPhase.CLIMB:
			var t := clampf(_board_phase_time / BOARD_CLIMB_DURATION, 0.0, 1.0)
			var s := smoothstep(0.0, 1.0, t)
			var side_sign := 1.0 if _board_start_pos.x >= 0.0 else -1.0
			var deck_step := Vector3(side_sign * 0.85, 1.45, -12.65)
			var board_back := Vector3(0.0, stand_y, -12.65)
			# Quadratic Bezier curve stepping cleanly around the board onto the back end.
			var p0 := _board_start_pos.lerp(deck_step, s)
			var p1 := deck_step.lerp(board_back, s)
			global_position = p0.lerp(p1, s)
			_model.rotation_degrees = Vector3(
				lerpf(_board_start_rot.x, 90.0, s),
				rad_to_deg(lerp_angle(deg_to_rad(_board_start_rot.y), PI, s)),
				lerpf(_board_start_rot.z, 0.0, s)
			)
			_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-172.0, -20.0, 0.0), 0.25)
			_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-172.0, 20.0, 0.0), 0.25)
			_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, sin(t * PI) * 18.0, 0.3)
			_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -sin(t * PI) * 18.0, 0.3)
			if t >= 1.0:
				_board_phase = BoardPhase.WALK
				_board_phase_time = 0.0

		BoardPhase.WALK:
			var t := clampf(_board_phase_time / BOARD_WALK_DURATION, 0.0, 1.0)
			var stride := sin(t * TAU * 1.5)
			var step_bob := absf(sin(t * PI * 3.0)) * 0.035
			global_position = Vector3(0.0, stand_y + step_bob, lerpf(-12.65, -10.25, t))
			_model.rotation_degrees = Vector3(87.0, 180.0, stride * 2.5)
			_left_hip.rotation_degrees.x = stride * 24.0
			_right_hip.rotation_degrees.x = -stride * 24.0
			_left_shoulder.rotation_degrees = Vector3(-172.0 - stride * 20.0, -20.0, 0.0)
			_right_shoulder.rotation_degrees = Vector3(-172.0 + stride * 20.0, 20.0, 0.0)
			if t >= 1.0:
				_board_phase = BoardPhase.CROUCH
				_board_phase_time = 0.0

		BoardPhase.CROUCH:
			var t := clampf(_board_phase_time / BOARD_CROUCH_DURATION, 0.0, 1.0)
			# Dip into a spring crouch at t=0.55, then drive upward off the flexing board.
			var dip := sin(minf(t / 0.72, 1.0) * PI)
			var board_flex := -dip * 0.09
			_set_board_flex(board_flex)
			var lift := maxf((t - 0.65) / 0.35, 0.0)
			global_position = Vector3(0.0, stand_y - dip * 0.18 + lift * 0.10, -10.25 + lift * 0.14)
			_model.rotation_degrees = Vector3(lerpf(87.0, 66.0, t), 180.0, 0.0)
			_left_hip.rotation_degrees.x = dip * 22.0
			_right_hip.rotation_degrees.x = dip * 22.0
			# Arms swing back during crouch, then sweep forward & overhead for takeoff.
			var arm_x := lerpf(-196.0, -16.0, smoothstep(0.35, 1.0, t))
			var arm_z := lerpf(-14.0, 0.0, smoothstep(0.35, 1.0, t))
			_left_shoulder.rotation_degrees = Vector3(arm_x, 12.0, arm_z)
			_right_shoulder.rotation_degrees = Vector3(arm_x, -12.0, -arm_z)
			if t >= 1.0:
				_set_board_flex(0.0)
				_board_phase = BoardPhase.AIRBORNE
				_board_phase_time = 0.0
				_board_vel = Vector3(0.0, 3.85, 3.7)

		BoardPhase.AIRBORNE:
			_board_vel.y -= BOARD_GRAVITY * delta
			global_position += _board_vel * delta
			# Align body smoothly tangent to the parabolic trajectory into a headfirst entry.
			var target_pitch := clampf(rad_to_deg(atan2(_board_vel.y, _board_vel.z)), -68.0, 68.0)
			_model.rotation_degrees.x = lerpf(_model.rotation_degrees.x, target_pitch, 1.0 - exp(-9.0 * delta))
			_model.rotation_degrees.y = 180.0
			_model.rotation_degrees.z = 0.0
			_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-4.0, 8.0, 0.0), 1.0 - exp(-10.0 * delta))
			_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-4.0, -8.0, 0.0), 1.0 - exp(-10.0 * delta))
			_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, -4.0, 1.0 - exp(-10.0 * delta))
			_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -4.0, 1.0 - exp(-10.0 * delta))
			if global_position.y <= Water.LEVEL:
				diving_board_splashed.emit()
				_board_phase = BoardPhase.PLUNGE
				_board_phase_time = 0.0

		BoardPhase.PLUNGE:
			var t := clampf(_board_phase_time / BOARD_PLUNGE_DURATION, 0.0, 1.0)
			# Quadratic water drag slows the dive naturally underwater.
			_board_vel *= exp(-4.8 * delta)
			_board_vel.y = move_toward(_board_vel.y, 0.0, 6.0 * delta)
			global_position += _board_vel * delta
			global_position.y = clampf(global_position.y, -2.8, float_height())
			var target_pitch := lerpf(-58.0, -10.0, smoothstep(0.0, 1.0, t))
			_model.rotation_degrees.x = lerpf(_model.rotation_degrees.x, target_pitch, 1.0 - exp(-7.0 * delta))
			_model.rotation_degrees.y = 180.0
			if t >= 1.0:
				_board_phase = BoardPhase.NONE
				velocity = _board_vel
				return

	if delta > 0.0:
		velocity = (global_position - prev_pos) / delta


func _set_board_flex(offset_y: float) -> void:
	if _diving_board_mesh == null or not is_instance_valid(_diving_board_mesh):
		return
	_diving_board_mesh.position.y = _board_rest_y + offset_y
	_diving_board_mesh.rotation_degrees.x = offset_y * 38.0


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
