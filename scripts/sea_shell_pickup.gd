extends Node3D
## Shimmering collectible sea shell scattered along Golden Beach, boardwalks,
## pool deck, and the coral seabed. Increments SaveGame shell currency on touch.

signal shell_picked_up(shell_id: StringName)

const PICKUP_RADIUS := 1.55

var shell_id: StringName = &""
var _collected := false
var _time := 0.0
var _base_y := 0.0
var _swimmer: Node3D
var _visual: Node3D


func configure(id: StringName, pos: Vector3, tint: Color) -> void:
	shell_id = id
	position = pos
	_base_y = pos.y
	_build_mesh(tint)


func _process(delta: float) -> void:
	if _collected:
		return
	_time += delta
	if _visual:
		_visual.rotation.y += delta * 1.9
		_visual.position.y = 0.16 + sin(_time * 2.6) * 0.045
	if _swimmer == null or not is_instance_valid(_swimmer):
		var scene := get_tree().current_scene
		if scene:
			_swimmer = scene.get_node_or_null("Swimmer") as Node3D
	if _swimmer != null and global_position.distance_to(_swimmer.global_position) <= PICKUP_RADIUS:
		collect()


func collect() -> void:
	if _collected:
		return
	_collected = true
	set_process(false)
	hide()
	if SaveGame.collect_shell_pickup(shell_id, 1):
		shell_picked_up.emit(shell_id)


func restore_collected() -> void:
	_collected = true
	set_process(false)
	hide()


func is_collected() -> bool:
	return _collected


func _build_mesh(tint: Color) -> void:
	_visual = Node3D.new()
	_visual.position = Vector3(0.0, 0.16, 0.0)
	add_child(_visual)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.24
	mat.metallic = 0.15
	mat.emission_enabled = true
	mat.emission = tint
	mat.emission_energy_multiplier = 0.45

	var pearl_mat := StandardMaterial3D.new()
	pearl_mat.albedo_color = Color(1.0, 0.98, 0.92)
	pearl_mat.roughness = 0.12
	pearl_mat.emission_enabled = true
	pearl_mat.emission = Color(1.0, 0.95, 0.80)
	pearl_mat.emission_energy_multiplier = 0.55

	# Scallop fan shell ribs.
	var fan := SphereMesh.new()
	fan.radius = 0.18
	fan.height = 0.14
	fan.material = mat
	var fan_inst := MeshInstance3D.new()
	fan_inst.mesh = fan
	fan_inst.scale = Vector3(1.2, 0.55, 1.0)
	fan_inst.rotation_degrees.x = 24.0
	_visual.add_child(fan_inst)

	var pearl := SphereMesh.new()
	pearl.radius = 0.055
	pearl.height = 0.11
	pearl.material = pearl_mat
	var p_inst := MeshInstance3D.new()
	p_inst.mesh = pearl
	p_inst.position = Vector3(0.0, 0.04, 0.02)
	_visual.add_child(p_inst)
