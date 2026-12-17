extends Node3D
## Tropical Sun-Shower Rain & Grand 7-Band Ocean Rainbow!
## Controlled via Settings -> Weather ("sunny" / "rain") or by ringing the
## brass Tropical Weather Bell mounted on the VIP Cabana post.

const BELL_POS := Vector3(-10.15, 0.295, 33.55)
const RAINBOW_CENTER := Vector3(4.0, 0.5, 122.0)
const RAINBOW_SEGMENTS := 20
const RAINBOW_COLORS := [
	Color(1.00, 0.24, 0.24, 0.34),
	Color(1.00, 0.56, 0.16, 0.34),
	Color(1.00, 0.92, 0.20, 0.34),
	Color(0.26, 0.92, 0.42, 0.32),
	Color(0.18, 0.86, 0.98, 0.32),
	Color(0.28, 0.46, 1.00, 0.30),
	Color(0.72, 0.34, 0.98, 0.28),
]

var _camera: Camera3D
var _rain_particles: CPUParticles3D
var _rainbow_root: Node3D
var _weather_active := false


func _ready() -> void:
	_build_weather_bell()
	_build_rain_emitter()
	_build_ocean_rainbow()
	GameSettings.changed.connect(_apply_weather)
	_apply_weather()


func set_camera(camera: Camera3D) -> void:
	_camera = camera


func get_weather_bell_anchor() -> Vector3:
	return BELL_POS


func is_rain_active() -> bool:
	return _weather_active


func is_rainbow_visible() -> bool:
	return _rainbow_root != null and _rainbow_root.visible


func toggle_weather() -> String:
	var next := "rain" if GameSettings.weather != "rain" else "sunny"
	GameSettings.set_preference("weather", next)
	return next


func _process(_delta: float) -> void:
	if not _weather_active or _rain_particles == null or _camera == null or not is_instance_valid(_camera):
		return
	var cam_pos := _camera.global_position
	var above_water := cam_pos.y >= Water.LEVEL + 0.05
	_rain_particles.emitting = above_water
	if above_water:
		_rain_particles.global_position = cam_pos + Vector3(0.0, 8.2, 0.0)


func _apply_weather() -> void:
	_weather_active = (GameSettings.weather == "rain")
	if _rain_particles:
		_rain_particles.emitting = _weather_active
		_rain_particles.visible = _weather_active
	if _rainbow_root:
		_rainbow_root.visible = _weather_active


func _build_weather_bell() -> void:
	var mat_wood := StandardMaterial3D.new()
	mat_wood.albedo_color = Color(0.44, 0.29, 0.18)
	mat_wood.roughness = 0.78

	var mat_brass := StandardMaterial3D.new()
	mat_brass.albedo_color = Color(1.0, 0.82, 0.26)
	mat_brass.metallic = 0.82
	mat_brass.roughness = 0.22

	var post_root := Node3D.new()
	post_root.position = BELL_POS
	add_child(post_root)

	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.06
	post_mesh.bottom_radius = 0.075
	post_mesh.height = 1.48
	post_mesh.material = mat_wood
	var post := MeshInstance3D.new()
	post.mesh = post_mesh
	post.position = Vector3(0.0, 0.74, 0.0)
	post_root.add_child(post)

	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.32, 0.06, 0.06)
	arm_mesh.material = mat_wood
	var arm := MeshInstance3D.new()
	arm.mesh = arm_mesh
	arm.position = Vector3(0.12, 1.42, 0.0)
	post_root.add_child(arm)

	var bell_mesh := CylinderMesh.new()
	bell_mesh.top_radius = 0.05
	bell_mesh.bottom_radius = 0.14
	bell_mesh.height = 0.22
	bell_mesh.material = mat_brass
	var bell := MeshInstance3D.new()
	bell.mesh = bell_mesh
	bell.position = Vector3(0.22, 1.28, 0.0)
	post_root.add_child(bell)


func _build_rain_emitter() -> void:
	_rain_particles = CPUParticles3D.new()
	_rain_particles.name = "TropicalRainParticles"
	_rain_particles.amount = 220
	_rain_particles.lifetime = 0.85
	_rain_particles.preprocess = 0.5
	_rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain_particles.emission_box_extents = Vector3(13.5, 0.4, 13.5)
	_rain_particles.direction = Vector3(0.06, -1.0, 0.03)
	_rain_particles.spread = 3.5
	_rain_particles.gravity = Vector3(0.0, -9.8, 0.0)
	_rain_particles.initial_velocity_min = 13.5
	_rain_particles.initial_velocity_max = 16.5

	var drop_mat := StandardMaterial3D.new()
	drop_mat.albedo_color = Color(0.84, 0.94, 1.0, 0.50)
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var streak := BoxMesh.new()
	streak.size = Vector3(0.022, 0.48, 0.022)
	streak.material = drop_mat
	_rain_particles.mesh = streak
	_rain_particles.emitting = false
	_rain_particles.visible = false
	add_child(_rain_particles)


func _build_ocean_rainbow() -> void:
	_rainbow_root = Node3D.new()
	_rainbow_root.name = "OceanRainbowArch"
	_rainbow_root.position = RAINBOW_CENTER
	_rainbow_root.visible = false
	add_child(_rainbow_root)

	# Build 7 concentric sky-only semicircular rainbow bands arching over Lighthouse Island & the sea!
	var a_start := 0.04 * PI
	var a_end := 0.96 * PI
	var step := (a_end - a_start) / float(RAINBOW_SEGMENTS)

	for band_i in range(RAINBOW_COLORS.size()):
		var radius := 58.0 - float(band_i) * 0.95
		var band_mat := StandardMaterial3D.new()
		band_mat.albedo_color = RAINBOW_COLORS[band_i]
		band_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		band_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		band_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

		var chord_len := 2.0 * radius * sin(step * 0.5) * 1.05
		var seg_mesh := BoxMesh.new()
		seg_mesh.size = Vector3(chord_len, 0.98, 0.18)
		seg_mesh.material = band_mat

		for s in range(RAINBOW_SEGMENTS):
			var ang := a_start + (float(s) + 0.5) * step
			var mi := MeshInstance3D.new()
			mi.mesh = seg_mesh
			mi.position = Vector3(cos(ang) * radius, sin(ang) * radius, 0.0)
			mi.rotation.z = ang - PI * 0.5
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_rainbow_root.add_child(mi)
