extends Node3D
## Procedural glinting resort or ocean quest treasure (Carved Coconut Cup,
## Pearl Anklet, Lucky Brass Compass) with spatial twinkle cue and Glint Assist.

var quest_id: StringName = &""
var item_name := ""
var description := ""
var pickup_radius := 2.35

var _collected := false
var _energy_multiplier := 1.0
var _glint: MeshInstance3D
var _light: OmniLight3D
var _glint_audio: AudioStreamPlayer3D


func configure(cfg: Dictionary) -> void:
	quest_id = cfg.get("id", &"")
	item_name = String(cfg.get("item_name", "Treasure"))
	description = String(cfg.get("description", ""))
	var style := String(cfg.get("style", "coconut"))
	_build_visuals(style)


func _ready() -> void:
	GameSettings.changed.connect(_on_settings_changed)
	apply_glint_assist(GameSettings.glint_assist)


func _process(_delta: float) -> void:
	if _collected or _light == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var twinkle := 0.25 + 0.75 * pow(0.5 + 0.5 * sin(t * 2.7), 3.0)
	_light.light_energy = (0.45 + 1.5 * twinkle) * _energy_multiplier


func is_collected() -> bool:
	return _collected


func is_player_near(swimmer: Node3D) -> bool:
	if _collected or swimmer == null:
		return false
	return global_position.distance_to(swimmer.global_position) <= pickup_radius


func stop_cues() -> void:
	if _glint_audio:
		_glint_audio.stop()


func collect() -> void:
	if _collected:
		return
	_collected = true
	set_process(false)
	if _light:
		_light.light_energy = 0.0
	if _glint_audio:
		_glint_audio.stop()
	hide()


func restore_collected() -> void:
	collect()


func apply_glint_assist(enabled: bool) -> void:
	_energy_multiplier = 1.45 if enabled else 1.0
	if _glint:
		_glint.scale = Vector3.ONE * (1.75 if enabled else 1.0)
	if _light:
		_light.omni_range = 3.8 if enabled else 2.2
	if _glint_audio:
		_glint_audio.max_distance = 18.0 if enabled else 10.0


func _on_settings_changed() -> void:
	apply_glint_assist(GameSettings.glint_assist)


func _build_visuals(style: String) -> void:
	var model := Node3D.new()
	model.name = "Model"
	add_child(model)

	if style == "coconut":
		var shell_mat := _make_mat(Color(0.46, 0.28, 0.16), 0.72, Color(0.25, 0.15, 0.08))
		var rim_mat := _make_mat(Color(0.98, 0.94, 0.84), 0.45, Color(0.4, 0.36, 0.25))
		var umbrella_mat := _make_mat(Color(0.98, 0.42, 0.34), 0.40, Color(0.98, 0.42, 0.34))
		var cup := SphereMesh.new()
		cup.radius = 0.16
		cup.height = 0.28
		cup.material = shell_mat
		var c_inst := MeshInstance3D.new()
		c_inst.mesh = cup
		c_inst.position = Vector3(0.0, 0.14, 0.0)
		model.add_child(c_inst)

		var rim := TorusMesh.new()
		rim.inner_radius = 0.09
		rim.outer_radius = 0.13
		rim.material = rim_mat
		var r_inst := MeshInstance3D.new()
		r_inst.mesh = rim
		r_inst.position = Vector3(0.0, 0.24, 0.0)
		model.add_child(r_inst)

		var umb := CylinderMesh.new()
		umb.top_radius = 0.02
		umb.bottom_radius = 0.14
		umb.height = 0.09
		umb.material = umbrella_mat
		var u_inst := MeshInstance3D.new()
		u_inst.mesh = umb
		u_inst.position = Vector3(0.06, 0.34, 0.0)
		u_inst.rotation_degrees.z = -18.0
		model.add_child(u_inst)
	elif style == "anklet":
		var pearl_mat := _make_mat(Color(0.98, 0.96, 0.94), 0.16, Color(0.85, 0.92, 1.0))
		var aqua_mat := _make_mat(Color(0.22, 0.88, 0.90), 0.20, Color(0.22, 0.88, 0.90))
		var band := TorusMesh.new()
		band.inner_radius = 0.16
		band.outer_radius = 0.20
		band.material = aqua_mat
		var b_inst := MeshInstance3D.new()
		b_inst.mesh = band
		b_inst.position = Vector3(0.0, 0.05, 0.0)
		model.add_child(b_inst)
		for i in range(6):
			var a := float(i) * TAU / 6.0
			var p := SphereMesh.new()
			p.radius = 0.045
			p.height = 0.09
			p.material = pearl_mat
			var pi := MeshInstance3D.new()
			pi.mesh = p
			pi.position = Vector3(cos(a) * 0.18, 0.06, sin(a) * 0.18)
			model.add_child(pi)
	else:
		var brass_mat := _make_mat(Color(0.95, 0.76, 0.22), 0.22, Color(0.95, 0.72, 0.18), 0.85)
		var dial_mat := _make_mat(Color(0.96, 0.98, 1.0), 0.30, Color(0.5, 0.7, 0.9))
		var needle_mat := _make_mat(Color(0.94, 0.22, 0.20), 0.35, Color(0.94, 0.22, 0.20))
		var body := CylinderMesh.new()
		body.top_radius = 0.19
		body.bottom_radius = 0.19
		body.height = 0.07
		body.material = brass_mat
		var bi := MeshInstance3D.new()
		bi.mesh = body
		bi.position = Vector3(0.0, 0.05, 0.0)
		model.add_child(bi)

		var dial := CylinderMesh.new()
		dial.top_radius = 0.15
		dial.bottom_radius = 0.15
		dial.height = 0.075
		dial.material = dial_mat
		var di := MeshInstance3D.new()
		di.mesh = dial
		di.position = Vector3(0.0, 0.055, 0.0)
		model.add_child(di)

		var needle := BoxMesh.new()
		needle.size = Vector3(0.04, 0.02, 0.22)
		needle.material = needle_mat
		var ni := MeshInstance3D.new()
		ni.mesh = needle
		ni.position = Vector3(0.0, 0.095, 0.0)
		ni.rotation_degrees.y = 28.0
		model.add_child(ni)

	var glint_mat := ShaderMaterial.new()
	glint_mat.render_priority = 1
	glint_mat.shader = load("res://shaders/glint.gdshader")
	var quad := QuadMesh.new()
	quad.size = Vector2(1.25, 1.25)
	quad.material = glint_mat
	_glint = MeshInstance3D.new()
	_glint.name = "Glint"
	_glint.mesh = quad
	_glint.position = Vector3(0.0, 0.34, 0.0)
	_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_glint)

	_light = OmniLight3D.new()
	_light.name = "GlintLight"
	_light.position = Vector3(0.0, 0.42, 0.0)
	_light.light_color = Color(1.0, 0.90, 0.60)
	_light.omni_range = 2.2
	_light.shadow_enabled = false
	add_child(_light)

	_glint_audio = AudioStreamPlayer3D.new()
	_glint_audio.name = "GlintAudio"
	_glint_audio.position = Vector3(0.0, 0.35, 0.0)
	_glint_audio.stream = load("res://assets/audio/glint_twinkle.wav")
	_glint_audio.volume_db = -14.0
	_glint_audio.unit_size = 2.5
	_glint_audio.max_distance = 10.0
	_glint_audio.bus = &"Effects"
	add_child(_glint_audio)
	_glint_audio.tree_exiting.connect(_glint_audio.stop)
	_glint_audio.play()


func _make_mat(color: Color, roughness: float, emit_col: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	mat.emission_enabled = true
	mat.emission = emit_col
	mat.emission_energy_multiplier = 0.32
	return mat
