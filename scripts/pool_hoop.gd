extends Node3D
## Floating beach-ball target hoop anchored gently in the pool. Pushing the
## BeachBall into the floating ring triggers celebratory droplets and a chime.

signal goal_scored(total_goals: int)

const SCORE_RADIUS := 0.88
const SCORE_COOLDOWN := 2.2

var _time := 0.0
var _base_y := 0.0
var _cooldown := 0.0
var _score := 0
var _celebrate_pulse := 0.0
var _ball: Node3D
var _score_audio: AudioStreamPlayer3D
var _celebrate_particles: CPUParticles3D
var _ring_node: Node3D


func _ready() -> void:
	_base_y = Water.LEVEL + 0.03
	_build_hoop()
	_ball = get_parent().get_node_or_null("BeachBall") as Node3D if get_parent() else null
	_score_audio = AudioStreamPlayer3D.new()
	_score_audio.name = "HoopScore"
	_score_audio.stream = load("res://assets/audio/hoop_score.wav")
	_score_audio.unit_size = 5.0
	_score_audio.max_distance = 22.0
	_score_audio.bus = &"Effects"
	add_child(_score_audio)
	_score_audio.tree_exiting.connect(_score_audio.stop)
	var ambience := get_node_or_null("../../PoolAmbience")
	if ambience and ambience.has_signal("preparing_to_quit"):
		ambience.preparing_to_quit.connect(_score_audio.stop)


func _process(delta: float) -> void:
	_time += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	_celebrate_pulse = move_toward(_celebrate_pulse, 0.0, delta * 2.4)

	position.y = _base_y + sin(_time * 1.55 + 0.9) * 0.025
	if _ring_node:
		var pop := 1.0 + sin(_celebrate_pulse * PI) * 0.14
		_ring_node.scale = Vector3(pop, 1.0, pop)
		_ring_node.rotation_degrees.x = sin(_time * 1.2) * 2.5
		_ring_node.rotation_degrees.z = cos(_time * 1.1) * 2.5

	if _ball == null and get_parent():
		_ball = get_parent().get_node_or_null("BeachBall") as Node3D
	if _ball and is_instance_valid(_ball) and _cooldown <= 0.0:
		var dist_xz := Vector2(_ball.global_position.x - global_position.x, _ball.global_position.z - global_position.z).length()
		if dist_xz <= SCORE_RADIUS:
			trigger_score()


func trigger_score() -> void:
	_cooldown = SCORE_COOLDOWN
	_score += 1
	_celebrate_pulse = 1.0
	if _score_audio:
		_score_audio.play()
	if _celebrate_particles:
		_celebrate_particles.restart()
		_celebrate_particles.emitting = true
	goal_scored.emit(_score)


func get_score() -> int:
	return _score


func _build_hoop() -> void:
	_ring_node = Node3D.new()
	add_child(_ring_node)

	var mat_red := StandardMaterial3D.new()
	mat_red.albedo_color = Color(0.95, 0.28, 0.24)
	mat_red.roughness = 0.28

	var mat_white := StandardMaterial3D.new()
	mat_white.albedo_color = Color(0.98, 0.98, 0.97)
	mat_white.roughness = 0.35

	var mat_yellow := StandardMaterial3D.new()
	mat_yellow.albedo_color = Color(0.98, 0.80, 0.18)
	mat_yellow.roughness = 0.3

	# Horizontal floating goal ring on the water surface.
	var ring := TorusMesh.new()
	ring.inner_radius = 0.84
	ring.outer_radius = 1.02
	ring.rings = 24
	ring.ring_segments = 10
	ring.material = mat_red
	var ring_inst := MeshInstance3D.new()
	ring_inst.mesh = ring
	_ring_node.add_child(ring_inst)

	# Four cheerful striped buoys around the perimeter.
	var buoy := SphereMesh.new()
	buoy.radius = 0.15
	buoy.height = 0.28
	buoy.radial_segments = 10
	buoy.rings = 6
	for i in range(4):
		var a := float(i) * PI * 0.5
		var b := MeshInstance3D.new()
		b.mesh = buoy
		b.material_override = mat_white if i % 2 == 0 else mat_yellow
		b.position = Vector3(cos(a) * 0.93, 0.04, sin(a) * 0.93)
		_ring_node.add_child(b)

	# Small festive marker flags on two opposite buoys so the goal reads clearly from across the pool.
	var post := CylinderMesh.new()
	post.top_radius = 0.02
	post.bottom_radius = 0.024
	post.height = 0.65
	post.radial_segments = 8
	post.material = mat_white

	var pennant := BoxMesh.new()
	pennant.size = Vector3(0.24, 0.15, 0.02)
	pennant.material = mat_yellow

	for side in [-1.0, 1.0]:
		var p := MeshInstance3D.new()
		p.mesh = post
		p.position = Vector3(side * 0.93, 0.36, 0.0)
		_ring_node.add_child(p)
		var f := MeshInstance3D.new()
		f.mesh = pennant
		f.position = Vector3(side * 0.81, 0.58, 0.0)
		_ring_node.add_child(f)

	# Celebratory sparkling water droplet burst.
	var drop_mat := StandardMaterial3D.new()
	drop_mat.albedo_color = Color(0.95, 0.99, 1.0, 0.9)
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop_mat.emission_enabled = true
	drop_mat.emission = Color(0.98, 0.86, 0.36)
	drop_mat.emission_energy_multiplier = 0.6

	var drop_mesh := SphereMesh.new()
	drop_mesh.radius = 0.045
	drop_mesh.height = 0.09
	drop_mesh.radial_segments = 6
	drop_mesh.rings = 4
	drop_mesh.material = drop_mat

	_celebrate_particles = CPUParticles3D.new()
	_celebrate_particles.amount = 26
	_celebrate_particles.lifetime = 0.72
	_celebrate_particles.one_shot = true
	_celebrate_particles.explosiveness = 0.94
	_celebrate_particles.emitting = false
	_celebrate_particles.mesh = drop_mesh
	_celebrate_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_celebrate_particles.emission_ring_radius = 0.88
	_celebrate_particles.emission_ring_inner_radius = 0.75
	_celebrate_particles.emission_ring_height = 0.05
	_celebrate_particles.direction = Vector3(0.0, 1.0, 0.0)
	_celebrate_particles.spread = 32.0
	_celebrate_particles.gravity = Vector3(0.0, -7.5, 0.0)
	_celebrate_particles.initial_velocity_min = 2.6
	_celebrate_particles.initial_velocity_max = 4.2
	add_child(_celebrate_particles)
