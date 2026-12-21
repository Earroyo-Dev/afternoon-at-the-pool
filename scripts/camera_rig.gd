extends Node3D
## Third-person camera that orbits the swimmer.
##
## The camera never rests inside the water surface. Near the waterline it stays
## on the same side as the swimmer, so the swimmer remains visible while
## diving and resurfacing.

const PIVOT_HEIGHT := 0.5
const MIN_PITCH := -1.2
const MAX_PITCH := 0.9
## Half-height of the band around the waterline the camera is kept out of.
const WATERLINE_BAND := 0.15
## Space kept between the camera and walls it would otherwise pass through.
const WALL_MARGIN := 0.3
const FOLLOW_SPEED := 10.0
const MIN_PHOTO_DISTANCE := 2.2
const MAX_PHOTO_DISTANCE := 7.5
const PHOTO_ZOOM_STEP := 0.45

@export var target: Node3D
@export var distance := 4.5
@export var stick_speed := 2.5

var yaw := 0.0
var pitch := -0.3

var _pivot := Vector3.ZERO
var _photo_mode := false
var _saved_distance := 4.5

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	top_level = true
	process_mode = PROCESS_MODE_PAUSABLE
	GameSettings.changed.connect(_apply_settings)
	_apply_settings()
	snap_to_target()


func set_photo_mode(enabled: bool) -> void:
	if _photo_mode == enabled:
		return
	_photo_mode = enabled
	if enabled:
		_saved_distance = distance
		process_mode = PROCESS_MODE_ALWAYS
	else:
		distance = _saved_distance
		process_mode = PROCESS_MODE_PAUSABLE
		_place_camera()


func _apply_settings() -> void:
	camera.fov = GameSettings.field_of_view
	stick_speed = GameSettings.gamepad_sensitivity


func _vertical_delta(amount: float) -> float:
	return -amount if GameSettings.invert_look else amount


## Moves the camera to its resting place behind the target without easing.
func snap_to_target() -> void:
	if target:
		_pivot = target.global_position + Vector3.UP * PIVOT_HEIGHT
		_place_camera()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * GameSettings.mouse_sensitivity
		pitch = clampf(pitch - _vertical_delta(event.relative.y) * GameSettings.mouse_sensitivity, MIN_PITCH, MAX_PITCH)
	elif _photo_mode and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(MIN_PHOTO_DISTANCE, distance - PHOTO_ZOOM_STEP)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(MAX_PHOTO_DISTANCE, distance + PHOTO_ZOOM_STEP)


func _process(delta: float) -> void:
	if not _photo_mode or not target:
		return
	var look := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	yaw -= look.x * stick_speed * delta
	pitch = clampf(pitch - _vertical_delta(look.y) * stick_speed * delta, MIN_PITCH, MAX_PITCH)
	_place_camera()


func _physics_process(delta: float) -> void:
	if not target:
		return
	var look := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	yaw -= look.x * stick_speed * delta
	pitch = clampf(pitch - _vertical_delta(look.y) * stick_speed * delta, MIN_PITCH, MAX_PITCH)

	# Keep a clean side-rear view while climbing and jumping off the diving board.
	if target.has_method("is_diving_from_board") and target.is_diving_from_board():
		var follow := 1.0 - exp(-4.5 * delta)
		yaw = lerp_angle(yaw, PI * 0.34, follow)
		pitch = lerpf(pitch, -0.22, follow)

	var riding: bool = target.has_method("is_riding_scooter") and bool(target.is_riding_scooter())
	var jet_ski: bool = target.has_method("is_riding_jet_ski") and bool(target.is_riding_jet_ski())
	var sliding: bool = target.has_method("is_riding_waterslide") and bool(target.is_riding_waterslide())
	var gliding: bool = target.has_method("is_hang_gliding") and bool(target.is_hang_gliding())
	var paddling: bool = (target.has_method("is_riding_paddleboard") and bool(target.is_riding_paddleboard())) or (target.has_method("is_riding_flamingo") and bool(target.is_riding_flamingo()))
	if not _photo_mode:
		var target_dist := 6.8 if gliding else (6.1 if jet_ski else (5.8 if sliding else (5.6 if riding else (5.3 if paddling else 4.5))))
		distance = lerpf(distance, target_dist, 1.0 - exp(-5.0 * delta))

	var extra_height := 0.55 if gliding else (0.30 if (jet_ski or riding or paddling or (target.has_method("is_walking_on_deck") and bool(target.is_walking_on_deck()))) else 0.0)
	var desired_pivot := target.global_position + Vector3.UP * (PIVOT_HEIGHT + extra_height)
	_pivot = _pivot.lerp(desired_pivot, 1.0 - exp(-FOLLOW_SPEED * delta))
	_place_camera()


func _place_camera() -> void:
	var offset := Basis.from_euler(Vector3(pitch, yaw, 0.0)) * Vector3(0.0, 0.0, distance)
	var position_wanted := _pivot + offset

	var query := PhysicsRayQueryParameters3D.create(_pivot, position_wanted, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		var reach := maxf(_pivot.distance_to(hit.position) - WALL_MARGIN, 0.5)
		position_wanted = _pivot + offset.normalized() * reach

	if absf(position_wanted.y - Water.LEVEL) < WATERLINE_BAND:
		var side := 1.0 if _pivot.y >= Water.LEVEL else -1.0
		position_wanted.y = Water.LEVEL + side * WATERLINE_BAND

	camera.global_position = position_wanted
	camera.look_at(_pivot)
