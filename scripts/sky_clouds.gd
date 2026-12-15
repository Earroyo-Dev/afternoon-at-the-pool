extends Node3D
## Stylized low-poly summer clouds drifting gently overhead and warming from
## sunlit cream-white to golden-hour peach as treasures are returned.

const WRAP_LIMIT_X := 58.0

const DAY_ALBEDO := Color(0.99, 0.99, 1.0)
const GOLDEN_ALBEDO := Color(1.0, 0.84, 0.72)
const NIGHT_ALBEDO := Color(0.18, 0.24, 0.40)
const DAY_EMISSION := Color(0.92, 0.95, 1.0)
const GOLDEN_EMISSION := Color(1.0, 0.74, 0.56)
const NIGHT_EMISSION := Color(0.14, 0.20, 0.36)

var _cloud_mat: StandardMaterial3D
var _clouds: Array[Dictionary] = []


func _ready() -> void:
	_build_clouds()
	set_golden_progress(0.0)


func _process(delta: float) -> void:
	for entry in _clouds:
		var node: Node3D = entry["node"]
		var speed: float = float(entry["speed"])
		node.position.x += speed * delta
		if node.position.x > WRAP_LIMIT_X:
			node.position.x = -WRAP_LIMIT_X


func set_golden_progress(progress: float, night_mix: float = 0.0) -> void:
	if _cloud_mat == null:
		return
	var t := clampf(progress, 0.0, 1.0)
	var n := clampf(night_mix, 0.0, 1.0)
	var day_gold_alb := DAY_ALBEDO.lerp(GOLDEN_ALBEDO, t)
	var day_gold_em := DAY_EMISSION.lerp(GOLDEN_EMISSION, t)
	_cloud_mat.albedo_color = day_gold_alb.lerp(NIGHT_ALBEDO, n)
	_cloud_mat.emission = day_gold_em.lerp(NIGHT_EMISSION, n)
	_cloud_mat.emission_energy_multiplier = lerpf(lerpf(0.24, 0.34, t), 0.14, n)


func _build_clouds() -> void:
	_cloud_mat = StandardMaterial3D.new()
	_cloud_mat.albedo_color = DAY_ALBEDO
	_cloud_mat.roughness = 0.96
	_cloud_mat.emission_enabled = true
	_cloud_mat.emission = DAY_EMISSION
	_cloud_mat.emission_energy_multiplier = 0.24

	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 1.0
	puff_mesh.height = 1.4
	puff_mesh.radial_segments = 12
	puff_mesh.rings = 6
	puff_mesh.material = _cloud_mat

	var specs := [
		{"pos": Vector3(-30.0, 15.5, -52.0), "scale": 2.4, "speed": 0.55},
		{"pos": Vector3(-4.0, 18.0, -56.0), "scale": 2.8, "speed": 0.45},
		{"pos": Vector3(24.0, 15.0, -50.0), "scale": 2.3, "speed": 0.62},
		{"pos": Vector3(-44.0, 21.0, -18.0), "scale": 2.5, "speed": 0.50},
		{"pos": Vector3(40.0, 21.5, -16.0), "scale": 2.6, "speed": 0.48},
		{"pos": Vector3(-18.0, 22.0, 22.0), "scale": 2.3, "speed": 0.58},
		{"pos": Vector3(26.0, 20.5, 28.0), "scale": 2.6, "speed": 0.52},
	]
	var puff_offsets := [
		[Vector3(0.0, 0.35, 0.0), Vector3(1.55, 0.95, 1.15)],
		[Vector3(-1.35, 0.05, 0.15), Vector3(1.15, 0.78, 0.95)],
		[Vector3(1.3, 0.0, -0.1), Vector3(1.2, 0.82, 0.95)],
		[Vector3(0.15, 0.65, -0.2), Vector3(0.95, 0.72, 0.85)],
	]

	for spec in specs:
		var cloud := Node3D.new()
		cloud.position = spec["pos"]
		cloud.scale = Vector3.ONE * float(spec["scale"])
		add_child(cloud)
		for puff in puff_offsets:
			var inst := MeshInstance3D.new()
			inst.mesh = puff_mesh
			inst.position = puff[0]
			inst.scale = puff[1]
			inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cloud.add_child(inst)
		_clouds.append({"node": cloud, "speed": float(spec["speed"])})
