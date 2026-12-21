extends Node3D
## Multi-stage buildable shoreline sandcastle spot!
## Displays a colorful beach bucket & spade marker and upgrades through 3
## sculpted 3D stages (1: Sand Keep -> 2: Four-Tower Fortress -> 3: Grand Royal Castle).

@export var spot_id: StringName = &"west"
@export var pail_color := Color(0.96, 0.38, 0.32)

const MAX_STAGE := 3

var _stage := 0
var _stage_1_group: Node3D
var _stage_2_group: Node3D
var _stage_3_group: Node3D


func _ready() -> void:
	_build_pail_and_stages()
	SaveGame.changed.connect(_sync_from_save)
	_sync_from_save()


func _sync_from_save() -> void:
	var saved := SaveGame.get_sandcastle_stage(spot_id)
	if saved != _stage:
		set_stage(saved)


func get_stage() -> int:
	return _stage


func is_complete() -> bool:
	return _stage >= MAX_STAGE


func is_player_near(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	return Vector2(swimmer.global_position.x - global_position.x, swimmer.global_position.z - global_position.z).length() <= 2.15


func advance_stage() -> int:
	if _stage >= MAX_STAGE:
		return _stage
	set_stage(_stage + 1)
	SaveGame.set_sandcastle_stage(spot_id, _stage)
	return _stage


func set_stage(stage: int) -> void:
	_stage = clampi(stage, 0, MAX_STAGE)
	if _stage_1_group:
		_stage_1_group.visible = _stage >= 1
	if _stage_2_group:
		_stage_2_group.visible = _stage >= 2
	if _stage_3_group:
		_stage_3_group.visible = _stage >= 3


func _build_pail_and_stages() -> void:
	var mat_sand := _make_mat(Color(0.92, 0.80, 0.54), 0.94)
	var mat_sand_wet := _make_mat(Color(0.84, 0.70, 0.44), 0.90)
	var mat_pail := _make_mat(pail_color, 0.38)
	var mat_spade := _make_mat(Color(0.18, 0.80, 0.86), 0.40)
	var mat_door := _make_mat(Color(0.28, 0.20, 0.14), 0.88)
	var mat_flag := _make_mat(Color(0.98, 0.36, 0.34), 0.48)
	var mat_pole := _make_mat(Color(0.96, 0.96, 0.94), 0.45)

	# Smooth sculpted sand foundation disc + bright beach pail & spade beside it!
	_add_cyl(self, Vector3(0.0, 0.03, 0.0), 0.95, 1.12, 0.06, mat_sand)
	var pail := _add_cyl(self, Vector3(0.96, 0.14, 0.52), 0.15, 0.115, 0.28, mat_pail)
	pail.rotation_degrees.z = -8.0
	var spade_shaft := _add_box(self, Vector3(1.14, 0.18, 0.46), Vector3(0.03, 0.34, 0.03), mat_spade)
	spade_shaft.rotation_degrees.z = -24.0
	_add_box(self, Vector3(1.20, 0.05, 0.46), Vector3(0.11, 0.12, 0.025), mat_spade)

	# Stage 1: Central sculpted sand keep mound & crenellated drum tower.
	_stage_1_group = Node3D.new()
	add_child(_stage_1_group)
	_add_cyl(_stage_1_group, Vector3(0.0, 0.18, 0.0), 0.52, 0.66, 0.32, mat_sand_wet)
	_add_cyl(_stage_1_group, Vector3(0.0, 0.42, 0.0), 0.32, 0.38, 0.28, mat_sand)

	# Stage 2: Four corner bastion towers + connecting curtain walls!
	_stage_2_group = Node3D.new()
	add_child(_stage_2_group)
	var corners := [
		Vector3(-0.58, 0.0, -0.58),
		Vector3(0.58, 0.0, -0.58),
		Vector3(-0.58, 0.0, 0.58),
		Vector3(0.58, 0.0, 0.58),
	]
	for c in corners:
		_add_cyl(_stage_2_group, c + Vector3(0.0, 0.26, 0.0), 0.19, 0.23, 0.52, mat_sand_wet)
		_add_cyl(_stage_2_group, c + Vector3(0.0, 0.55, 0.0), 0.22, 0.20, 0.08, mat_sand)
	_add_box(_stage_2_group, Vector3(0.0, 0.20, -0.58), Vector3(1.04, 0.38, 0.16), mat_sand)
	_add_box(_stage_2_group, Vector3(0.0, 0.20, 0.58), Vector3(1.04, 0.38, 0.16), mat_sand)
	_add_box(_stage_2_group, Vector3(-0.58, 0.20, 0.0), Vector3(0.16, 0.38, 1.04), mat_sand)
	_add_box(_stage_2_group, Vector3(0.58, 0.20, 0.0), Vector3(0.16, 0.38, 1.04), mat_sand)

	# Stage 3: Grand Royal Spire, carved arched gate, shell turrets & fluttering coral pennant flag!
	_stage_3_group = Node3D.new()
	add_child(_stage_3_group)
	_add_cyl(_stage_3_group, Vector3(0.0, 0.72, 0.0), 0.20, 0.26, 0.36, mat_sand_wet)
	_add_cyl(_stage_3_group, Vector3(0.0, 1.02, 0.0), 0.02, 0.24, 0.28, mat_pail)
	for c in corners:
		_add_cyl(_stage_3_group, c + Vector3(0.0, 0.69, 0.0), 0.02, 0.21, 0.22, mat_spade)
	_add_box(_stage_3_group, Vector3(0.0, 0.16, 0.66), Vector3(0.22, 0.28, 0.05), mat_door)
	_add_cyl(_stage_3_group, Vector3(0.0, 1.28, 0.0), 0.015, 0.015, 0.34, mat_pole)
	_add_box(_stage_3_group, Vector3(0.13, 1.38, 0.0), Vector3(0.24, 0.13, 0.02), mat_flag)


func _make_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m


func _add_cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	cm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	parent.add_child(mi)
	return mi
