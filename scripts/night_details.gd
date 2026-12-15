extends Node3D
## Recessed underwater pool wall lamps and overhead starlight dome that fade in
## smoothly during Night Swim mode without adding shadow-casting overhead.

const LAMP_MAX_EMISSION := 5.5
const BASIN_LIGHT_MAX_ENERGY := 2.6

var _night_intensity := 0.0
var _time := 0.0
var _lamp_mat: StandardMaterial3D
var _star_mat: StandardMaterial3D
var _basin_lights: Array[OmniLight3D] = []
var _star_root: Node3D


func _ready() -> void:
	_build_underwater_lamps()
	_build_star_field()
	set_night_intensity(0.0)


func _process(delta: float) -> void:
	if _night_intensity <= 0.01:
		return
	_time += delta
	if _lamp_mat:
		var pulse := 0.95 + 0.05 * sin(_time * 1.8)
		_lamp_mat.emission_energy_multiplier = _night_intensity * LAMP_MAX_EMISSION * pulse
	if _star_mat:
		var twinkle := 0.86 + 0.14 * sin(_time * 2.7)
		_star_mat.albedo_color.a = clampf(_night_intensity * twinkle, 0.0, 1.0)


func set_night_intensity(intensity: float) -> void:
	_night_intensity = clampf(intensity, 0.0, 1.0)
	if _lamp_mat:
		_lamp_mat.emission_energy_multiplier = _night_intensity * LAMP_MAX_EMISSION
		_lamp_mat.albedo_color = Color(0.76, 0.86, 0.90).lerp(Color(0.86, 0.99, 1.0), _night_intensity)
	for light in _basin_lights:
		light.light_energy = _night_intensity * BASIN_LIGHT_MAX_ENERGY
		light.visible = _night_intensity > 0.02
	if _star_root:
		_star_root.visible = _night_intensity > 0.05
	if _star_mat:
		_star_mat.albedo_color.a = _night_intensity


func get_night_intensity() -> float:
	return _night_intensity


func _build_underwater_lamps() -> void:
	var bezel_mat := StandardMaterial3D.new()
	bezel_mat.albedo_color = Color(0.82, 0.86, 0.90)
	bezel_mat.roughness = 0.22
	bezel_mat.metallic = 0.82

	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.76, 0.86, 0.90)
	_lamp_mat.roughness = 0.15
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(0.42, 0.95, 1.0)
	_lamp_mat.emission_energy_multiplier = 0.0

	var bezel_mesh := CylinderMesh.new()
	bezel_mesh.top_radius = 0.22
	bezel_mesh.bottom_radius = 0.24
	bezel_mesh.height = 0.05
	bezel_mesh.radial_segments = 16
	bezel_mesh.material = bezel_mat

	var lens_mesh := CylinderMesh.new()
	lens_mesh.top_radius = 0.165
	lens_mesh.bottom_radius = 0.165
	lens_mesh.height = 0.06
	lens_mesh.radial_segments = 14
	lens_mesh.material = _lamp_mat

	# Six flush underwater wall lamps along the east and west basin walls.
	for x_side in [-5.96, 5.96]:
		for z_pos in [-7.5, 0.0, 7.5]:
			var housing := Node3D.new()
			housing.position = Vector3(x_side, -1.55, z_pos)
			housing.rotation_degrees.z = 90.0 if x_side < 0.0 else -90.0
			add_child(housing)

			var bezel := MeshInstance3D.new()
			bezel.mesh = bezel_mesh
			bezel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			housing.add_child(bezel)

			var lens := MeshInstance3D.new()
			lens.mesh = lens_mesh
			lens.position.y = 0.015
			lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			housing.add_child(lens)

	# Two lightweight non-shadow aqua OmniLight3Ds illuminate the water from below.
	for light_z in [-5.8, 5.8]:
		var light := OmniLight3D.new()
		light.position = Vector3(0.0, -1.35, light_z)
		light.light_color = Color(0.28, 0.90, 1.0)
		light.omni_range = 15.5
		light.omni_attenuation = 1.25
		light.shadow_enabled = false
		light.light_energy = 0.0
		light.visible = false
		add_child(light)
		_basin_lights.append(light)


func _build_star_field() -> void:
	_star_root = Node3D.new()
	_star_root.visible = false
	add_child(_star_root)

	_star_mat = StandardMaterial3D.new()
	_star_mat.albedo_color = Color(0.95, 0.97, 1.0, 0.0)
	_star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.22
	star_mesh.height = 0.44
	star_mesh.radial_segments = 6
	star_mesh.rings = 3
	star_mesh.material = _star_mat

	var rng := RandomNumberGenerator.new()
	rng.seed = 2026110
	for _i in range(44):
		var az := rng.randf_range(0.0, TAU)
		var elev := rng.randf_range(0.22, 1.28)
		var dist := rng.randf_range(68.0, 84.0)
		var pos := Vector3(
			cos(az) * cos(elev) * dist,
			sin(elev) * dist,
			sin(az) * cos(elev) * dist
		)
		var star := MeshInstance3D.new()
		star.mesh = star_mesh
		star.position = pos
		star.scale = Vector3.ONE * rng.randf_range(0.7, 1.45)
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_star_root.add_child(star)
