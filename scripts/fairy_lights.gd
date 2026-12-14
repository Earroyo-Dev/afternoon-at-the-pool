extends Node3D
## Warm festoon fairy lights draped along the courtyard fence that glow softly
## as the afternoon transitions into golden hour.

const LAWN_Y := 0.28
const POST_TOP_Y := LAWN_Y + 2.35
const SAG_DEPTH := 0.32
const BULB_RADIUS := 0.095
const MAX_EMISSION_ENERGY := 3.6
const MAX_OMNI_ENERGY := 0.85

var _intensity := 0.0
var _twinkle_time := 0.0
var _bulb_mat: StandardMaterial3D
var _accent_lights: Array[OmniLight3D] = []


func _ready() -> void:
	_build_lights()
	set_evening_intensity(0.0)


func _process(delta: float) -> void:
	if _intensity <= 0.005 or _bulb_mat == null:
		return
	_twinkle_time += delta
	var shimmer := 0.94 + 0.06 * sin(_twinkle_time * 2.4)
	_bulb_mat.emission_energy_multiplier = _intensity * MAX_EMISSION_ENERGY * shimmer


func set_evening_intensity(intensity: float) -> void:
	_intensity = clampf(intensity, 0.0, 1.0)
	if _bulb_mat:
		_bulb_mat.emission_energy_multiplier = _intensity * MAX_EMISSION_ENERGY
		_bulb_mat.albedo_color = Color(0.95, 0.94, 0.88).lerp(Color(1.0, 0.92, 0.72), _intensity)
	for light in _accent_lights:
		light.light_energy = _intensity * MAX_OMNI_ENERGY
		light.visible = _intensity > 0.01


func get_evening_intensity() -> float:
	return _intensity


func _build_lights() -> void:
	var half_x := 15.5
	var half_z := 21.5

	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.24, 0.26, 0.28)
	pole_mat.roughness = 0.65

	var cord_mat := StandardMaterial3D.new()
	cord_mat.albedo_color = Color(0.18, 0.18, 0.2)
	cord_mat.roughness = 0.8

	_bulb_mat = StandardMaterial3D.new()
	_bulb_mat.albedo_color = Color(0.95, 0.94, 0.88)
	_bulb_mat.roughness = 0.25
	_bulb_mat.emission_enabled = true
	_bulb_mat.emission = Color(1.0, 0.74, 0.34)
	_bulb_mat.emission_energy_multiplier = 0.0

	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.032
	pole_mesh.bottom_radius = 0.038
	pole_mesh.height = 1.25
	pole_mesh.radial_segments = 6
	pole_mesh.material = pole_mat

	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = BULB_RADIUS
	bulb_mesh.height = BULB_RADIUS * 2.0
	bulb_mesh.radial_segments = 10
	bulb_mesh.rings = 6
	bulb_mesh.material = _bulb_mat

	var cord_mesh := BoxMesh.new()
	cord_mesh.size = Vector3(1.0, 0.022, 0.022)
	cord_mesh.material = cord_mat

	# Drape festoon strands along north, west, and east courtyard fence runs.
	_add_festoon_run(Vector3(-half_x, POST_TOP_Y, -half_z), Vector3(half_x, POST_TOP_Y, -half_z), 6, pole_mesh, bulb_mesh, cord_mesh)
	_add_festoon_run(Vector3(-half_x, POST_TOP_Y, -half_z), Vector3(-half_x, POST_TOP_Y, half_z), 8, pole_mesh, bulb_mesh, cord_mesh)
	_add_festoon_run(Vector3(half_x, POST_TOP_Y, -half_z), Vector3(half_x, POST_TOP_Y, half_z), 8, pole_mesh, bulb_mesh, cord_mesh)

	# Two lightweight non-shadow warm corner glows so the courtyard warms softly at sunset.
	for corner_pos in [Vector3(-11.5, 2.9, -16.5), Vector3(11.5, 2.9, -16.5)]:
		var light := OmniLight3D.new()
		light.position = corner_pos
		light.light_color = Color(1.0, 0.74, 0.42)
		light.omni_range = 17.0
		light.omni_attenuation = 1.4
		light.shadow_enabled = false
		light.light_energy = 0.0
		light.visible = false
		add_child(light)
		_accent_lights.append(light)


func _add_festoon_run(start: Vector3, finish: Vector3, spans: int, pole_mesh: Mesh, bulb_mesh: Mesh, cord_mesh: Mesh) -> void:
	for i in range(spans + 1):
		var t := float(i) / float(spans)
		var top_pos := start.lerp(finish, t)
		var pole := MeshInstance3D.new()
		pole.mesh = pole_mesh
		pole.position = Vector3(top_pos.x, top_pos.y - 0.62, top_pos.z)
		pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pole)

	for i in range(spans):
		var a := start.lerp(finish, float(i) / float(spans))
		var b := start.lerp(finish, float(i + 1) / float(spans))
		var prev := a
		var steps := 4
		for s in range(1, steps + 1):
			var u := float(s) / float(steps)
			var p := a.lerp(b, u)
			p.y -= sin(u * PI) * SAG_DEPTH
			_add_cord_segment(prev, p, cord_mesh)
			if s < steps:
				var bulb := MeshInstance3D.new()
				bulb.mesh = bulb_mesh
				bulb.position = Vector3(p.x, p.y - 0.11, p.z)
				bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(bulb)
			prev = p


func _add_cord_segment(a: Vector3, b: Vector3, cord_mesh: Mesh) -> void:
	var seg := b - a
	var length := seg.length()
	if length < 0.001:
		return
	var inst := MeshInstance3D.new()
	inst.mesh = cord_mesh
	inst.position = (a + b) * 0.5
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dir := seg / length
	var yaw := atan2(-dir.z, dir.x)
	var pitch := asin(clampf(dir.y, -1.0, 1.0))
	inst.rotation = Vector3(0.0, yaw, pitch)
	inst.scale.x = length
	add_child(inst)
