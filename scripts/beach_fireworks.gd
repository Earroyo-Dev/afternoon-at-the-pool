extends Node3D
## Interactive Beach Fireworks Launcher beside Sunset Pier!
## Fires a staggered 5-rocket tropical fireworks display soaring out over the
## Turquoise Ocean and bursting into glowing multicolored radial star-shells.

signal rocket_burst

const BEACH_Y := 0.295
const CRATE_POS := Vector3(4.2, BEACH_Y, 49.2)
const PALETTE := [
	Color(1.00, 0.30, 0.36),
	Color(0.18, 0.96, 0.98),
	Color(1.00, 0.86, 0.22),
	Color(0.96, 0.32, 0.98),
	Color(0.32, 1.00, 0.56),
]

var _launched_once := false
var _show_timer := 0.0
var _pending_rockets: Array[Dictionary] = []
var _active_rockets: Array[Dictionary] = []
var _active_bursts: Array[Dictionary] = []


func _ready() -> void:
	position = CRATE_POS
	_build_mortar_crate()


func get_launcher_anchor() -> Vector3:
	return CRATE_POS


func is_player_near(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	return Vector2(swimmer.global_position.x - CRATE_POS.x, swimmer.global_position.z - CRATE_POS.z).length() <= 2.35


func is_show_active() -> bool:
	return not _pending_rockets.is_empty() or not _active_rockets.is_empty() or not _active_bursts.is_empty()


func mark_launched() -> bool:
	var first := not _launched_once
	_launched_once = true
	return first


func trigger_show() -> void:
	_show_timer = 0.0
	var targets := [
		Vector3(4.0, 15.5, 68.0),
		Vector3(-4.5, 18.0, 72.0),
		Vector3(12.0, 17.0, 71.0),
		Vector3(0.5, 20.5, 76.0),
		Vector3(8.5, 16.5, 67.0),
	]
	for i in range(targets.size()):
		_pending_rockets.append({
			"delay": float(i) * 0.42,
			"target": targets[i],
			"color": PALETTE[i % PALETTE.size()],
		})


func _process(delta: float) -> void:
	if not _pending_rockets.is_empty():
		_show_timer += delta
		var remaining: Array[Dictionary] = []
		for item in _pending_rockets:
			if _show_timer >= float(item["delay"]):
				_spawn_rocket(item["target"], item["color"])
			else:
				remaining.append(item)
		_pending_rockets = remaining

	var next_rockets: Array[Dictionary] = []
	for r in _active_rockets:
		r["t"] = float(r["t"]) + delta / float(r["dur"])
		var t := clampf(float(r["t"]), 0.0, 1.0)
		var start_p: Vector3 = r["start"]
		var end_p: Vector3 = r["end"]
		var pos := start_p.lerp(end_p, 1.0 - pow(1.0 - t, 1.8))
		var mesh_node: Node3D = r["node"]
		mesh_node.global_position = pos
		if t >= 1.0:
			mesh_node.queue_free()
			_spawn_burst(end_p, r["color"])
		else:
			next_rockets.append(r)
	_active_rockets = next_rockets

	var next_bursts: Array[Dictionary] = []
	for b in _active_bursts:
		b["age"] = float(b["age"]) + delta
		var age := float(b["age"])
		var light: OmniLight3D = b["light"]
		if light and is_instance_valid(light):
			light.light_energy = maxf(0.0, (1.0 - age / 0.85) * 4.5)
		if age >= 2.5:
			var root: Node3D = b["root"]
			if root and is_instance_valid(root):
				root.queue_free()
		else:
			next_bursts.append(b)
	_active_bursts = next_bursts


func _spawn_rocket(world_target: Vector3, col: Color) -> void:
	var rocket := Node3D.new()
	add_child(rocket)
	rocket.global_position = CRATE_POS + Vector3(0.0, 0.72, 0.0)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.95, 0.65)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	sm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rocket.add_child(mi)

	var trail := CPUParticles3D.new()
	trail.amount = 18
	trail.lifetime = 0.45
	trail.direction = Vector3(0.0, -1.0, 0.0)
	trail.spread = 14.0
	trail.gravity = Vector3(0.0, -2.0, 0.0)
	trail.initial_velocity_min = 1.2
	trail.initial_velocity_max = 2.6
	var tsm := SphereMesh.new()
	tsm.radius = 0.07
	tsm.height = 0.14
	tsm.material = mat
	trail.mesh = tsm
	trail.emitting = true
	rocket.add_child(trail)

	_active_rockets.append({
		"node": rocket,
		"start": CRATE_POS + Vector3(0.0, 0.72, 0.0),
		"end": world_target,
		"t": 0.0,
		"dur": 0.72,
		"color": col,
	})


func _spawn_burst(world_pos: Vector3, col: Color) -> void:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos

	var spark_mat := StandardMaterial3D.new()
	spark_mat.albedo_color = col
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.22
	spark_mesh.height = 0.44
	spark_mesh.material = spark_mat

	var burst := CPUParticles3D.new()
	burst.amount = 64
	burst.lifetime = 1.85
	burst.one_shot = true
	burst.explosiveness = 0.96
	burst.direction = Vector3(0.0, 1.0, 0.0)
	burst.spread = 180.0
	burst.gravity = Vector3(0.0, -3.2, 0.0)
	burst.initial_velocity_min = 5.5
	burst.initial_velocity_max = 11.2
	burst.damping_min = 2.4
	burst.damping_max = 3.2
	burst.scale_amount_min = 0.7
	burst.scale_amount_max = 1.35
	burst.mesh = spark_mesh
	burst.emitting = true
	root.add_child(burst)

	# Secondary inner golden sparkle ring!
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(1.0, 0.94, 0.56)
	gold_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var gold_mesh := SphereMesh.new()
	gold_mesh.radius = 0.14
	gold_mesh.height = 0.28
	gold_mesh.material = gold_mat
	var inner := CPUParticles3D.new()
	inner.amount = 28
	inner.lifetime = 1.35
	inner.one_shot = true
	inner.explosiveness = 0.98
	inner.spread = 180.0
	inner.gravity = Vector3(0.0, -2.6, 0.0)
	inner.initial_velocity_min = 2.4
	inner.initial_velocity_max = 5.2
	inner.mesh = gold_mesh
	inner.emitting = true
	root.add_child(inner)

	var flash := OmniLight3D.new()
	flash.light_color = col
	flash.light_energy = 4.5
	flash.omni_range = 44.0
	flash.shadow_enabled = false
	root.add_child(flash)

	_active_bursts.append({
		"root": root,
		"light": flash,
		"age": 0.0,
	})
	rocket_burst.emit()


func _build_mortar_crate() -> void:
	var mat_red := _make_mat(Color(0.88, 0.20, 0.22), 0.55)
	var mat_gold := _make_mat(Color(1.0, 0.82, 0.24), 0.30, 0.65)
	var mat_brass := _make_mat(Color(0.84, 0.66, 0.26), 0.28, 0.75)

	var body := StaticBody3D.new()
	body.position = Vector3(0.0, 0.30, 0.0)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.95, 0.60, 0.65)
	col.shape = shape
	body.add_child(col)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.95, 0.60, 0.65)
	bm.material = mat_red
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	body.add_child(mi)
	add_child(body)

	# Gold trim band & 5 angled brass launch tubes.
	var trim := BoxMesh.new()
	trim.size = Vector3(0.99, 0.10, 0.69)
	trim.material = mat_gold
	var ti := MeshInstance3D.new()
	ti.mesh = trim
	ti.position = Vector3(0.0, 0.44, 0.0)
	add_child(ti)

	for i in range(5):
		var tx := -0.32 + float(i) * 0.16
		var tube := CylinderMesh.new()
		tube.top_radius = 0.048
		tube.bottom_radius = 0.052
		tube.height = 0.46
		tube.material = mat_brass
		var tmi := MeshInstance3D.new()
		tmi.mesh = tube
		tmi.position = Vector3(tx, 0.68, 0.0)
		tmi.rotation_degrees = Vector3(12.0, 0.0, (float(i) - 2.0) * -6.0)
		add_child(tmi)

	var lbl := Label3D.new()
	lbl.text = "FIREWORKS"
	lbl.position = Vector3(0.0, 0.30, -0.35)
	lbl.rotation_degrees.y = 180.0
	lbl.font_size = 34
	lbl.pixel_size = 0.0055
	lbl.modulate = Color(1.0, 0.92, 0.40)
	lbl.outline_size = 6
	add_child(lbl)


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m
