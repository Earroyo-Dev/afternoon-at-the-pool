extends Node3D
## Drives lightweight world-space water particles (underwater bubble trail,
## surface wake droplets, and dive/resurface splash bursts) for the swimmer.

const MIN_UNDERWATER_SPEED := 0.35
const MIN_SURFACE_SPEED := 0.65

var _swimmer: CharacterBody3D
var _bubbles: CPUParticles3D
var _wake: CPUParticles3D
var _splash: CPUParticles3D
var _ring_mesh: TorusMesh
var _active_rings: Array[Dictionary] = []


func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	_swimmer = get_parent() as CharacterBody3D
	_build_emitters()
	var audio := _swimmer.get_node_or_null("SwimmerAudio")
	if audio and audio.has_signal("cue_played"):
		audio.cue_played.connect(_on_audio_cue)
	if _swimmer and _swimmer.has_signal("diving_board_splashed"):
		_swimmer.diving_board_splashed.connect(_on_diving_board_splashed)


func _physics_process(delta: float) -> void:
	_update_splash_rings(delta)
	if _swimmer == null:
		return
	var horizontal_speed := Vector2(_swimmer.velocity.x, _swimmer.velocity.z).length()
	var total_speed := _swimmer.velocity.length()
	_bubbles.emitting = _swimmer.is_underwater() and total_speed > MIN_UNDERWATER_SPEED
	_wake.emitting = _swimmer.is_at_surface() and horizontal_speed > MIN_SURFACE_SPEED


func _on_audio_cue(cue: StringName) -> void:
	if cue == &"dive" or cue == &"resurface":
		_trigger_splash(1.0)


func _on_diving_board_splashed() -> void:
	_trigger_splash(1.55)


func _trigger_splash(intensity: float) -> void:
	var center := Vector3(_swimmer.global_position.x, Water.LEVEL + 0.04, _swimmer.global_position.z)
	_splash.global_position = center
	_splash.initial_velocity_min = 1.9 * intensity
	_splash.initial_velocity_max = 3.3 * intensity
	_splash.restart()
	_splash.emitting = true
	_spawn_splash_ring(center, intensity, 0.0)
	if intensity > 1.2:
		_spawn_splash_ring(center, intensity * 0.78, 0.14)


func _spawn_splash_ring(center: Vector3, intensity: float, delay: float) -> void:
	if _ring_mesh == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.99, 1.0, 0.0)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var inst := MeshInstance3D.new()
	inst.mesh = _ring_mesh
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inst.top_level = true
	inst.position = Vector3(center.x, Water.LEVEL + 0.025, center.z)
	inst.scale = Vector3(0.35, 0.12, 0.35)
	add_child(inst)
	_active_rings.append({
		"node": inst,
		"mat": mat,
		"age": -delay,
		"duration": 0.85 * clampf(intensity, 0.8, 1.45),
		"max_scale": 2.4 * intensity,
	})


func _update_splash_rings(delta: float) -> void:
	var i := _active_rings.size() - 1
	while i >= 0:
		var ring: Dictionary = _active_rings[i]
		var age: float = float(ring["age"]) + delta
		ring["age"] = age
		var duration: float = float(ring["duration"])
		var node: MeshInstance3D = ring["node"]
		var mat: StandardMaterial3D = ring["mat"]
		if age >= duration:
			node.queue_free()
			_active_rings.remove_at(i)
		elif age >= 0.0:
			var t := age / duration
			var s := lerpf(0.35, float(ring["max_scale"]), 1.0 - pow(1.0 - t, 2.0))
			node.scale = Vector3(s, 0.12, s)
			mat.albedo_color.a = sin(t * PI) * 0.55
		i -= 1


func _build_emitters() -> void:
	var bubble_mat := StandardMaterial3D.new()
	bubble_mat.albedo_color = Color(0.82, 0.96, 1.0, 0.72)
	bubble_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bubble_mat.roughness = 0.08
	bubble_mat.emission_enabled = true
	bubble_mat.emission = Color(0.65, 0.9, 1.0)
	bubble_mat.emission_energy_multiplier = 0.35

	var bubble_mesh := SphereMesh.new()
	bubble_mesh.radius = 0.036
	bubble_mesh.height = 0.072
	bubble_mesh.radial_segments = 8
	bubble_mesh.rings = 4
	bubble_mesh.material = bubble_mat

	var droplet_mat := StandardMaterial3D.new()
	droplet_mat.albedo_color = Color(0.95, 0.99, 1.0, 0.85)
	droplet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	droplet_mat.roughness = 0.12

	var droplet_mesh := SphereMesh.new()
	droplet_mesh.radius = 0.042
	droplet_mesh.height = 0.084
	droplet_mesh.radial_segments = 6
	droplet_mesh.rings = 4
	droplet_mesh.material = droplet_mat

	_bubbles = CPUParticles3D.new()
	_bubbles.name = "BubbleTrail"
	_bubbles.amount = 22
	_bubbles.lifetime = 1.1
	_bubbles.local_coords = false
	_bubbles.emitting = false
	_bubbles.mesh = bubble_mesh
	_bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_bubbles.emission_sphere_radius = 0.25
	_bubbles.direction = Vector3(0.0, 1.0, 0.0)
	_bubbles.spread = 32.0
	_bubbles.gravity = Vector3(0.0, 1.6, 0.0)
	_bubbles.initial_velocity_min = 0.25
	_bubbles.initial_velocity_max = 0.65
	_bubbles.scale_amount_min = 0.55
	_bubbles.scale_amount_max = 1.2
	add_child(_bubbles)

	_wake = CPUParticles3D.new()
	_wake.name = "SurfaceWake"
	_wake.position = Vector3(0.0, 0.08, 0.0)
	_wake.amount = 18
	_wake.lifetime = 0.55
	_wake.local_coords = false
	_wake.emitting = false
	_wake.mesh = droplet_mesh
	_wake.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_wake.emission_sphere_radius = 0.32
	_wake.direction = Vector3(0.0, 1.0, 0.0)
	_wake.spread = 65.0
	_wake.gravity = Vector3(0.0, -3.5, 0.0)
	_wake.initial_velocity_min = 0.45
	_wake.initial_velocity_max = 1.1
	_wake.scale_amount_min = 0.6
	_wake.scale_amount_max = 1.15
	add_child(_wake)

	_splash = CPUParticles3D.new()
	_splash.name = "SplashBurst"
	_splash.amount = 22
	_splash.lifetime = 0.58
	_splash.one_shot = true
	_splash.explosiveness = 0.92
	_splash.local_coords = false
	_splash.emitting = false
	_splash.mesh = droplet_mesh
	_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_splash.emission_sphere_radius = 0.28
	_splash.direction = Vector3(0.0, 1.0, 0.0)
	_splash.spread = 52.0
	_splash.gravity = Vector3(0.0, -8.5, 0.0)
	_splash.initial_velocity_min = 1.9
	_splash.initial_velocity_max = 3.3
	_splash.scale_amount_min = 0.7
	_splash.scale_amount_max = 1.35
	add_child(_splash)

	_ring_mesh = TorusMesh.new()
	_ring_mesh.inner_radius = 0.42
	_ring_mesh.outer_radius = 0.50
	_ring_mesh.rings = 24
	_ring_mesh.ring_segments = 6
