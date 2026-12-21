extends CharacterBody3D
## The player's swimmer. Floats and dives in the pool, climbs out via chrome
## ladders to walk upright on the deck, rests on poolside loungers, leaps back
## into the water, and launches off the diving board with realistic physics.

signal diving_board_launched
signal diving_board_splashed
signal board_flipped
signal climbed_to_deck
signal lounger_rested
signal scooter_mounted
signal ocean_paddled
signal flamingo_ridden
signal jet_ski_ridden
signal wave_ramp_jumped
signal waterslide_finished
signal hang_glider_launched

const SURFACE_SPEED := 3.0
const SURFACE_SPRINT_SPEED := 4.5
const UNDERWATER_SPEED := 2.6
const UNDERWATER_SPRINT_SPEED := 3.8
const WALK_SPEED := 3.8
const JOG_SPEED := 6.0
const SCOOTER_SPEED := 9.8
const SCOOTER_BOOST_SPEED := 12.2
const PADDLE_SPEED := 5.6
const PADDLE_SPRINT_SPEED := 8.2
const FLAMINGO_SPEED := 4.8
const FLAMINGO_SPRINT_SPEED := 6.8
const JET_SKI_SPEED := 13.5
const JET_SKI_TURBO_SPEED := 17.2
const JET_SKI_GRAVITY := 17.0
const GLIDER_SPEED := 12.2
const GLIDER_BOOST_SPEED := 16.0
const GLIDER_MAX_ALT := 21.0
const LAND_GRAVITY := 18.0
const JUMP_VELOCITY := 6.6
const VERTICAL_SPEED := 2.0
const ACCELERATION := 5.0
## Gentle upward drift when underwater with no vertical input.
const BUOYANCY := 0.25
## How far the body's center sits below the waterline while floating.
const FLOAT_DEPTH := 0.1
const TURN_SPEED := 8.0
const MAX_PITCH := 1.3

const DECK_Y := 0.30
const BOARD_TOP_Y := 1.08
## Vertical offset from the feet to Swimmer origin when standing upright (+90 deg pitch).
const STAND_CENTER_OFFSET := 1.08
const BOARD_GRAVITY := 9.8
const WORLD_LIMIT_X := 58.0
const WORLD_LIMIT_NORTH_Z := -35.0
const WORLD_LIMIT_SOUTH_Z := 136.0
const SHORELINE_Z := 51.5
const BEACH_STAND_Y := 0.295
const ISLAND_STAND_Y := 0.38
const PIER_HALF_WIDTH := 2.85
const BASIN_EDGE_X := 5.76
const BASIN_EDGE_Z := 12.26

const LADDER_CLIMB_DURATION := 0.62
const BOARD_CLIMB_DURATION := 0.65
const BOARD_WALK_DURATION := 0.75
const BOARD_CROUCH_DURATION := 0.42
const BOARD_FLIP_DURATION := 0.48
const BOARD_PLUNGE_DURATION := 0.50

enum Locomotion {
	SWIMMING,
	LADDER_CLIMB,
	WALKING,
	LOUNGER_REST,
	BENCH_SIT,
	RIDING_SCOOTER,
	RIDING_PADDLEBOARD,
	RIDING_FLAMINGO,
	RIDING_JET_SKI,
	JUMPING_IN,
	DIVING_BOARD,
	WATERSLIDE,
	HANG_GLIDING,
	DANCING,
}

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
var _locomotion: Locomotion = Locomotion.SWIMMING
var _stroke_phase := 0.0
var _idle_phase := 0.0
var _walk_phase := 0.0
var _walk_yaw := 0.0
var _coyote_time := 0.0
var _land_collider_active := false
var _swim_shape: Shape3D
var _land_shape: CapsuleShape3D

var _transition_time := 0.0
var _start_pos := Vector3.ZERO
var _start_rot := Vector3.ZERO
var _target_pos := Vector3.ZERO
var _target_yaw := 0.0

var _lounger_stand_pos := Vector3.ZERO
var _lounger_yaw := 0.0
var _lounger_elapsed := 0.0
var _scooter_ref: Node3D
var _scooter_steer := 0.0
var _paddleboard_ref: Node3D
var _flamingo_ref: Node3D
var _jet_ski_ref: Node3D
var _jet_ski_height := 0.0
var _jet_ski_vy := 0.0
var _ramp_cooldown := 0.0
var _lighthouse_ref: Node
var _slide_ref: Node3D
var _slide_t := 0.0
var _slide_airborne := false
var _slide_vel := Vector3.ZERO
var _glider_ref: Node3D
var _glider_vy := 0.0
var _glider_roll := 0.0
var _glider_flight_time := 0.0
var _dance_phase := 0.0
var _dance_base_pos := Vector3.ZERO
var _dance_floor_ref: Node
var _paddle_phase := 0.0
var _paddle_prop: Node3D
var _sun_hat_prop: Node3D
var _sunglasses_prop: Node3D
var _holding_lemonade := false
var _lemonade_prop: Node3D
var _holding_marshmallow := false
var _marshmallow_prop: Node3D

var _jump_vel := Vector3.ZERO
var _jump_splashed := false
var _jump_plunge_time := 0.0

var _board_phase: BoardPhase = BoardPhase.NONE
var _board_phase_time := 0.0
var _board_vel := Vector3.ZERO
var _board_flipping := false
var _board_flip_time := 0.0
var _board_flipped := false
var _diving_board_mesh: Node3D
var _board_rest_y := 1.04

@onready var _collider: CollisionShape3D = $CollisionShape3D
@onready var _model: Node3D = $Model
@onready var _torso: MeshInstance3D = $Model/Torso
@onready var _head: MeshInstance3D = $Model/Head
@onready var _left_hip: Node3D = $Model/LeftHip
@onready var _right_hip: Node3D = $Model/RightHip
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder

var _suit_mat: StandardMaterial3D
var _cap_mat: StandardMaterial3D


func _ready() -> void:
	var root := get_parent()
	if root:
		_diving_board_mesh = root.get_node_or_null("PoolEnvironment/Pool/DivingBoard") as Node3D
		if _diving_board_mesh:
			_board_rest_y = _diving_board_mesh.position.y
		_lighthouse_ref = root.get_node_or_null("PoolEnvironment/PoolsideProps/ResortWorld/LighthouseIsland")
	_suit_mat = StandardMaterial3D.new()
	_suit_mat.roughness = 0.6
	_cap_mat = StandardMaterial3D.new()
	_cap_mat.roughness = 0.4
	_torso.material_override = _suit_mat
	_head.material_override = _cap_mat
	_swim_shape = _collider.shape
	_land_shape = CapsuleShape3D.new()
	_land_shape.radius = 0.30
	_land_shape.height = 1.56
	_set_land_collider(false)
	_build_lemonade_prop()
	_build_marshmallow_prop()
	_build_paddle_prop()
	_build_head_accessories()
	GameSettings.changed.connect(_apply_swimmer_style)
	SaveGame.changed.connect(_apply_accessories)
	_apply_swimmer_style()
	_apply_accessories()


func _build_lemonade_prop() -> void:
	_lemonade_prop = Node3D.new()
	_lemonade_prop.name = "LemonadeCup"
	_lemonade_prop.position = Vector3(0.08, 0.04, -0.36)
	_lemonade_prop.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_lemonade_prop.visible = false
	_right_shoulder.add_child(_lemonade_prop)

	var cup_mat := StandardMaterial3D.new()
	cup_mat.albedo_color = Color(0.99, 0.86, 0.22)
	cup_mat.roughness = 0.25
	var cup_mesh := CylinderMesh.new()
	cup_mesh.top_radius = 0.058
	cup_mesh.bottom_radius = 0.044
	cup_mesh.height = 0.16
	cup_mesh.radial_segments = 10
	cup_mesh.material = cup_mat
	var cup := MeshInstance3D.new()
	cup.mesh = cup_mesh
	_lemonade_prop.add_child(cup)

	var straw_mat := StandardMaterial3D.new()
	straw_mat.albedo_color = Color(0.96, 0.26, 0.24)
	var straw_mesh := CylinderMesh.new()
	straw_mesh.top_radius = 0.01
	straw_mesh.bottom_radius = 0.01
	straw_mesh.height = 0.12
	straw_mesh.material = straw_mat
	var straw := MeshInstance3D.new()
	straw.mesh = straw_mesh
	straw.position = Vector3(0.015, 0.10, 0.0)
	straw.rotation_degrees.z = -14.0
	_lemonade_prop.add_child(straw)


func set_holding_lemonade(holding: bool) -> void:
	_holding_lemonade = holding
	if _lemonade_prop:
		_lemonade_prop.visible = holding
	if holding:
		_holding_marshmallow = false
		if _marshmallow_prop:
			_marshmallow_prop.visible = false
	elif not holding:
		_holding_marshmallow = false
		if _marshmallow_prop:
			_marshmallow_prop.visible = false


func is_holding_lemonade() -> bool:
	return _holding_lemonade


func _build_marshmallow_prop() -> void:
	_marshmallow_prop = Node3D.new()
	_marshmallow_prop.name = "MarshmallowSkewer"
	_marshmallow_prop.position = Vector3(0.06, 0.04, -0.52)
	_marshmallow_prop.rotation_degrees = Vector3(14.0, 0.0, 0.0)
	_marshmallow_prop.visible = false
	_right_shoulder.add_child(_marshmallow_prop)

	var stick_mat := StandardMaterial3D.new()
	stick_mat.albedo_color = Color(0.68, 0.50, 0.30)
	stick_mat.roughness = 0.78
	var stick_mesh := CylinderMesh.new()
	stick_mesh.top_radius = 0.008
	stick_mesh.bottom_radius = 0.010
	stick_mesh.height = 0.52
	stick_mesh.material = stick_mat
	var stick := MeshInstance3D.new()
	stick.mesh = stick_mesh
	stick.rotation_degrees.x = 90.0
	_marshmallow_prop.add_child(stick)

	var toast_mat := StandardMaterial3D.new()
	toast_mat.albedo_color = Color(0.98, 0.88, 0.66)
	toast_mat.roughness = 0.55
	var mallow_mesh := CylinderMesh.new()
	mallow_mesh.top_radius = 0.044
	mallow_mesh.bottom_radius = 0.044
	mallow_mesh.height = 0.085
	mallow_mesh.material = toast_mat
	var mallow := MeshInstance3D.new()
	mallow.mesh = mallow_mesh
	mallow.position = Vector3(0.0, 0.0, -0.26)
	mallow.rotation_degrees.x = 90.0
	_marshmallow_prop.add_child(mallow)


func set_holding_marshmallow(holding: bool) -> void:
	_holding_marshmallow = holding
	if _marshmallow_prop:
		_marshmallow_prop.visible = holding
	if holding:
		_holding_lemonade = false
		if _lemonade_prop:
			_lemonade_prop.visible = false


func is_holding_marshmallow() -> bool:
	return _holding_marshmallow


func _build_paddle_prop() -> void:
	_paddle_prop = Node3D.new()
	_paddle_prop.name = "WoodenPaddle"
	_paddle_prop.position = Vector3(0.06, 0.02, -0.44)
	_paddle_prop.rotation_degrees = Vector3(78.0, 0.0, 14.0)
	_paddle_prop.visible = false
	_right_shoulder.add_child(_paddle_prop)

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.76, 0.56, 0.36)
	wood_mat.roughness = 0.68
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.018
	shaft_mesh.bottom_radius = 0.018
	shaft_mesh.height = 1.48
	shaft_mesh.radial_segments = 8
	shaft_mesh.material = wood_mat
	var shaft := MeshInstance3D.new()
	shaft.mesh = shaft_mesh
	_paddle_prop.add_child(shaft)

	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color(0.96, 0.44, 0.34)
	blade_mat.roughness = 0.45
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.18, 0.42, 0.025)
	blade_mesh.material = blade_mat
	var blade := MeshInstance3D.new()
	blade.mesh = blade_mesh
	blade.position = Vector3(0.0, -0.84, 0.0)
	_paddle_prop.add_child(blade)


func _build_head_accessories() -> void:
	# Remember Model/Head local axes: -Z is crown (UP when upright), -Y is face (FORWARD when upright)!
	_sun_hat_prop = Node3D.new()
	_sun_hat_prop.name = "StrawSunHat"
	_sun_hat_prop.position = Vector3(0.0, 0.0, -0.095)
	_sun_hat_prop.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_sun_hat_prop.visible = false
	_head.add_child(_sun_hat_prop)

	var straw_mat := StandardMaterial3D.new()
	straw_mat.albedo_color = Color(0.94, 0.82, 0.52)
	straw_mat.roughness = 0.76
	var ribbon_mat := StandardMaterial3D.new()
	ribbon_mat.albedo_color = Color(0.96, 0.40, 0.34)
	ribbon_mat.roughness = 0.50

	var brim := CylinderMesh.new()
	brim.top_radius = 0.28
	brim.bottom_radius = 0.29
	brim.height = 0.022
	brim.radial_segments = 16
	brim.material = straw_mat
	var brim_inst := MeshInstance3D.new()
	brim_inst.mesh = brim
	_sun_hat_prop.add_child(brim_inst)

	var crown := CylinderMesh.new()
	crown.top_radius = 0.132
	crown.bottom_radius = 0.148
	crown.height = 0.105
	crown.radial_segments = 14
	crown.material = straw_mat
	var crown_inst := MeshInstance3D.new()
	crown_inst.mesh = crown
	crown_inst.position = Vector3(0.0, 0.055, 0.0)
	_sun_hat_prop.add_child(crown_inst)

	var ribbon := CylinderMesh.new()
	ribbon.top_radius = 0.150
	ribbon.bottom_radius = 0.152
	ribbon.height = 0.026
	ribbon.radial_segments = 14
	ribbon.material = ribbon_mat
	var rib_inst := MeshInstance3D.new()
	rib_inst.mesh = ribbon
	rib_inst.position = Vector3(0.0, 0.024, 0.0)
	_sun_hat_prop.add_child(rib_inst)

	_sunglasses_prop = Node3D.new()
	_sunglasses_prop.name = "RetroSunglasses"
	_sunglasses_prop.position = Vector3(0.0, -0.122, -0.022)
	_sunglasses_prop.visible = false
	_head.add_child(_sunglasses_prop)

	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.10, 0.11, 0.14)
	frame_mat.roughness = 0.20
	var lens_mat := StandardMaterial3D.new()
	lens_mat.albedo_color = Color(0.06, 0.14, 0.22)
	lens_mat.roughness = 0.08
	lens_mat.metallic = 0.65

	var bridge := BoxMesh.new()
	bridge.size = Vector3(0.20, 0.02, 0.018)
	bridge.material = frame_mat
	var br_inst := MeshInstance3D.new()
	br_inst.mesh = bridge
	_sunglasses_prop.add_child(br_inst)

	var lens_box := BoxMesh.new()
	lens_box.size = Vector3(0.072, 0.024, 0.048)
	lens_box.material = lens_mat
	for sx in [-0.054, 0.054]:
		var l_inst := MeshInstance3D.new()
		l_inst.mesh = lens_box
		l_inst.position = Vector3(sx, -0.004, 0.004)
		_sunglasses_prop.add_child(l_inst)


func _apply_accessories() -> void:
	if _sun_hat_prop:
		_sun_hat_prop.visible = SaveGame.is_hat_equipped()
	if _sunglasses_prop:
		_sunglasses_prop.visible = SaveGame.is_sunglasses_equipped()


func has_hat_visible() -> bool:
	return _sun_hat_prop != null and _sun_hat_prop.visible


func has_sunglasses_visible() -> bool:
	return _sunglasses_prop != null and _sunglasses_prop.visible


func _set_land_collider(on_land: bool) -> void:
	_land_collider_active = on_land
	if _collider == null:
		return
	if on_land:
		motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
		up_direction = Vector3.UP
		floor_max_angle = deg_to_rad(46.0)
		floor_snap_length = 0.16
		_collider.shape = _land_shape
		_collider.position = Vector3(0.0, -0.30, 0.0)
	else:
		motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
		_collider.shape = _swim_shape
		_collider.position = Vector3.ZERO


func _apply_swimmer_style() -> void:
	var style: Dictionary = GameSettings.SWIMMER_STYLES.get(GameSettings.swimmer_style, GameSettings.SWIMMER_STYLES["classic"])
	if _suit_mat:
		_suit_mat.albedo_color = style["suit"]
	if _cap_mat:
		_cap_mat.albedo_color = style["cap"]


func get_suit_color() -> Color:
	return _suit_mat.albedo_color if _suit_mat else Color.WHITE


## Height of the body's center while floating at the surface.
func float_height() -> float:
	return Water.LEVEL - FLOAT_DEPTH


func is_at_surface() -> bool:
	if _locomotion != Locomotion.SWIMMING:
		return false
	return global_position.y >= float_height() - 0.05


func is_underwater() -> bool:
	if _locomotion == Locomotion.WALKING or _locomotion == Locomotion.LOUNGER_REST or _locomotion == Locomotion.BENCH_SIT or _locomotion == Locomotion.RIDING_SCOOTER or _locomotion == Locomotion.RIDING_PADDLEBOARD or _locomotion == Locomotion.RIDING_FLAMINGO or _locomotion == Locomotion.RIDING_JET_SKI or _locomotion == Locomotion.LADDER_CLIMB or _locomotion == Locomotion.WATERSLIDE or _locomotion == Locomotion.HANG_GLIDING or _locomotion == Locomotion.DANCING:
		return false
	return global_position.y < Water.LEVEL - 0.5


func is_walking_on_deck() -> bool:
	return _locomotion == Locomotion.WALKING


func is_resting_on_lounger() -> bool:
	return _locomotion == Locomotion.LOUNGER_REST


func is_sitting_on_bench() -> bool:
	return _locomotion == Locomotion.BENCH_SIT


func is_riding_scooter() -> bool:
	return _locomotion == Locomotion.RIDING_SCOOTER


func is_riding_paddleboard() -> bool:
	return _locomotion == Locomotion.RIDING_PADDLEBOARD


func is_riding_flamingo() -> bool:
	return _locomotion == Locomotion.RIDING_FLAMINGO


func is_riding_jet_ski() -> bool:
	return _locomotion == Locomotion.RIDING_JET_SKI


func is_riding_waterslide() -> bool:
	return _locomotion == Locomotion.WATERSLIDE


func is_hang_gliding() -> bool:
	return _locomotion == Locomotion.HANG_GLIDING


func is_dancing() -> bool:
	return _locomotion == Locomotion.DANCING


func get_waterslide_progress() -> float:
	return _slide_t


func get_heading_yaw() -> float:
	if _locomotion == Locomotion.SWIMMING:
		return _model.rotation.y
	return _walk_yaw


func get_pet_vehicle_perch() -> Dictionary:
	if _locomotion == Locomotion.RIDING_SCOOTER and _scooter_ref and is_instance_valid(_scooter_ref):
		return {
			"active": true,
			"position": _scooter_ref.global_position + Vector3(0.0, 0.20, -0.30).rotated(Vector3.UP, _walk_yaw),
			"yaw": _walk_yaw,
		}
	if _locomotion == Locomotion.RIDING_PADDLEBOARD and _paddleboard_ref and is_instance_valid(_paddleboard_ref):
		return {
			"active": true,
			"position": _paddleboard_ref.global_position + Vector3(0.0, 0.10, -0.82).rotated(Vector3.UP, _walk_yaw),
			"yaw": _walk_yaw,
		}
	if _locomotion == Locomotion.RIDING_FLAMINGO and _flamingo_ref and is_instance_valid(_flamingo_ref):
		return {
			"active": true,
			"position": _flamingo_ref.global_position + Vector3(0.32, 0.42, -0.34).rotated(Vector3.UP, _walk_yaw),
			"yaw": _walk_yaw,
		}
	if _locomotion == Locomotion.RIDING_JET_SKI and _jet_ski_ref and is_instance_valid(_jet_ski_ref):
		return {
			"active": true,
			"position": _jet_ski_ref.global_position + Vector3(0.0, 0.56, -0.78).rotated(Vector3.UP, _walk_yaw),
			"yaw": _walk_yaw,
		}
	return {"active": false}


func is_diving_from_board() -> bool:
	return _locomotion == Locomotion.DIVING_BOARD


func is_airborne_from_board() -> bool:
	return _locomotion == Locomotion.DIVING_BOARD and _board_phase == BoardPhase.AIRBORNE


func has_board_flipped() -> bool:
	return _board_flipped


func trigger_board_flip() -> bool:
	if not is_airborne_from_board() or _board_flipped:
		return false
	_board_flipped = true
	_board_flipping = true
	_board_flip_time = 0.0
	board_flipped.emit()
	return true


func is_busy_in_transition() -> bool:
	return _locomotion == Locomotion.LADDER_CLIMB or _locomotion == Locomotion.JUMPING_IN or _locomotion == Locomotion.DIVING_BOARD or _locomotion == Locomotion.WATERSLIDE


func is_sprinting() -> bool:
	return controls_enabled and (_locomotion == Locomotion.SWIMMING or _locomotion == Locomotion.WALKING or _locomotion == Locomotion.RIDING_SCOOTER or _locomotion == Locomotion.RIDING_PADDLEBOARD or _locomotion == Locomotion.RIDING_FLAMINGO or _locomotion == Locomotion.RIDING_JET_SKI or _locomotion == Locomotion.HANG_GLIDING) and Input.is_action_pressed("sprint")


func can_vault_pool_edge() -> bool:
	return not _get_rim_vault_target().is_empty()


func start_edge_vault() -> bool:
	var target := _get_rim_vault_target()
	if target.is_empty():
		return false
	start_ladder_climb(target["deck"], float(target["yaw"]))
	return true


func _get_rim_vault_target() -> Dictionary:
	if _locomotion != Locomotion.SWIMMING or not is_at_surface():
		return {}
	var p := global_position
	# Beach shoreline climb-out onto Golden Sand Beach.
	if p.z >= 50.8 and p.z <= 53.5 and absf(p.x) > PIER_HALF_WIDTH + 0.15:
		return {
			"deck": Vector3(clampf(p.x, -WORLD_LIMIT_X + 1.0, WORLD_LIMIT_X - 1.0), BEACH_STAND_Y + STAND_CENTER_OFFSET, 50.4),
			"yaw": 0.0,
		}
	# Lighthouse Island cove climb-out onto sandy island beach.
	if p.x >= 11.2 and p.x <= 25.8 and p.z >= 95.8 and p.z <= 101.2:
		return {
			"deck": Vector3(clampf(p.x, 12.5, 24.5), ISLAND_STAND_Y + STAND_CENTER_OFFSET, 102.2),
			"yaw": PI,
		}
	# Keep clear of the north diving board stand and ocean outside the pool basin.
	if absf(p.x) > 6.1 or absf(p.z) > 12.6:
		return {}
	if absf(p.x) < 1.05 and p.z < -11.35:
		return {}
	var stand_y := DECK_Y + STAND_CENTER_OFFSET
	if p.x >= 5.15:
		return {"deck": Vector3(6.85, stand_y, clampf(p.z, -11.9, 11.9)), "yaw": -PI * 0.5}
	if p.x <= -5.15:
		return {"deck": Vector3(-6.85, stand_y, clampf(p.z, -11.9, 11.9)), "yaw": PI * 0.5}
	if p.z >= 11.65:
		return {"deck": Vector3(clampf(p.x, -5.4, 5.4), stand_y, 13.35), "yaw": PI}
	if p.z <= -11.65:
		return {"deck": Vector3(clampf(p.x, -5.4, 5.4), stand_y, -13.35), "yaw": 0.0}
	return {}


func jump_on_land() -> bool:
	if _locomotion != Locomotion.WALKING:
		return false
	if not is_on_floor() and _coyote_time <= 0.0:
		return false
	velocity.y = JUMP_VELOCITY
	_coyote_time = 0.0
	return true


func start_ladder_climb(deck_landing: Vector3, face_yaw: float) -> void:
	if _locomotion != Locomotion.SWIMMING:
		return
	_set_land_collider(false)
	_locomotion = Locomotion.LADDER_CLIMB
	_transition_time = 0.0
	_start_pos = global_position
	_start_rot = _model.rotation_degrees
	_target_pos = deck_landing
	_target_yaw = face_yaw
	velocity = Vector3.ZERO


func start_lounger_rest(seat_pos: Vector3, lounger_yaw: float, stand_pos: Vector3) -> void:
	if _locomotion != Locomotion.WALKING:
		return
	_set_land_collider(false)
	_locomotion = Locomotion.LOUNGER_REST
	_lounger_yaw = lounger_yaw
	_lounger_stand_pos = stand_pos
	_lounger_elapsed = 0.0
	global_position = seat_pos
	velocity = Vector3.ZERO
	_model.rotation = Vector3(deg_to_rad(10.0), lounger_yaw, PI)
	_left_hip.rotation_degrees = Vector3(11.0, -3.0, 0.0)
	_right_hip.rotation_degrees = Vector3(11.0, 3.0, 0.0)
	_left_shoulder.rotation_degrees = Vector3(-175.0, -26.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-175.0, 26.0, 0.0)
	lounger_rested.emit()


func stand_up_from_lounger() -> void:
	if _locomotion != Locomotion.LOUNGER_REST:
		return
	_locomotion = Locomotion.WALKING
	global_position = _lounger_stand_pos
	_walk_yaw = _lounger_yaw + PI
	_model.rotation = Vector3(deg_to_rad(90.0), _walk_yaw, 0.0)
	velocity = Vector3.ZERO
	_coyote_time = 0.12
	_set_land_collider(true)


func start_bench_sit(seat_pos: Vector3, face_yaw: float, stand_pos: Vector3) -> void:
	if _locomotion != Locomotion.WALKING:
		return
	_set_land_collider(false)
	_locomotion = Locomotion.BENCH_SIT
	_lounger_yaw = face_yaw
	_lounger_stand_pos = stand_pos
	_lounger_elapsed = 0.0
	global_position = seat_pos
	velocity = Vector3.ZERO
	_model.rotation = Vector3(deg_to_rad(86.0), face_yaw, 0.0)
	_left_hip.rotation_degrees = Vector3(-76.0, -4.0, 0.0)
	_right_hip.rotation_degrees = Vector3(-76.0, 4.0, 0.0)
	_left_shoulder.rotation_degrees = Vector3(-164.0, -18.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-124.0 if _holding_lemonade else -164.0, 18.0, 0.0)


func stand_up_from_bench() -> void:
	if _locomotion != Locomotion.BENCH_SIT:
		return
	_locomotion = Locomotion.WALKING
	global_position = _lounger_stand_pos
	_walk_yaw = _lounger_yaw
	_model.rotation = Vector3(deg_to_rad(90.0), _walk_yaw, 0.0)
	velocity = Vector3.ZERO
	_coyote_time = 0.12
	_set_land_collider(true)


func mount_scooter(scooter: Node3D) -> bool:
	if _locomotion != Locomotion.WALKING or scooter == null:
		return false
	set_holding_lemonade(false)
	_scooter_ref = scooter
	if _scooter_ref.has_method("set_ridden"):
		_scooter_ref.set_ridden(true)
	_locomotion = Locomotion.RIDING_SCOOTER
	_walk_yaw = scooter.rotation.y
	_scooter_steer = 0.0
	global_position = Vector3(scooter.global_position.x, scooter.global_position.y + STAND_CENTER_OFFSET + 0.14, scooter.global_position.z)
	velocity = Vector3.ZERO
	_coyote_time = 0.12
	_set_land_collider(true)
	scooter_mounted.emit()
	return true


func dismount_scooter() -> void:
	if _locomotion != Locomotion.RIDING_SCOOTER:
		return
	if _scooter_ref and is_instance_valid(_scooter_ref) and _scooter_ref.has_method("set_ridden"):
		_scooter_ref.set_ridden(false)
	var side_offset := Vector3(1.05, 0.0, 0.0).rotated(Vector3.UP, _walk_yaw)
	global_position += side_offset
	_scooter_ref = null
	_locomotion = Locomotion.WALKING
	velocity = Vector3(velocity.x * 0.25, 0.0, velocity.z * 0.25)


func mount_paddleboard(board: Node3D) -> bool:
	if (_locomotion != Locomotion.WALKING and _locomotion != Locomotion.SWIMMING) or board == null:
		return false
	set_holding_lemonade(false)
	_set_land_collider(false)
	_paddleboard_ref = board
	if _paddleboard_ref.has_method("set_ridden"):
		_paddleboard_ref.set_ridden(true)
	if _paddle_prop:
		_paddle_prop.visible = true
	_locomotion = Locomotion.RIDING_PADDLEBOARD
	_walk_yaw = board.rotation.y
	_scooter_steer = 0.0
	_paddle_phase = 0.0
	global_position = Vector3(board.global_position.x, Water.LEVEL + 0.08 + STAND_CENTER_OFFSET, board.global_position.z)
	velocity = Vector3.ZERO
	ocean_paddled.emit()
	return true


func dismount_paddleboard() -> void:
	if _locomotion != Locomotion.RIDING_PADDLEBOARD:
		return
	if _paddle_prop:
		_paddle_prop.visible = false
	var board_pos := global_position
	if _paddleboard_ref and is_instance_valid(_paddleboard_ref):
		if _paddleboard_ref.has_method("set_ridden"):
			_paddleboard_ref.set_ridden(false)
		_paddleboard_ref.global_position = Vector3(board_pos.x, Water.LEVEL + 0.05, board_pos.z)
	_paddleboard_ref = null
	if board_pos.z <= 54.4 and absf(board_pos.x) > PIER_HALF_WIDTH + 0.35:
		global_position = Vector3(clampf(board_pos.x, -WORLD_LIMIT_X + 1.0, WORLD_LIMIT_X - 1.0), BEACH_STAND_Y + STAND_CENTER_OFFSET, 50.5)
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	elif board_pos.x >= 9.0 and board_pos.x <= 28.0 and board_pos.z >= 93.0 and board_pos.z <= 116.5:
		global_position = Vector3(17.5, ISLAND_STAND_Y + STAND_CENTER_OFFSET, 102.2)
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	else:
		var side := Vector3(0.95, 0.0, 0.0).rotated(Vector3.UP, _walk_yaw)
		global_position = Vector3(clampf(board_pos.x + side.x, -WORLD_LIMIT_X, WORLD_LIMIT_X), float_height(), clampf(board_pos.z + side.z, 52.8, WORLD_LIMIT_SOUTH_Z))
		_locomotion = Locomotion.SWIMMING
		velocity = Vector3.ZERO
		_set_land_collider(false)


func mount_flamingo_float(flamingo: Node3D) -> bool:
	if (_locomotion != Locomotion.WALKING and _locomotion != Locomotion.SWIMMING) or flamingo == null or not flamingo.visible:
		return false
	set_holding_lemonade(false)
	_set_land_collider(false)
	_flamingo_ref = flamingo
	if _flamingo_ref.has_method("set_ridden"):
		_flamingo_ref.set_ridden(true)
	_locomotion = Locomotion.RIDING_FLAMINGO
	_walk_yaw = flamingo.rotation.y
	_scooter_steer = 0.0
	global_position = Vector3(flamingo.global_position.x, Water.LEVEL + 0.42, flamingo.global_position.z)
	velocity = Vector3.ZERO
	flamingo_ridden.emit()
	return true


func dismount_flamingo_float() -> void:
	if _locomotion != Locomotion.RIDING_FLAMINGO:
		return
	var fpos := global_position
	if _flamingo_ref and is_instance_valid(_flamingo_ref):
		if _flamingo_ref.has_method("set_ridden"):
			_flamingo_ref.set_ridden(false)
		_flamingo_ref.global_position = Vector3(fpos.x, Water.LEVEL + 0.06, fpos.z)
	_flamingo_ref = null
	if fpos.z <= 54.4 and absf(fpos.x) > PIER_HALF_WIDTH + 0.35:
		global_position = Vector3(clampf(fpos.x, -WORLD_LIMIT_X + 1.0, WORLD_LIMIT_X - 1.0), BEACH_STAND_Y + STAND_CENTER_OFFSET, 50.5)
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	elif fpos.x >= 9.0 and fpos.x <= 28.0 and fpos.z >= 93.0 and fpos.z <= 116.5:
		global_position = Vector3(17.5, ISLAND_STAND_Y + STAND_CENTER_OFFSET, 102.2)
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	else:
		var side := Vector3(1.15, 0.0, 0.0).rotated(Vector3.UP, _walk_yaw)
		global_position = Vector3(clampf(fpos.x + side.x, -WORLD_LIMIT_X, WORLD_LIMIT_X), float_height(), clampf(fpos.z + side.z, 52.8, WORLD_LIMIT_SOUTH_Z))
		_locomotion = Locomotion.SWIMMING
		velocity = Vector3.ZERO
		_set_land_collider(false)


func mount_jet_ski(jet_ski: Node3D) -> bool:
	if (_locomotion != Locomotion.WALKING and _locomotion != Locomotion.SWIMMING) or jet_ski == null:
		return false
	set_holding_lemonade(false)
	_set_land_collider(false)
	_jet_ski_ref = jet_ski
	if _jet_ski_ref.has_method("set_ridden"):
		_jet_ski_ref.set_ridden(true)
	_locomotion = Locomotion.RIDING_JET_SKI
	_walk_yaw = jet_ski.rotation.y
	_scooter_steer = 0.0
	_jet_ski_height = 0.0
	_jet_ski_vy = 0.0
	_ramp_cooldown = 0.0
	global_position = Vector3(jet_ski.global_position.x, Water.LEVEL + 0.86, jet_ski.global_position.z)
	velocity = Vector3.ZERO
	jet_ski_ridden.emit()
	return true


func dismount_jet_ski() -> void:
	if _locomotion != Locomotion.RIDING_JET_SKI:
		return
	var jpos := global_position
	if _jet_ski_ref and is_instance_valid(_jet_ski_ref):
		if _jet_ski_ref.has_method("set_ridden"):
			_jet_ski_ref.set_ridden(false)
		_jet_ski_ref.global_position = Vector3(jpos.x, Water.LEVEL + 0.08, jpos.z)
	_jet_ski_ref = null
	_jet_ski_height = 0.0
	_jet_ski_vy = 0.0
	if jpos.z <= 54.4 and absf(jpos.x) > PIER_HALF_WIDTH + 0.35:
		global_position = Vector3(clampf(jpos.x, -WORLD_LIMIT_X + 1.0, WORLD_LIMIT_X - 1.0), BEACH_STAND_Y + STAND_CENTER_OFFSET, 50.5)
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	elif jpos.x >= 9.0 and jpos.x <= 28.0 and jpos.z >= 93.0 and jpos.z <= 116.5:
		global_position = Vector3(17.5, ISLAND_STAND_Y + STAND_CENTER_OFFSET, 102.2)
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	elif absf(jpos.x) <= 6.8 and jpos.z >= 49.0 and jpos.z <= 69.8:
		global_position = Vector3(1.4, 0.62 + STAND_CENTER_OFFSET, clampf(jpos.z, 52.0, 68.0))
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
	else:
		var side := Vector3(1.2, 0.0, 0.0).rotated(Vector3.UP, _walk_yaw)
		global_position = Vector3(clampf(jpos.x + side.x, -WORLD_LIMIT_X, WORLD_LIMIT_X), float_height(), clampf(jpos.z + side.z, 52.8, WORLD_LIMIT_SOUTH_Z))
		_locomotion = Locomotion.SWIMMING
		velocity = Vector3.ZERO
		_set_land_collider(false)


func launch_jet_ski_ramp() -> void:
	if _locomotion != Locomotion.RIDING_JET_SKI:
		return
	_jet_ski_vy = 8.4
	_ramp_cooldown = 0.9
	wave_ramp_jumped.emit()


func start_waterslide_ride(slide: Node3D) -> bool:
	if (_locomotion != Locomotion.WALKING and _locomotion != Locomotion.SWIMMING) or slide == null or not slide.has_method("sample_world_pose"):
		return false
	set_holding_lemonade(false)
	_set_land_collider(false)
	_slide_ref = slide
	_slide_t = 0.0
	_slide_airborne = false
	_slide_vel = Vector3.ZERO
	_locomotion = Locomotion.WATERSLIDE
	var pose: Dictionary = _slide_ref.sample_world_pose(0.0)
	global_position = pose["position"]
	_walk_yaw = float(pose["yaw"])
	velocity = Vector3.ZERO
	return true


func launch_hang_glider(glider: Node3D) -> bool:
	if (_locomotion != Locomotion.WALKING and _locomotion != Locomotion.SWIMMING) or glider == null or not glider.has_method("get_takeoff_position"):
		return false
	set_holding_lemonade(false)
	_set_land_collider(false)
	_glider_ref = glider
	_glider_ref.set_flying(true)
	_locomotion = Locomotion.HANG_GLIDING
	_walk_yaw = 0.0
	_glider_vy = 6.4
	_glider_roll = 0.0
	_glider_flight_time = 0.0
	global_position = _glider_ref.get_takeoff_position()
	velocity = Vector3(0.0, _glider_vy, -GLIDER_SPEED)
	_glider_ref.sync_with_rider(global_position, _walk_yaw, 0.0, 0.14)
	hang_glider_launched.emit()
	return true


func release_hang_glider() -> void:
	if _locomotion != Locomotion.HANG_GLIDING:
		return
	if _glider_ref and is_instance_valid(_glider_ref):
		_glider_ref.set_flying(false)
	_glider_ref = null
	var on_island := global_position.x >= 9.0 and global_position.x <= 27.5 and global_position.z >= 93.0 and global_position.z <= 116.5
	var over_ocean := global_position.z >= 52.0 and not on_island
	var over_pool := absf(global_position.x) < BASIN_EDGE_X and absf(global_position.z) < BASIN_EDGE_Z
	if over_ocean or over_pool:
		_set_land_collider(false)
		_locomotion = Locomotion.SWIMMING
		global_position.y = float_height()
		velocity = Vector3(velocity.x * 0.35, -1.4, velocity.z * 0.35)
		diving_board_splashed.emit()
	else:
		_set_land_collider(true)
		_locomotion = Locomotion.WALKING
		global_position.y = maxf(global_position.y, 1.40)
		velocity = Vector3(velocity.x * 0.3, -0.5, velocity.z * 0.3)
		_coyote_time = 0.12


func start_dancing(floor_node: Node) -> bool:
	if _locomotion != Locomotion.WALKING or floor_node == null:
		return false
	_dance_floor_ref = floor_node
	if _dance_floor_ref.has_method("set_party_active"):
		_dance_floor_ref.set_party_active(true)
	_locomotion = Locomotion.DANCING
	_dance_phase = 0.0
	_dance_base_pos = global_position
	velocity = Vector3.ZERO
	return true


func stop_dancing() -> void:
	if _locomotion != Locomotion.DANCING:
		return
	if _dance_floor_ref and is_instance_valid(_dance_floor_ref) and _dance_floor_ref.has_method("set_party_active"):
		_dance_floor_ref.set_party_active(false)
	_dance_floor_ref = null
	global_position = _dance_base_pos
	_locomotion = Locomotion.WALKING
	_set_land_collider(true)
	velocity = Vector3.ZERO


func jump_into_pool(dir_xz: Vector2) -> void:
	if _locomotion != Locomotion.WALKING:
		return
	set_holding_lemonade(false)
	_set_land_collider(false)
	_locomotion = Locomotion.JUMPING_IN
	_jump_splashed = false
	_jump_plunge_time = 0.0
	var dir := dir_xz.normalized() if dir_xz.length_squared() > 0.01 else Vector2(-signf(global_position.x), 0.0)
	_walk_yaw = atan2(-dir.x, -dir.y)
	var dist_x := maxf(absf(global_position.x) - 4.8, 0.0)
	var dist_z := maxf(absf(global_position.z) - 11.2, 0.0)
	var horiz_speed := maxf(3.2, maxf(dist_x, dist_z) * 1.45 + 1.8)
	_jump_vel = Vector3(dir.x * horiz_speed, 2.4, dir.y * horiz_speed)


func start_diving_board_jump() -> void:
	if _locomotion != Locomotion.SWIMMING and _locomotion != Locomotion.WALKING:
		return
	_set_land_collider(false)
	_locomotion = Locomotion.DIVING_BOARD
	_board_phase = BoardPhase.CLIMB
	_board_phase_time = 0.0
	_board_flipping = false
	_board_flip_time = 0.0
	_board_flipped = false
	_start_pos = global_position
	_start_rot = _model.rotation_degrees
	_board_vel = Vector3.ZERO
	velocity = Vector3.ZERO


func _physics_process(delta: float) -> void:
	match _locomotion:
		Locomotion.SWIMMING:
			_step_swimming(delta)
		Locomotion.LADDER_CLIMB:
			_step_ladder_climb(delta)
		Locomotion.WALKING:
			_step_walking(delta)
		Locomotion.LOUNGER_REST:
			_step_lounger_rest(delta)
		Locomotion.BENCH_SIT:
			_step_bench_sit(delta)
		Locomotion.RIDING_SCOOTER:
			_step_riding_scooter(delta)
		Locomotion.RIDING_PADDLEBOARD:
			_step_riding_paddleboard(delta)
		Locomotion.RIDING_FLAMINGO:
			_step_riding_flamingo(delta)
		Locomotion.RIDING_JET_SKI:
			_step_riding_jet_ski(delta)
		Locomotion.JUMPING_IN:
			_step_jumping_in(delta)
		Locomotion.DIVING_BOARD:
			_step_diving_board(delta)
		Locomotion.WATERSLIDE:
			_step_waterslide(delta)
		Locomotion.HANG_GLIDING:
			_step_hang_gliding(delta)
		Locomotion.DANCING:
			_step_dancing(delta)


func _step_swimming(delta: float) -> void:
	var at_surface := is_at_surface()
	var blend := 1.0 - exp(-ACCELERATION * delta)

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var sprinting := is_sprinting()
	var speed := (SURFACE_SPRINT_SPEED if sprinting else SURFACE_SPEED) if at_surface else (UNDERWATER_SPRINT_SPEED if sprinting else UNDERWATER_SPEED)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * speed, blend)

	if at_surface and controls_enabled and Input.is_action_just_pressed("rise") and can_vault_pool_edge():
		start_edge_vault()
		return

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

	# Keep ocean swimming within resort sea bounds and allow wading right up onto the beach.
	if global_position.z > 20.0:
		global_position.x = clampf(global_position.x, -WORLD_LIMIT_X, WORLD_LIMIT_X)
		global_position.z = clampf(global_position.z, 51.4, WORLD_LIMIT_SOUTH_Z)
		if at_surface and global_position.z <= 52.2 and absf(global_position.x) > PIER_HALF_WIDTH + 0.2 and direction.z < -0.2:
			start_edge_vault()
			return
		if at_surface and global_position.x >= 11.2 and global_position.x <= 25.8 and global_position.z >= 96.5 and global_position.z <= 101.2 and direction.z > 0.2:
			start_edge_vault()
			return

	_orient_model(horizontal, delta)
	_animate_limbs(delta)


func _step_ladder_climb(delta: float) -> void:
	_transition_time += delta
	var t := clampf(_transition_time / LADDER_CLIMB_DURATION, 0.0, 1.0)
	var s := smoothstep(0.0, 1.0, t)
	var pos := _start_pos.lerp(_target_pos, s)
	pos.y += sin(s * PI) * 0.25
	global_position = pos
	_model.rotation_degrees = Vector3(
		lerpf(_start_rot.x, 90.0, s),
		rad_to_deg(lerp_angle(deg_to_rad(_start_rot.y), _target_yaw, s)),
		lerpf(_start_rot.z, 0.0, s)
	)
	var climb_cycle := sin(t * TAU * 1.5)
	_left_hip.rotation_degrees.x = climb_cycle * 22.0
	_right_hip.rotation_degrees.x = -climb_cycle * 22.0
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-172.0 - climb_cycle * 20.0, -20.0, 0.0), 0.3)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-172.0 + climb_cycle * 20.0, 20.0, 0.0), 0.3)
	if t >= 1.0:
		_walk_yaw = _target_yaw
		_locomotion = Locomotion.WALKING
		velocity = Vector3.ZERO
		_coyote_time = 0.12
		_set_land_collider(true)
		climbed_to_deck.emit()


func _step_walking(delta: float) -> void:
	if not _land_collider_active:
		_set_land_collider(true)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var target_speed := JOG_SPEED if is_sprinting() else WALK_SPEED
	var grounded := is_on_floor()
	if grounded:
		_coyote_time = 0.10
	else:
		_coyote_time = maxf(0.0, _coyote_time - delta)

	var accel := 11.0 if grounded else 5.5
	var blend := 1.0 - exp(-accel * delta)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * target_speed, blend)
	var vy := velocity.y
	if controls_enabled and Input.is_action_just_pressed("rise") and (grounded or _coyote_time > 0.0):
		vy = JUMP_VELOCITY
		_coyote_time = 0.0
	elif grounded and vy < 0.0:
		vy = -0.2
	else:
		vy = maxf(vy - LAND_GRAVITY * delta, -22.0)

	velocity = Vector3(horizontal.x, vy, horizontal.z)
	move_and_slide()

	# Keep player within open resort grounds and ocean bounds.
	global_position.x = clampf(global_position.x, -WORLD_LIMIT_X, WORLD_LIMIT_X)
	global_position.z = clampf(global_position.z, WORLD_LIMIT_NORTH_Z, WORLD_LIMIT_SOUTH_Z)

	# Falling or jumping into the pool basin splashes cleanly back into swimming.
	var over_basin := absf(global_position.x) < BASIN_EDGE_X and absf(global_position.z) < BASIN_EDGE_Z
	if over_basin and global_position.y <= Water.LEVEL + 0.55:
		set_holding_lemonade(false)
		_set_land_collider(false)
		_locomotion = Locomotion.SWIMMING
		global_position.y = minf(global_position.y, float_height())
		velocity = Vector3(velocity.x * 0.55, minf(velocity.y * 0.45, -1.2), velocity.z * 0.55)
		diving_board_splashed.emit()
		return

	# Wading down the beach slope or leaping off any edge of the Wooden Sunset Pier enters ocean swimming!
	if global_position.z >= 52.0 and global_position.y <= Water.LEVEL + 0.55:
		var plunged_from_pier := velocity.y < -2.0
		set_holding_lemonade(false)
		_set_land_collider(false)
		_locomotion = Locomotion.SWIMMING
		global_position.y = minf(global_position.y, float_height())
		velocity = Vector3(velocity.x * 0.55, minf(velocity.y * 0.45, -1.3 if plunged_from_pier else -0.25), velocity.z * 0.55)
		if plunged_from_pier:
			diving_board_splashed.emit()
		return

	var move_speed := Vector2(velocity.x, velocity.z).length()
	var walk_weight := clampf(move_speed / WALK_SPEED, 0.0, 1.45)
	if move_speed > 0.15:
		var desired_yaw := atan2(-velocity.x, -velocity.z)
		_walk_yaw = lerp_angle(_walk_yaw, desired_yaw, 1.0 - exp(-10.0 * delta))

	var anim_blend := 1.0 - exp(-12.0 * delta)
	_model.rotation.y = _walk_yaw
	if not is_on_floor():
		_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(84.0), anim_blend)
		_model.rotation.z = lerpf(_model.rotation.z, 0.0, anim_blend)
		_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, 18.0, anim_blend)
		_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -12.0, anim_blend)
		_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-135.0, -24.0, 0.0), anim_blend)
		_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-135.0, 24.0, 0.0), anim_blend)
	else:
		_walk_phase = fmod(_walk_phase + delta * lerpf(2.0, 8.8, walk_weight), TAU)
		var stride := sin(_walk_phase) * walk_weight
		_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(lerpf(90.0, 85.0, minf(walk_weight, 1.0))), anim_blend)
		_model.rotation.z = lerpf(_model.rotation.z, deg_to_rad(stride * 2.5), anim_blend)
		_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, stride * 24.0, anim_blend)
		_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -stride * 24.0, anim_blend)
		_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-172.0 - stride * 22.0, -20.0, 0.0), anim_blend)
		var right_arm_target := Vector3(-106.0, 10.0, 0.0) if _holding_marshmallow else (Vector3(-118.0, 14.0, 0.0) if _holding_lemonade else Vector3(-172.0 + stride * 22.0, 20.0, 0.0))
		_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(right_arm_target, anim_blend)


func _step_bench_sit(delta: float) -> void:
	_lounger_elapsed += delta
	_idle_phase = fmod(_idle_phase + delta * 1.4, TAU)
	_model.rotation = Vector3(deg_to_rad(86.0 + sin(_idle_phase) * 0.8), _lounger_yaw, 0.0)
	if not controls_enabled or _lounger_elapsed < 0.25:
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input.length_squared() > 0.05 or Input.is_action_just_pressed("rise"):
		stand_up_from_bench()


func _step_riding_scooter(delta: float) -> void:
	if _scooter_ref == null or not is_instance_valid(_scooter_ref):
		_locomotion = Locomotion.WALKING
		return
	if not _land_collider_active:
		_set_land_collider(true)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var target_speed := SCOOTER_BOOST_SPEED if is_sprinting() else SCOOTER_SPEED
	var grounded := is_on_floor()
	if grounded:
		_coyote_time = 0.10
	else:
		_coyote_time = maxf(0.0, _coyote_time - delta)

	var accel := 8.5 if grounded else 3.5
	var blend := 1.0 - exp(-accel * delta)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * target_speed, blend)
	var vy := velocity.y
	if controls_enabled and Input.is_action_just_pressed("rise") and (grounded or _coyote_time > 0.0):
		vy = JUMP_VELOCITY * 0.94
		_coyote_time = 0.0
	elif grounded and vy < 0.0:
		vy = -0.2
	else:
		vy = maxf(vy - LAND_GRAVITY * delta, -22.0)

	velocity = Vector3(horizontal.x, vy, horizontal.z)
	move_and_slide()

	global_position.x = clampf(global_position.x, -WORLD_LIMIT_X, WORLD_LIMIT_X)
	global_position.z = clampf(global_position.z, WORLD_LIMIT_NORTH_Z, 69.5)
	if global_position.z > SHORELINE_Z and absf(global_position.x) > PIER_HALF_WIDTH:
		global_position.z = SHORELINE_Z

	# Prevent driving into the pool basin — stop neatly at the pool rim.
	if absf(global_position.x) < BASIN_EDGE_X + 0.45 and absf(global_position.z) < BASIN_EDGE_Z + 0.45:
		if absf(global_position.x) / (BASIN_EDGE_X + 0.45) > absf(global_position.z) / (BASIN_EDGE_Z + 0.45):
			global_position.x = signf(global_position.x) * (BASIN_EDGE_X + 0.45)
			velocity.x = 0.0
		else:
			global_position.z = signf(global_position.z) * (BASIN_EDGE_Z + 0.45)
			velocity.z = 0.0

	var move_speed := Vector2(velocity.x, velocity.z).length()
	var prev_yaw := _walk_yaw
	if move_speed > 0.25:
		var desired_yaw := atan2(-velocity.x, -velocity.z)
		_walk_yaw = lerp_angle(_walk_yaw, desired_yaw, 1.0 - exp(-9.0 * delta))
	var yaw_delta := wrapf(_walk_yaw - prev_yaw, -PI, PI)
	_scooter_steer = lerpf(_scooter_steer, clampf(yaw_delta * 16.0, -1.0, 1.0), 1.0 - exp(-10.0 * delta))

	var anim_blend := 1.0 - exp(-12.0 * delta)
	_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(82.0), anim_blend)
	_model.rotation.y = _walk_yaw
	_model.rotation.z = lerpf(_model.rotation.z, clampf(-_scooter_steer * 0.16, -0.22, 0.22), anim_blend)
	_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, 8.0, anim_blend)
	_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -8.0, anim_blend)
	# Both arms reach forward to grip the scooter handlebars.
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-124.0, -14.0, 0.0), anim_blend)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-124.0, 14.0, 0.0), anim_blend)

	var feet_pos := Vector3(global_position.x, global_position.y - STAND_CENTER_OFFSET, global_position.z)
	if _scooter_ref.has_method("sync_with_rider"):
		_scooter_ref.sync_with_rider(feet_pos, _walk_yaw, move_speed, _scooter_steer, delta)


func _step_riding_paddleboard(delta: float) -> void:
	if _paddleboard_ref == null or not is_instance_valid(_paddleboard_ref):
		if _paddle_prop:
			_paddle_prop.visible = false
		_locomotion = Locomotion.SWIMMING
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var target_speed := PADDLE_SPRINT_SPEED if is_sprinting() else PADDLE_SPEED
	var blend := 1.0 - exp(-5.5 * delta)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * target_speed, blend)
	velocity = Vector3(horizontal.x, 0.0, horizontal.z)
	global_position += velocity * delta

	global_position.x = clampf(global_position.x, -WORLD_LIMIT_X + 1.5, WORLD_LIMIT_X - 1.5)
	global_position.z = clampf(global_position.z, 52.8, WORLD_LIMIT_SOUTH_Z - 1.5)
	# Keep clear of the wooden sunset pier pilings while gliding over the water.
	if absf(global_position.x) < PIER_HALF_WIDTH + 0.55 and global_position.z < 70.4:
		global_position.x = (PIER_HALF_WIDTH + 0.55) * (1.0 if global_position.x >= 0.0 else -1.0)
		velocity.x = 0.0

	var move_speed := Vector2(velocity.x, velocity.z).length()
	var prev_yaw := _walk_yaw
	if move_speed > 0.2:
		var desired_yaw := atan2(-velocity.x, -velocity.z)
		_walk_yaw = lerp_angle(_walk_yaw, desired_yaw, 1.0 - exp(-7.5 * delta))
	var yaw_delta := wrapf(_walk_yaw - prev_yaw, -PI, PI)
	_scooter_steer = lerpf(_scooter_steer, clampf(yaw_delta * 14.0, -1.0, 1.0), 1.0 - exp(-9.0 * delta))

	var paddle_weight := clampf(move_speed / PADDLE_SPEED, 0.0, 1.35)
	_paddle_phase = fmod(_paddle_phase + delta * lerpf(1.4, 5.8, paddle_weight), TAU)
	var stroke := sin(_paddle_phase) * paddle_weight
	var anim_blend := 1.0 - exp(-10.0 * delta)
	_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(85.0), anim_blend)
	_model.rotation.y = _walk_yaw
	_model.rotation.z = lerpf(_model.rotation.z, clampf(-_scooter_steer * 0.14, -0.18, 0.18), anim_blend)
	_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, 10.0, anim_blend)
	_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -10.0, anim_blend)
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-128.0 + stroke * 18.0, -18.0, 0.0), anim_blend)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-118.0 - stroke * 28.0, 16.0, 0.0), anim_blend)

	var feet_pos := Vector3(global_position.x, Water.LEVEL + 0.05, global_position.z)
	if _paddleboard_ref.has_method("sync_with_rider"):
		_paddleboard_ref.sync_with_rider(feet_pos, _walk_yaw, move_speed, _scooter_steer, delta)
	global_position.y = _paddleboard_ref.global_position.y + STAND_CENTER_OFFSET + 0.03


func _step_riding_flamingo(delta: float) -> void:
	if _flamingo_ref == null or not is_instance_valid(_flamingo_ref):
		_locomotion = Locomotion.SWIMMING
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var target_speed := FLAMINGO_SPRINT_SPEED if is_sprinting() else FLAMINGO_SPEED
	var blend := 1.0 - exp(-4.8 * delta)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * target_speed, blend)
	velocity = Vector3(horizontal.x, 0.0, horizontal.z)
	global_position += velocity * delta

	global_position.x = clampf(global_position.x, -WORLD_LIMIT_X + 1.8, WORLD_LIMIT_X - 1.8)
	global_position.z = clampf(global_position.z, 53.0, WORLD_LIMIT_SOUTH_Z - 1.5)
	if absf(global_position.x) < PIER_HALF_WIDTH + 0.95 and global_position.z < 70.6:
		global_position.x = (PIER_HALF_WIDTH + 0.95) * (1.0 if global_position.x >= 0.0 else -1.0)
		velocity.x = 0.0

	var move_speed := Vector2(velocity.x, velocity.z).length()
	var prev_yaw := _walk_yaw
	if move_speed > 0.18:
		var desired_yaw := atan2(-velocity.x, -velocity.z)
		_walk_yaw = lerp_angle(_walk_yaw, desired_yaw, 1.0 - exp(-6.8 * delta))
	var yaw_delta := wrapf(_walk_yaw - prev_yaw, -PI, PI)
	_scooter_steer = lerpf(_scooter_steer, clampf(yaw_delta * 12.0, -1.0, 1.0), 1.0 - exp(-8.0 * delta))

	var anim_blend := 1.0 - exp(-10.0 * delta)
	_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(78.0), anim_blend)
	_model.rotation.y = _walk_yaw
	_model.rotation.z = lerpf(_model.rotation.z, clampf(-_scooter_steer * 0.12, -0.15, 0.15), anim_blend)
	_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, -72.0, anim_blend)
	_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -72.0, anim_blend)
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-126.0, -34.0, 0.0), anim_blend)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-126.0, 34.0, 0.0), anim_blend)

	if _flamingo_ref.has_method("sync_with_rider"):
		_flamingo_ref.sync_with_rider(global_position, _walk_yaw, move_speed, _scooter_steer, delta)
	global_position.y = _flamingo_ref.global_position.y + 0.44


func _step_riding_jet_ski(delta: float) -> void:
	if _jet_ski_ref == null or not is_instance_valid(_jet_ski_ref):
		_locomotion = Locomotion.SWIMMING
		return
	if _lighthouse_ref == null:
		var root := get_parent()
		if root:
			_lighthouse_ref = root.get_node_or_null("PoolEnvironment/PoolsideProps/ResortWorld/LighthouseIsland")
	_ramp_cooldown = maxf(0.0, _ramp_cooldown - delta)

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if controls_enabled else Vector2.ZERO
	var yaw: float = camera_rig.yaw if camera_rig else 0.0
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var target_speed := JET_SKI_TURBO_SPEED if is_sprinting() else JET_SKI_SPEED
	var blend := 1.0 - exp(-6.2 * delta)
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).lerp(direction * target_speed, blend)

	if controls_enabled and Input.is_action_just_pressed("rise") and _jet_ski_height <= 0.04:
		_jet_ski_vy = 5.4
	if _ramp_cooldown <= 0.0 and _jet_ski_height <= 0.25 and _lighthouse_ref and _lighthouse_ref.has_method("is_near_wave_ramp") and bool(_lighthouse_ref.is_near_wave_ramp(global_position)):
		launch_jet_ski_ramp()

	if _jet_ski_height > 0.0 or _jet_ski_vy > 0.0:
		var prev_h := _jet_ski_height
		_jet_ski_vy -= JET_SKI_GRAVITY * delta
		_jet_ski_height += _jet_ski_vy * delta
		if _jet_ski_height <= 0.0:
			_jet_ski_height = 0.0
			if prev_h > 0.45 or _jet_ski_vy < -4.5:
				diving_board_splashed.emit()
			_jet_ski_vy = 0.0

	velocity = Vector3(horizontal.x, _jet_ski_vy, horizontal.z)
	global_position += Vector3(horizontal.x, 0.0, horizontal.z) * delta

	global_position.x = clampf(global_position.x, -WORLD_LIMIT_X + 1.5, WORLD_LIMIT_X - 1.5)
	global_position.z = clampf(global_position.z, 53.0, WORLD_LIMIT_SOUTH_Z - 1.5)
	# Keep clear of the Sunset Pier pilings & Lighthouse Island dry plateau.
	if absf(global_position.x) < PIER_HALF_WIDTH + 0.95 and global_position.z < 70.6:
		global_position.x = (PIER_HALF_WIDTH + 0.95) * (1.0 if global_position.x >= 0.0 else -1.0)
		velocity.x = 0.0
	if global_position.x > 9.8 and global_position.x < 27.2 and global_position.z > 99.6 and global_position.z < 115.2:
		if global_position.z < 103.0:
			global_position.z = 99.6
			velocity.z = 0.0
		elif global_position.x < 18.5:
			global_position.x = 9.8
			velocity.x = 0.0
		else:
			global_position.x = 27.2
			velocity.x = 0.0

	var move_speed := Vector2(velocity.x, velocity.z).length()
	var prev_yaw := _walk_yaw
	if move_speed > 0.25:
		var desired_yaw := atan2(-velocity.x, -velocity.z)
		_walk_yaw = lerp_angle(_walk_yaw, desired_yaw, 1.0 - exp(-8.5 * delta))
	var yaw_delta := wrapf(_walk_yaw - prev_yaw, -PI, PI)
	_scooter_steer = lerpf(_scooter_steer, clampf(yaw_delta * 14.0, -1.0, 1.0), 1.0 - exp(-10.0 * delta))

	var anim_blend := 1.0 - exp(-11.0 * delta)
	_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(74.0), anim_blend)
	_model.rotation.y = _walk_yaw
	_model.rotation.z = lerpf(_model.rotation.z, clampf(-_scooter_steer * 0.20, -0.25, 0.25), anim_blend)
	_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, -56.0, anim_blend)
	_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -56.0, anim_blend)
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-120.0, -16.0, 0.0), anim_blend)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-120.0, 16.0, 0.0), anim_blend)

	if _jet_ski_ref.has_method("sync_with_rider"):
		_jet_ski_ref.sync_with_rider(global_position, _walk_yaw, move_speed, _scooter_steer, _jet_ski_height, _jet_ski_vy, delta)
	global_position.y = _jet_ski_ref.global_position.y + 0.78


func _step_lounger_rest(delta: float) -> void:
	_lounger_elapsed += delta
	_idle_phase = fmod(_idle_phase + delta * 1.4, TAU)
	var breathe := sin(_idle_phase) * 1.2
	_model.rotation = Vector3(deg_to_rad(10.0 + breathe), _lounger_yaw, PI)
	if not controls_enabled or _lounger_elapsed < 0.25:
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input.length_squared() > 0.05 or Input.is_action_just_pressed("rise"):
		stand_up_from_lounger()


func _step_jumping_in(delta: float) -> void:
	if not _jump_splashed:
		_jump_vel.y -= BOARD_GRAVITY * delta
		global_position += _jump_vel * delta
		if global_position.y < DECK_Y + 0.15:
			global_position.x = clampf(global_position.x, -5.4, 5.4)
			global_position.z = clampf(global_position.z, -11.9, 11.9)
		var horiz := Vector2(_jump_vel.x, _jump_vel.z).length()
		var target_pitch := clampf(rad_to_deg(atan2(_jump_vel.y, maxf(horiz, 0.5))), -55.0, 62.0)
		_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(target_pitch), 1.0 - exp(-10.0 * delta))
		_model.rotation.y = _walk_yaw
		_model.rotation.z = lerpf(_model.rotation.z, 0.0, 1.0 - exp(-10.0 * delta))
		_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-8.0, 10.0, 0.0), 0.25)
		_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-8.0, -10.0, 0.0), 0.25)
		if global_position.y <= Water.LEVEL:
			_jump_splashed = true
			_jump_plunge_time = 0.0
			diving_board_splashed.emit()
	else:
		_jump_plunge_time += delta
		_jump_vel *= exp(-5.0 * delta)
		_jump_vel.y = move_toward(_jump_vel.y, 0.0, 5.5 * delta)
		global_position += _jump_vel * delta
		global_position.x = clampf(global_position.x, -5.4, 5.4)
		global_position.z = clampf(global_position.z, -11.9, 11.9)
		global_position.y = clampf(global_position.y, -2.2, float_height())
		_model.rotation.x = lerpf(_model.rotation.x, deg_to_rad(-10.0), 1.0 - exp(-8.0 * delta))
		if _jump_plunge_time >= 0.35:
			_locomotion = Locomotion.SWIMMING
			velocity = _jump_vel
			return
	velocity = _jump_vel


func _step_diving_board(delta: float) -> void:
	_board_phase_time += delta
	var prev_pos := global_position
	var stand_y := BOARD_TOP_Y + STAND_CENTER_OFFSET

	match _board_phase:
		BoardPhase.CLIMB:
			var t := clampf(_board_phase_time / BOARD_CLIMB_DURATION, 0.0, 1.0)
			var s := smoothstep(0.0, 1.0, t)
			var side_sign := 1.0 if _start_pos.x >= 0.0 else -1.0
			var deck_step := Vector3(side_sign * 0.85, 1.45, -12.65)
			var board_back := Vector3(0.0, stand_y, -12.65)
			var p0 := _start_pos.lerp(deck_step, s)
			var p1 := deck_step.lerp(board_back, s)
			global_position = p0.lerp(p1, s)
			_model.rotation_degrees = Vector3(
				lerpf(_start_rot.x, 90.0, s),
				rad_to_deg(lerp_angle(deg_to_rad(_start_rot.y), PI, s)),
				lerpf(_start_rot.z, 0.0, s)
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
			var dip := sin(minf(t / 0.72, 1.0) * PI)
			var board_flex := -dip * 0.09
			_set_board_flex(board_flex)
			var lift := maxf((t - 0.65) / 0.35, 0.0)
			global_position = Vector3(0.0, stand_y - dip * 0.18 + lift * 0.10, -10.25 + lift * 0.14)
			_model.rotation_degrees = Vector3(lerpf(87.0, 66.0, t), 180.0, 0.0)
			_left_hip.rotation_degrees.x = dip * 22.0
			_right_hip.rotation_degrees.x = dip * 22.0
			var arm_x := lerpf(-196.0, -16.0, smoothstep(0.35, 1.0, t))
			_left_shoulder.rotation_degrees = Vector3(arm_x, -12.0, 0.0)
			_right_shoulder.rotation_degrees = Vector3(arm_x, 12.0, 0.0)
			if t >= 1.0:
				_set_board_flex(0.0)
				_board_phase = BoardPhase.AIRBORNE
				_board_phase_time = 0.0
				_board_vel = Vector3(0.0, 3.85, 3.7)
				diving_board_launched.emit()

		BoardPhase.AIRBORNE:
			if controls_enabled and not _board_flipped and Input.is_action_just_pressed("rise"):
				trigger_board_flip()
			_board_vel.y -= BOARD_GRAVITY * delta
			global_position += _board_vel * delta
			var target_pitch := clampf(rad_to_deg(atan2(_board_vel.y, _board_vel.z)), -68.0, 68.0)
			if _board_flipping:
				_board_flip_time += delta
				var ft := clampf(_board_flip_time / BOARD_FLIP_DURATION, 0.0, 1.0)
				var flip_deg := smoothstep(0.0, 1.0, ft) * 360.0
				var tuck := sin(ft * PI)
				_model.rotation_degrees.x = target_pitch - flip_deg
				_left_shoulder.rotation_degrees = Vector3(lerpf(-4.0, -78.0, tuck), 12.0, 0.0)
				_right_shoulder.rotation_degrees = Vector3(lerpf(-4.0, -78.0, tuck), -12.0, 0.0)
				_left_hip.rotation_degrees.x = lerpf(-4.0, 44.0, tuck)
				_right_hip.rotation_degrees.x = lerpf(-4.0, 44.0, tuck)
				if ft >= 1.0:
					_board_flipping = false
					_model.rotation_degrees.x = target_pitch
			else:
				_model.rotation_degrees.x = lerpf(_model.rotation_degrees.x, target_pitch, 1.0 - exp(-9.0 * delta))
				_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(Vector3(-4.0, 8.0, 0.0), 1.0 - exp(-10.0 * delta))
				_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(Vector3(-4.0, -8.0, 0.0), 1.0 - exp(-10.0 * delta))
				_left_hip.rotation_degrees.x = lerpf(_left_hip.rotation_degrees.x, -4.0, 1.0 - exp(-10.0 * delta))
				_right_hip.rotation_degrees.x = lerpf(_right_hip.rotation_degrees.x, -4.0, 1.0 - exp(-10.0 * delta))
			_model.rotation_degrees.y = 180.0
			_model.rotation_degrees.z = 0.0
			if global_position.y <= Water.LEVEL:
				_board_flipping = false
				diving_board_splashed.emit()
				_board_phase = BoardPhase.PLUNGE
				_board_phase_time = 0.0

		BoardPhase.PLUNGE:
			var t := clampf(_board_phase_time / BOARD_PLUNGE_DURATION, 0.0, 1.0)
			_board_vel *= exp(-4.8 * delta)
			_board_vel.y = move_toward(_board_vel.y, 0.0, 6.0 * delta)
			global_position += _board_vel * delta
			global_position.y = clampf(global_position.y, -2.8, float_height())
			var target_pitch := lerpf(-58.0, -10.0, smoothstep(0.0, 1.0, t))
			_model.rotation_degrees.x = lerpf(_model.rotation_degrees.x, target_pitch, 1.0 - exp(-7.0 * delta))
			_model.rotation_degrees.y = 180.0
			if t >= 1.0:
				_board_phase = BoardPhase.NONE
				_locomotion = Locomotion.SWIMMING
				velocity = _board_vel
				return

	if delta > 0.0:
		velocity = (global_position - prev_pos) / delta


func _set_board_flex(offset_y: float) -> void:
	if _diving_board_mesh == null or not is_instance_valid(_diving_board_mesh):
		return
	_diving_board_mesh.position.y = _board_rest_y + offset_y
	_diving_board_mesh.rotation_degrees.x = offset_y * 38.0


func _step_waterslide(delta: float) -> void:
	if _slide_ref == null or not is_instance_valid(_slide_ref):
		_locomotion = Locomotion.SWIMMING
		return
	var prev := global_position
	if not _slide_airborne:
		_slide_t = minf(_slide_t + delta * lerpf(0.24, 0.42, _slide_t), 1.0)
		var pose: Dictionary = _slide_ref.sample_world_pose(_slide_t)
		global_position = pose["position"]
		_walk_yaw = float(pose["yaw"])
		_model.rotation = Vector3(deg_to_rad(12.0), _walk_yaw, 0.0)
		_left_hip.rotation_degrees.x = 8.0
		_right_hip.rotation_degrees.x = 8.0
		_left_shoulder.rotation_degrees = Vector3(-95.0, -34.0, 0.0)
		_right_shoulder.rotation_degrees = Vector3(-95.0, 34.0, 0.0)
		if _slide_t >= 1.0:
			_slide_airborne = true
			_slide_vel = _slide_ref.get_exit_launch_velocity()
	else:
		_slide_vel.y -= LAND_GRAVITY * 0.72 * delta
		global_position += _slide_vel * delta
		_model.rotation = Vector3(deg_to_rad(28.0), _walk_yaw, 0.0)
		if global_position.y <= Water.LEVEL:
			_slide_ref = null
			_slide_airborne = false
			_locomotion = Locomotion.SWIMMING
			global_position.y = float_height()
			velocity = Vector3(_slide_vel.x * 0.40, -1.35, _slide_vel.z * 0.40)
			diving_board_splashed.emit()
			waterslide_finished.emit()
			return
	if delta > 0.0:
		velocity = (global_position - prev) / delta


func _step_hang_gliding(delta: float) -> void:
	if _glider_ref == null or not is_instance_valid(_glider_ref):
		release_hang_glider()
		return
	_glider_flight_time += delta
	var steer_in := Input.get_axis("move_right", "move_left") if controls_enabled else 0.0
	_walk_yaw = fmod(_walk_yaw + steer_in * 1.45 * delta, TAU)
	_glider_roll = lerpf(_glider_roll, steer_in * deg_to_rad(24.0), 1.0 - exp(-6.0 * delta))

	var target_vy := -0.85
	if _glider_flight_time < 1.15:
		target_vy = 5.4
	elif controls_enabled and Input.is_action_pressed("rise"):
		target_vy = 2.8 if global_position.y < GLIDER_MAX_ALT else 0.0
	elif controls_enabled and Input.is_action_pressed("dive"):
		target_vy = -5.4
	_glider_vy = lerpf(_glider_vy, target_vy, 1.0 - exp(-4.5 * delta))

	var speed := GLIDER_BOOST_SPEED if is_sprinting() else GLIDER_SPEED
	var fwd := Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, _walk_yaw) * speed
	velocity = Vector3(fwd.x, _glider_vy, fwd.z)
	global_position += velocity * delta
	global_position.x = clampf(global_position.x, -WORLD_LIMIT_X, WORLD_LIMIT_X)
	global_position.z = clampf(global_position.z, WORLD_LIMIT_NORTH_Z, WORLD_LIMIT_SOUTH_Z)
	global_position.y = clampf(global_position.y, Water.LEVEL + 0.25, GLIDER_MAX_ALT)

	var pitch_ang := clampf(_glider_vy * 0.04, -0.24, 0.24)
	_model.rotation = Vector3(deg_to_rad(14.0) + pitch_ang, _walk_yaw, _glider_roll)
	_left_hip.rotation_degrees.x = -8.0
	_right_hip.rotation_degrees.x = -8.0
	_left_shoulder.rotation_degrees = Vector3(-42.0, 14.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-42.0, -14.0, 0.0)
	_glider_ref.sync_with_rider(global_position, _walk_yaw, _glider_roll, pitch_ang)

	if _glider_flight_time > 0.85:
		var on_island := global_position.x >= 9.0 and global_position.x <= 27.5 and global_position.z >= 93.0 and global_position.z <= 116.5
		var over_ocean := global_position.z >= 52.0 and not on_island
		var over_pool := absf(global_position.x) < BASIN_EDGE_X and absf(global_position.z) < BASIN_EDGE_Z
		if (over_ocean or over_pool) and global_position.y <= Water.LEVEL + 0.55:
			release_hang_glider()
		elif not over_ocean and not over_pool and global_position.y <= 1.50:
			release_hang_glider()


func _step_dancing(delta: float) -> void:
	_dance_phase = fmod(_dance_phase + delta * 6.4, TAU)
	var groove := sin(_dance_phase)
	var bounce := absf(sin(_dance_phase)) * 0.16
	global_position = _dance_base_pos + Vector3(0.0, bounce, 0.0)
	_model.rotation = Vector3(deg_to_rad(88.0), _walk_yaw + groove * 0.24, deg_to_rad(groove * 9.0))
	_left_hip.rotation_degrees.x = groove * 22.0
	_right_hip.rotation_degrees.x = -groove * 22.0
	_left_shoulder.rotation_degrees = Vector3(-118.0 + groove * 44.0, -28.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-118.0 - groove * 44.0, 28.0, 0.0)
	if not controls_enabled or _dance_phase < 0.8:
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input.length_squared() > 0.08 or Input.is_action_just_pressed("rise"):
		stop_dancing()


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
		var s := sin(_stroke_phase)
		var c := cos(_stroke_phase)
		target_roll = s * 9.5 * minf(swim_weight, 1.25)
		left_arm_rot = Vector3(s * 44.0, 14.0 + c * 22.0, 0.0)
		right_arm_rot = Vector3(-s * 44.0, -14.0 + c * 22.0, 0.0)
	else:
		var sweep := sin(_stroke_phase)
		var pull := cos(_stroke_phase)
		target_roll = 0.0
		left_arm_rot = Vector3(pull * 14.0, 26.0 + sweep * 36.0, 0.0)
		right_arm_rot = Vector3(pull * 14.0, -26.0 - sweep * 36.0, 0.0)

	_model.rotation_degrees.z = lerpf(_model.rotation_degrees.z, target_roll, blend)
	_left_shoulder.rotation_degrees = _left_shoulder.rotation_degrees.lerp(left_arm_rot, blend)
	_right_shoulder.rotation_degrees = _right_shoulder.rotation_degrees.lerp(right_arm_rot, blend)
