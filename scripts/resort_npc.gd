extends Node3D
## Living articulated Beach Club & Resort character outside the pool courtyard
## with subtle breathing, head look-at toward the player, returned-item prop,
## and bilingual EN/ES quest dialogue.

var quest_id: StringName = &""
var npc_label := ""
var item_name := ""
var hint_line := ""
var carrying_line := ""
var thank_line := ""
var after_line := ""
var handover_prompt := "Press E / X to hand over"
var talk_radius := 3.1

var _item_returned := false
var _met := false
var _anim_time := 0.0
var _celebrate_time := 0.0
var _look_blend := 0.0
var _model: Node3D
var _head: Node3D
var _left_shoulder: Node3D
var _right_shoulder: Node3D
var _returned_prop: Node3D
var _player_ref: Node3D


func configure(cfg: Dictionary) -> void:
	quest_id = cfg.get("id", &"")
	npc_label = String(cfg.get("npc_label", "Resort friend"))
	item_name = String(cfg.get("item_name", "Treasure"))
	hint_line = String(cfg.get("hint_line", ""))
	carrying_line = String(cfg.get("carrying_line", ""))
	thank_line = String(cfg.get("thank_line", ""))
	after_line = String(cfg.get("after_line", ""))
	handover_prompt = String(cfg.get("handover_prompt", "Press E / X to hand over"))
	talk_radius = float(cfg.get("talk_radius", 3.1))
	_build_character(
		cfg.get("skin", Color(0.84, 0.60, 0.44)),
		cfg.get("shirt", Color(0.18, 0.72, 0.74)),
		cfg.get("shorts", Color(0.94, 0.90, 0.80)),
		String(cfg.get("hat_style", "visor")),
		cfg.get("prop_color", Color(0.96, 0.78, 0.24))
	)


func _process(delta: float) -> void:
	_anim_time += delta
	if _model == null:
		return
	var breathe := sin(_anim_time * 1.9) * 1.6
	if _item_returned:
		_celebrate_time += delta
		var wave := sin(_anim_time * 5.2) * 14.0 if _celebrate_time < 2.2 else sin(_anim_time * 1.8) * 3.0
		_left_shoulder.rotation_degrees = Vector3(-42.0 + breathe, -18.0, -14.0)
		_right_shoulder.rotation_degrees = Vector3(-68.0 - wave, 20.0, 16.0)
	else:
		_left_shoulder.rotation_degrees = Vector3(-28.0 + breathe, -16.0, -12.0)
		_right_shoulder.rotation_degrees = Vector3(-32.0 - breathe, 16.0, 12.0)
	_apply_head_look_at(delta)


func is_player_engaged(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	if swimmer.has_method("is_underwater") and bool(swimmer.is_underwater()):
		return false
	var dx := swimmer.global_position.x - global_position.x
	var dz := swimmer.global_position.z - global_position.z
	return Vector2(dx, dz).length() <= talk_radius and absf(swimmer.global_position.y - global_position.y) <= 2.4


func mark_met() -> void:
	_met = true


func is_met() -> bool:
	return _met


func has_item_returned() -> bool:
	return _item_returned


func show_item_returned() -> void:
	_item_returned = true
	_met = true
	_celebrate_time = 0.0
	if _returned_prop:
		_returned_prop.visible = true


func restore_returned() -> void:
	_item_returned = true
	_met = true
	_celebrate_time = 3.0
	if _returned_prop:
		_returned_prop.visible = true


func line_for_state(state_int: int) -> String:
	match state_int:
		1:
			return carrying_line
		2:
			return after_line
		_:
			return hint_line


func _apply_head_look_at(delta: float) -> void:
	if _head == null or _model == null:
		return
	if _player_ref == null or not is_instance_valid(_player_ref):
		var scene := get_tree().current_scene
		if scene:
			_player_ref = scene.get_node_or_null("Swimmer") as Node3D
	var target_weight := 0.0
	if _player_ref != null and is_instance_valid(_player_ref):
		if global_position.distance_to(_player_ref.global_position) <= 6.8 and _player_ref.global_position.y > -0.6:
			target_weight = 1.0
	_look_blend = move_toward(_look_blend, target_weight, delta * 3.5)
	_head.rotation_degrees = Vector3.ZERO
	if _look_blend <= 0.001 or _player_ref == null or not is_instance_valid(_player_ref):
		return
	var local_target := _model.to_local(_player_ref.global_position)
	var delta_local := local_target - _head.position
	var look_yaw := clampf(rad_to_deg(atan2(delta_local.x, maxf(delta_local.z, 0.25))), -48.0, 48.0)
	var horiz := maxf(Vector2(delta_local.x, delta_local.z).length(), 0.25)
	var look_pitch := clampf(-rad_to_deg(atan2(delta_local.y, horiz)), -14.0, 22.0)
	_head.rotation_degrees.y = lerpf(0.0, look_yaw, _look_blend * 0.85)
	_head.rotation_degrees.x = lerpf(0.0, look_pitch, _look_blend * 0.70)


func _build_character(skin_col: Color, shirt_col: Color, shorts_col: Color, hat_style: String, prop_col: Color) -> void:
	var skin_mat := _make_mat(skin_col, 0.70)
	var shirt_mat := _make_mat(shirt_col, 0.56)
	var shorts_mat := _make_mat(shorts_col, 0.65)
	var hair_mat := _make_mat(Color(0.20, 0.13, 0.09) if hat_style != "captain" else Color(0.88, 0.88, 0.90), 0.68)

	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)

	var leg_mesh := CapsuleMesh.new()
	leg_mesh.radius = 0.072
	leg_mesh.height = 0.72
	leg_mesh.material = skin_mat
	for sx in [-0.10, 0.10]:
		var leg := MeshInstance3D.new()
		leg.mesh = leg_mesh
		leg.position = Vector3(sx, 0.36, 0.0)
		_model.add_child(leg)

		var short_mesh := CylinderMesh.new()
		short_mesh.top_radius = 0.085
		short_mesh.bottom_radius = 0.082
		short_mesh.height = 0.26
		short_mesh.material = shorts_mat
		var sh := MeshInstance3D.new()
		sh.mesh = short_mesh
		sh.position = Vector3(sx, 0.58, 0.0)
		_model.add_child(sh)

	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.175
	torso_mesh.height = 0.68
	torso_mesh.material = shirt_mat
	var torso := MeshInstance3D.new()
	torso.mesh = torso_mesh
	torso.position = Vector3(0.0, 0.95, 0.0)
	_model.add_child(torso)

	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0.0, 1.39, 0.02)
	_model.add_child(_head)

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.138
	head_mesh.height = 0.276
	head_mesh.material = skin_mat
	var head_inst := MeshInstance3D.new()
	head_inst.mesh = head_mesh
	_head.add_child(head_inst)

	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.144
	hair_mesh.height = 0.24
	hair_mesh.material = hair_mat
	var hair_inst := MeshInstance3D.new()
	hair_inst.mesh = hair_mesh
	hair_inst.position = Vector3(0.0, 0.035, -0.02)
	_head.add_child(hair_inst)

	if hat_style == "visor":
		var visor_mat := _make_mat(Color(0.98, 0.82, 0.24), 0.45)
		var brim := CylinderMesh.new()
		brim.top_radius = 0.17
		brim.bottom_radius = 0.17
		brim.height = 0.025
		brim.material = visor_mat
		var b := MeshInstance3D.new()
		b.mesh = brim
		b.position = Vector3(0.0, 0.06, 0.06)
		_head.add_child(b)
	elif hat_style == "sunhat":
		var straw_mat := _make_mat(Color(0.92, 0.80, 0.52), 0.78)
		var brim := CylinderMesh.new()
		brim.top_radius = 0.28
		brim.bottom_radius = 0.28
		brim.height = 0.024
		brim.material = straw_mat
		var b := MeshInstance3D.new()
		b.mesh = brim
		b.position = Vector3(0.0, 0.08, 0.0)
		_head.add_child(b)
		var crown := CylinderMesh.new()
		crown.top_radius = 0.13
		crown.bottom_radius = 0.15
		crown.height = 0.10
		crown.material = straw_mat
		var c := MeshInstance3D.new()
		c.mesh = crown
		c.position = Vector3(0.0, 0.13, 0.0)
		_head.add_child(c)
	elif hat_style == "captain":
		var cap_mat := _make_mat(Color(0.12, 0.24, 0.48), 0.50)
		var crown := CylinderMesh.new()
		crown.top_radius = 0.155
		crown.bottom_radius = 0.145
		crown.height = 0.09
		crown.material = cap_mat
		var c := MeshInstance3D.new()
		c.mesh = crown
		c.position = Vector3(0.0, 0.11, 0.0)
		_head.add_child(c)
		var beard := SphereMesh.new()
		beard.radius = 0.095
		beard.height = 0.16
		beard.material = hair_mat
		var bd := MeshInstance3D.new()
		bd.mesh = beard
		bd.position = Vector3(0.0, -0.07, 0.075)
		_head.add_child(bd)

	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.054
	arm_mesh.height = 0.54
	arm_mesh.material = skin_mat

	_left_shoulder = Node3D.new()
	_left_shoulder.position = Vector3(0.21, 1.17, 0.02)
	_model.add_child(_left_shoulder)
	var la := MeshInstance3D.new()
	la.mesh = arm_mesh
	la.position = Vector3(0.0, -0.22, 0.0)
	_left_shoulder.add_child(la)

	_right_shoulder = Node3D.new()
	_right_shoulder.position = Vector3(-0.21, 1.17, 0.02)
	_model.add_child(_right_shoulder)
	var ra := MeshInstance3D.new()
	ra.mesh = arm_mesh
	ra.position = Vector3(0.0, -0.22, 0.0)
	_right_shoulder.add_child(ra)

	_returned_prop = Node3D.new()
	_returned_prop.position = Vector3(0.0, -0.44, 0.08)
	_returned_prop.visible = false
	_right_shoulder.add_child(_returned_prop)
	var p_mat := _make_mat(prop_col, 0.28)
	p_mat.emission_enabled = true
	p_mat.emission = prop_col
	p_mat.emission_energy_multiplier = 0.25
	var p_mesh := SphereMesh.new()
	p_mesh.radius = 0.085
	p_mesh.height = 0.17
	p_mesh.material = p_mat
	var p_inst := MeshInstance3D.new()
	p_inst.mesh = p_mesh
	_returned_prop.add_child(p_inst)


func _make_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat
