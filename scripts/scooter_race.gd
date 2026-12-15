extends Node3D
## 6-checkpoint Scooter Time Trial looping around the open Beach Club & Resort
## with glowing ring gates, starter signboard, live timer, and saved personal best.

signal gate_passed(gate_num: int, total_gates: int)
signal race_finished(elapsed_seconds: float, is_new_record: bool)

const STARTER_POS := Vector3(3.35, 0.32, 24.5)
const GATE_HIT_RADIUS := 3.35
const GATES := [
	{"pos": Vector3(0.0, 0.32, 38.0), "yaw": 0.0},
	{"pos": Vector3(-20.0, 0.28, 18.0), "yaw": PI * 0.38},
	{"pos": Vector3(-19.5, 0.28, -4.0), "yaw": PI * 0.12},
	{"pos": Vector3(0.0, 0.28, -23.0), "yaw": PI * 0.5},
	{"pos": Vector3(20.0, 0.32, 4.0), "yaw": 0.0},
	{"pos": Vector3(0.0, 0.32, 25.0), "yaw": PI * 0.25},
]

var _active := false
var _gate_index := 0
var _elapsed := 0.0
var _time := 0.0
var _gate_nodes: Array[Node3D] = []
var _mat_active: StandardMaterial3D
var _mat_upcoming: StandardMaterial3D
var _starter_beacon: MeshInstance3D
var _swimmer: Node3D


func _ready() -> void:
	_init_materials()
	_build_starter_post()
	_build_gates()


func _process(delta: float) -> void:
	_time += delta
	if _starter_beacon:
		_starter_beacon.rotation.y = _time * 1.4
		_starter_beacon.position.y = 2.52 + sin(_time * 2.4) * 0.08
	if not _active:
		return
	_elapsed += delta
	if _swimmer == null or not is_instance_valid(_swimmer):
		var scene := get_tree().current_scene
		if scene:
			_swimmer = scene.get_node_or_null("Swimmer") as Node3D
	if _swimmer != null and _gate_index < _gate_nodes.size():
		var gpos: Vector3 = _gate_nodes[_gate_index].global_position
		var dist_xz := Vector2(_swimmer.global_position.x - gpos.x, _swimmer.global_position.z - gpos.z).length()
		if dist_xz <= GATE_HIT_RADIUS:
			_advance_gate()


func is_active() -> bool:
	return _active


func get_elapsed() -> float:
	return _elapsed


func get_gate_index() -> int:
	return _gate_index


func get_total_gates() -> int:
	return GATES.size()


func get_starter_anchor() -> Vector3:
	return STARTER_POS


func is_player_near_starter(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	return Vector2(swimmer.global_position.x - STARTER_POS.x, swimmer.global_position.z - STARTER_POS.z).length() <= 2.65


func start_race(swimmer: Node3D) -> void:
	_swimmer = swimmer
	_active = true
	_gate_index = 0
	_elapsed = 0.0
	_refresh_gate_visuals()


func cancel_race() -> void:
	_active = false
	_refresh_gate_visuals()


func get_current_gate_position() -> Vector3:
	if _gate_index < _gate_nodes.size():
		return _gate_nodes[_gate_index].global_position
	return STARTER_POS


func _advance_gate() -> void:
	_gate_index += 1
	if _gate_index >= _gate_nodes.size():
		_active = false
		_refresh_gate_visuals()
		var final_time := maxf(_elapsed, 0.1)
		var is_record := SaveGame.record_scooter_time(final_time)
		race_finished.emit(final_time, is_record)
	else:
		_refresh_gate_visuals()
		gate_passed.emit(_gate_index, _gate_nodes.size())


func _refresh_gate_visuals() -> void:
	for i in range(_gate_nodes.size()):
		var g := _gate_nodes[i]
		g.visible = _active and i >= _gate_index
		if g.visible:
			var ring := g.get_node_or_null("Ring") as MeshInstance3D
			if ring:
				ring.material_override = _mat_active if i == _gate_index else _mat_upcoming
				g.scale = Vector3.ONE * (1.08 if i == _gate_index else 0.92)


func _init_materials() -> void:
	_mat_active = StandardMaterial3D.new()
	_mat_active.albedo_color = Color(0.14, 0.92, 0.86, 0.82)
	_mat_active.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_active.emission_enabled = true
	_mat_active.emission = Color(0.12, 0.88, 0.82)
	_mat_active.emission_energy_multiplier = 1.15

	_mat_upcoming = StandardMaterial3D.new()
	_mat_upcoming.albedo_color = Color(1.0, 0.84, 0.28, 0.42)
	_mat_upcoming.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_upcoming.emission_enabled = true
	_mat_upcoming.emission = Color(1.0, 0.78, 0.22)
	_mat_upcoming.emission_energy_multiplier = 0.8


func _build_starter_post() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.46, 0.31, 0.20)
	wood.roughness = 0.82
	var coral := StandardMaterial3D.new()
	coral.albedo_color = Color(0.96, 0.42, 0.34)
	coral.roughness = 0.50

	var root := Node3D.new()
	root.position = STARTER_POS
	add_child(root)

	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.08
	post_mesh.bottom_radius = 0.09
	post_mesh.height = 2.2
	post_mesh.material = wood
	var post := MeshInstance3D.new()
	post.mesh = post_mesh
	post.position = Vector3(0.0, 1.1, 0.0)
	root.add_child(post)

	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.15, 0.42, 0.08)
	board_mesh.material = coral
	var board := MeshInstance3D.new()
	board.mesh = board_mesh
	board.position = Vector3(0.0, 1.95, 0.0)
	root.add_child(board)

	var label := Label3D.new()
	label.text = "RACE"
	label.font_size = 42
	label.pixel_size = 0.0055
	label.outline_size = 8
	label.position = Vector3(0.0, 1.95, -0.05)
	label.rotation_degrees.y = 180.0
	root.add_child(label)

	var label_front := Label3D.new()
	label_front.text = "RACE"
	label_front.font_size = 42
	label_front.pixel_size = 0.0055
	label_front.outline_size = 8
	label_front.position = Vector3(0.0, 1.95, 0.05)
	root.add_child(label_front)

	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.16
	ring_mesh.outer_radius = 0.24
	ring_mesh.material = _mat_active
	_starter_beacon = MeshInstance3D.new()
	_starter_beacon.mesh = ring_mesh
	_starter_beacon.position = Vector3(0.0, 2.52, 0.0)
	_starter_beacon.rotation_degrees.x = 90.0
	_starter_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(_starter_beacon)


func _build_gates() -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 1.95
	torus.outer_radius = 2.22
	torus.rings = 24
	torus.ring_segments = 12

	for i in range(GATES.size()):
		var g_cfg: Dictionary = GATES[i]
		var gate := Node3D.new()
		gate.name = "RaceGate_%d" % (i + 1)
		gate.position = g_cfg["pos"]
		gate.rotation.y = float(g_cfg["yaw"])
		gate.visible = false
		add_child(gate)

		var ring := MeshInstance3D.new()
		ring.name = "Ring"
		ring.mesh = torus
		ring.position = Vector3(0.0, 1.85, 0.0)
		ring.rotation_degrees.x = 90.0
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(ring)
		_gate_nodes.append(gate)
