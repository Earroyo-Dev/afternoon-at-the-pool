extends Node3D
## Kickable beach-lawn soccer ball that rolls and hops across the resort grass
## and celebrates when shot into the southwest Beach Soccer Goal.

signal soccer_goal_scored(total_goals: int)

const RADIUS := 0.28
const CONTACT_RADIUS := 0.85
const MAX_SPEED := 11.5
const GRASS_DRAG := 1.65
const GRAVITY := 14.0
const LAWN_Y := 0.28
const FIELD_MIN_X := -36.0
const FIELD_MAX_X := -16.5
const FIELD_MIN_Z := 7.0
const FIELD_MAX_Z := 26.5
const HOME_POS := Vector3(-25.5, LAWN_Y + RADIUS, 16.5)

var _vel_xz := Vector2.ZERO
var _vel_y := 0.0
var _height := 0.0
var _kick_cooldown := 0.0
var _reset_timer := 0.0
var _goals := 0
var _swimmer: CharacterBody3D
var _ball_mesh: Node3D
var _kick_audio: AudioStreamPlayer3D
var _goal_audio: AudioStreamPlayer3D
var _celebrate_particles: CPUParticles3D


func _ready() -> void:
	position = HOME_POS
	_build_mesh()
	_swimmer = get_tree().current_scene.get_node_or_null("Swimmer") as CharacterBody3D if get_tree().current_scene else null
	_kick_audio = AudioStreamPlayer3D.new()
	_kick_audio.name = "SoccerKick"
	_kick_audio.stream = load("res://assets/audio/toy_bounce.wav")
	_kick_audio.unit_size = 4.0
	_kick_audio.max_distance = 18.0
	_kick_audio.pitch_scale = 0.72
	_kick_audio.bus = &"Effects"
	add_child(_kick_audio)
	_goal_audio = AudioStreamPlayer3D.new()
	_goal_audio.name = "SoccerGoal"
	_goal_audio.stream = load("res://assets/audio/hoop_score.wav")
	_goal_audio.unit_size = 5.5
	_goal_audio.max_distance = 24.0
	_goal_audio.bus = &"Effects"
	add_child(_goal_audio)
	for player in [_kick_audio, _goal_audio]:
		player.tree_exiting.connect(player.stop)
	var ambience := get_node_or_null("../../../PoolAmbience")
	if ambience and ambience.has_signal("preparing_to_quit"):
		ambience.preparing_to_quit.connect(_stop_audio)


func _stop_audio() -> void:
	if _kick_audio:
		_kick_audio.stop()
	if _goal_audio:
		_goal_audio.stop()


func _process(delta: float) -> void:
	_kick_cooldown = maxf(0.0, _kick_cooldown - delta)
	if _reset_timer > 0.0:
		_reset_timer = maxf(0.0, _reset_timer - delta)
		if _reset_timer == 0.0:
			position = HOME_POS
			_vel_xz = Vector2.ZERO
			_vel_y = 0.0
			_height = 0.0
		return

	_handle_swimmer_kick()

	if _vel_xz.length_squared() > 0.0004:
		var move := _vel_xz * delta
		position.x += move.x
		position.z += move.y
		_vel_xz *= exp(-GRASS_DRAG * delta)
		if _ball_mesh:
			var roll_axis := Vector3(move.y, 0.0, -move.x)
			var dist := move.length()
			if dist > 0.0001:
				_ball_mesh.rotate(roll_axis.normalized(), dist / RADIUS)
		_check_goal_and_bounds()
	else:
		_vel_xz = Vector2.ZERO

	if _height > 0.0 or _vel_y > 0.0:
		_vel_y -= GRAVITY * delta
		_height += _vel_y * delta
		if _height <= 0.0:
			_height = 0.0
			if absf(_vel_y) > 1.2:
				_vel_y = -_vel_y * 0.42
			else:
				_vel_y = 0.0
	position.y = LAWN_Y + RADIUS + _height


func kick(impulse_xz: Vector2, pop_y: float = 2.6) -> void:
	_vel_xz = (_vel_xz + impulse_xz).limit_length(MAX_SPEED)
	_vel_y = maxf(_vel_y, pop_y)
	if _kick_cooldown <= 0.0 and _kick_audio:
		_kick_cooldown = 0.28
		_kick_audio.play()


func trigger_goal() -> void:
	_goals = SaveGame.add_soccer_goal()
	_reset_timer = 1.6
	_vel_xz = Vector2.ZERO
	if _goal_audio:
		_goal_audio.play()
	if _celebrate_particles:
		_celebrate_particles.restart()
		_celebrate_particles.emitting = true
	soccer_goal_scored.emit(_goals)


func set_goals(count: int) -> void:
	_goals = maxi(0, count)


func get_goals() -> int:
	return _goals


func _handle_swimmer_kick() -> void:
	if _swimmer == null or not is_instance_valid(_swimmer):
		return
	var on_land: bool = (_swimmer.has_method("is_walking_on_deck") and bool(_swimmer.is_walking_on_deck())) or (_swimmer.has_method("is_riding_scooter") and bool(_swimmer.is_riding_scooter()))
	if not on_land:
		return
	var offset := Vector2(global_position.x - _swimmer.global_position.x, global_position.z - _swimmer.global_position.z)
	var dist := offset.length()
	if dist >= CONTACT_RADIUS:
		return
	var dir := offset.normalized() if dist > 0.01 else Vector2(-1.0, 0.0)
	var speed := Vector2(_swimmer.velocity.x, _swimmer.velocity.z).length()
	kick(dir * maxf(speed * 1.35, 3.8), 1.8 + minf(speed * 0.25, 2.2))


func _check_goal_and_bounds() -> void:
	# Goal mouth at x <= -33.7, z in [14.7, 18.3].
	if position.x <= -33.7 and position.x >= -35.6 and position.z >= 14.75 and position.z <= 18.25:
		trigger_goal()
		return
	if position.x < FIELD_MIN_X:
		position.x = FIELD_MIN_X
		_vel_xz.x = absf(_vel_xz.x) * 0.65
	elif position.x > FIELD_MAX_X:
		position.x = FIELD_MAX_X
		_vel_xz.x = -absf(_vel_xz.x) * 0.65
	if position.z < FIELD_MIN_Z:
		position.z = FIELD_MIN_Z
		_vel_xz.y = absf(_vel_xz.y) * 0.65
	elif position.z > FIELD_MAX_Z:
		position.z = FIELD_MAX_Z
		_vel_xz.y = -absf(_vel_xz.y) * 0.65


func _build_mesh() -> void:
	_ball_mesh = Node3D.new()
	add_child(_ball_mesh)

	var mat_white := StandardMaterial3D.new()
	mat_white.albedo_color = Color(0.97, 0.97, 0.96)
	mat_white.roughness = 0.35

	var mat_dark := StandardMaterial3D.new()
	mat_dark.albedo_color = Color(0.14, 0.16, 0.20)
	mat_dark.roughness = 0.42

	var core := SphereMesh.new()
	core.radius = RADIUS
	core.height = RADIUS * 2.0
	core.radial_segments = 16
	core.rings = 10
	core.material = mat_white
	var core_inst := MeshInstance3D.new()
	core_inst.mesh = core
	_ball_mesh.add_child(core_inst)

	# Stylized dark soccer patches around the sphere.
	var patch := SphereMesh.new()
	patch.radius = 0.088
	patch.height = 0.176
	patch.radial_segments = 8
	patch.rings = 5
	patch.material = mat_dark
	var dirs := [
		Vector3(1, 0, 0), Vector3(-1, 0, 0),
		Vector3(0, 1, 0), Vector3(0, -1, 0),
		Vector3(0, 0, 1), Vector3(0, 0, -1),
	]
	for d: Vector3 in dirs:
		var p := MeshInstance3D.new()
		p.mesh = patch
		p.position = d * (RADIUS - 0.062)
		_ball_mesh.add_child(p)

	var spark_mat := StandardMaterial3D.new()
	spark_mat.albedo_color = Color(1.0, 0.92, 0.38)
	spark_mat.emission_enabled = true
	spark_mat.emission = Color(1.0, 0.85, 0.28)
	spark_mat.emission_energy_multiplier = 1.4
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.05
	spark_mesh.height = 0.10
	spark_mesh.material = spark_mat

	_celebrate_particles = CPUParticles3D.new()
	_celebrate_particles.amount = 28
	_celebrate_particles.lifetime = 0.85
	_celebrate_particles.one_shot = true
	_celebrate_particles.explosiveness = 0.95
	_celebrate_particles.emitting = false
	_celebrate_particles.mesh = spark_mesh
	_celebrate_particles.direction = Vector3(0.0, 1.0, 0.0)
	_celebrate_particles.spread = 55.0
	_celebrate_particles.gravity = Vector3(0.0, -7.5, 0.0)
	_celebrate_particles.initial_velocity_min = 3.2
	_celebrate_particles.initial_velocity_max = 5.4
	add_child(_celebrate_particles)
