extends Node3D
## Spatial 3D shoreline ocean surf audio, occasional distant coastal gull calls,
## and six articulated 3D seagulls soaring smoothly over the Sunset Pier & Ocean.

const SEAGULL_COUNT := 6
const SHORE_Z := 52.0

var _time := 0.0
var _night_intensity := 0.0
var _gull_call_timer := 7.5
var _surf_player: AudioStreamPlayer3D
var _gull_player: AudioStreamPlayer3D
var _gulls: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 2026
	_build_seagulls()
	_build_spatial_audio()
	var ambience := get_node_or_null("../../../PoolAmbience")
	if ambience and ambience.has_signal("preparing_to_quit"):
		ambience.preparing_to_quit.connect(stop_cues)


func _process(delta: float) -> void:
	_time += delta
	_animate_seagulls(delta)
	_update_shoreline_emitter(delta)


func set_night_intensity(intensity: float) -> void:
	_night_intensity = clampf(intensity, 0.0, 1.0)
	var gulls_awake := _night_intensity < 0.82
	for g in _gulls:
		var node: Node3D = g["node"]
		node.visible = gulls_awake


func stop_cues() -> void:
	set_process(false)
	if _surf_player:
		_surf_player.stop()
	if _gull_player:
		_gull_player.stop()


func get_seagull_count() -> int:
	return _gulls.size()


func is_ocean_surf_playing() -> bool:
	return _surf_player != null and _surf_player.playing


func _update_shoreline_emitter(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam and _surf_player:
		# Track camera X along the 96 m beach shoreline so surf sounds broad and natural everywhere on the coast!
		_surf_player.global_position = Vector3(clampf(cam.global_position.x, -48.0, 48.0), 0.45, SHORE_Z)

	if _night_intensity < 0.75 and _gull_player and not _gulls.is_empty():
		_gull_call_timer -= delta
		if _gull_call_timer <= 0.0:
			_gull_call_timer = _rng.randf_range(11.0, 17.5)
			var pick: Dictionary = _gulls[_rng.randi_range(0, _gulls.size() - 1)]
			var gnode: Node3D = pick["node"]
			_gull_player.global_position = gnode.global_position
			_gull_player.pitch_scale = _rng.randf_range(0.92, 1.10)
			_gull_player.play()


func _animate_seagulls(_delta: float) -> void:
	for i in range(_gulls.size()):
		var g: Dictionary = _gulls[i]
		var node: Node3D = g["node"]
		if not node.visible:
			continue
		var center: Vector3 = g["center"]
		var rx: float = float(g["rx"])
		var rz: float = float(g["rz"])
		var speed: float = float(g["speed"])
		var phase: float = float(g["phase"])
		var dir_sign: float = float(g["dir"])
		var angle := (_time * speed + phase) * dir_sign

		var px := center.x + cos(angle) * rx
		var pz := center.z + sin(angle) * rz
		var py := center.y + sin(_time * 0.7 + phase) * 0.55
		var vx := -sin(angle) * rx * dir_sign
		var vz := cos(angle) * rz * dir_sign
		node.position = Vector3(px, py, pz)
		node.rotation.y = atan2(-vx, -vz)
		node.rotation.z = clampf(dir_sign * 0.22, -0.25, 0.25)

		# Alternate 2.2s gentle wing beats with 2.8s outstretched thermal gliding.
		var cycle := fmod(_time + phase * 1.7, 5.0)
		var flap_amp := 26.0 if cycle < 2.2 else 3.5
		var flap_freq := 7.2 if cycle < 2.2 else 1.4
		var flap := sin(_time * flap_freq + phase) * flap_amp
		var lw: Node3D = g["left_wing"]
		var rw: Node3D = g["right_wing"]
		lw.rotation_degrees.z = flap + 6.0
		rw.rotation_degrees.z = -flap - 6.0


func _build_spatial_audio() -> void:
	var wave_stream := load("res://assets/audio/ocean_waves.wav") as AudioStreamWAV
	if wave_stream:
		wave_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wave_stream.loop_begin = 0
		wave_stream.loop_end = int(wave_stream.get_length() * wave_stream.mix_rate)

	_surf_player = AudioStreamPlayer3D.new()
	_surf_player.name = "OceanSurf3D"
	_surf_player.stream = wave_stream
	_surf_player.position = Vector3(0.0, 0.45, SHORE_Z)
	_surf_player.volume_db = -5.5
	_surf_player.unit_size = 14.0
	_surf_player.max_distance = 62.0
	_surf_player.bus = &"Ambience"
	add_child(_surf_player)
	_surf_player.tree_exiting.connect(_surf_player.stop)
	_surf_player.play()

	_gull_player = AudioStreamPlayer3D.new()
	_gull_player.name = "SeagullCall3D"
	_gull_player.stream = load("res://assets/audio/seagull_call.wav")
	_gull_player.position = Vector3(0.0, 9.5, 60.0)
	_gull_player.volume_db = -10.5
	_gull_player.unit_size = 12.0
	_gull_player.max_distance = 65.0
	_gull_player.bus = &"Ambience"
	add_child(_gull_player)
	_gull_player.tree_exiting.connect(_gull_player.stop)


func _build_seagulls() -> void:
	var white_mat := StandardMaterial3D.new()
	white_mat.albedo_color = Color(0.97, 0.98, 0.99)
	white_mat.roughness = 0.55
	var grey_mat := StandardMaterial3D.new()
	grey_mat.albedo_color = Color(0.56, 0.62, 0.68)
	grey_mat.roughness = 0.60
	var beak_mat := StandardMaterial3D.new()
	beak_mat.albedo_color = Color(0.98, 0.74, 0.16)
	beak_mat.roughness = 0.40

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.085
	body_mesh.height = 0.46
	body_mesh.material = white_mat

	var inner_wing_mesh := BoxMesh.new()
	inner_wing_mesh.size = Vector3(0.46, 0.025, 0.16)
	inner_wing_mesh.material = white_mat

	var tip_wing_mesh := BoxMesh.new()
	tip_wing_mesh.size = Vector3(0.28, 0.022, 0.12)
	tip_wing_mesh.material = grey_mat

	var beak_mesh := CylinderMesh.new()
	beak_mesh.top_radius = 0.006
	beak_mesh.bottom_radius = 0.025
	beak_mesh.height = 0.11
	beak_mesh.material = beak_mat

	var orbits := [
		{"center": Vector3(0.0, 9.2, 60.0), "rx": 13.5, "rz": 9.5, "speed": 0.34, "phase": 0.0, "dir": 1.0},
		{"center": Vector3(-8.0, 10.6, 56.0), "rx": 16.0, "rz": 11.0, "speed": 0.28, "phase": 1.4, "dir": -1.0},
		{"center": Vector3(9.5, 8.6, 63.0), "rx": 12.0, "rz": 8.5, "speed": 0.38, "phase": 2.7, "dir": 1.0},
		{"center": Vector3(2.0, 11.8, 68.0), "rx": 18.0, "rz": 10.5, "speed": 0.25, "phase": 4.0, "dir": -1.0},
		{"center": Vector3(-16.0, 9.5, 51.0), "rx": 11.5, "rz": 7.5, "speed": 0.36, "phase": 5.1, "dir": 1.0},
		{"center": Vector3(17.0, 10.2, 53.0), "rx": 13.0, "rz": 8.0, "speed": 0.31, "phase": 0.9, "dir": -1.0},
	]

	for idx in range(SEAGULL_COUNT):
		var cfg: Dictionary = orbits[idx]
		var bird := Node3D.new()
		bird.name = "Seagull_%d" % (idx + 1)
		add_child(bird)

		var body := MeshInstance3D.new()
		body.mesh = body_mesh
		body.rotation_degrees.x = 90.0
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bird.add_child(body)

		var beak := MeshInstance3D.new()
		beak.mesh = beak_mesh
		beak.position = Vector3(0.0, 0.01, -0.26)
		beak.rotation_degrees.x = -90.0
		beak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bird.add_child(beak)

		var lw := Node3D.new()
		lw.position = Vector3(-0.06, 0.02, -0.04)
		bird.add_child(lw)
		var l_in := MeshInstance3D.new()
		l_in.mesh = inner_wing_mesh
		l_in.position = Vector3(-0.22, 0.0, 0.0)
		l_in.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lw.add_child(l_in)
		var l_tip := MeshInstance3D.new()
		l_tip.mesh = tip_wing_mesh
		l_tip.position = Vector3(-0.56, 0.0, 0.03)
		l_tip.rotation_degrees.y = 14.0
		l_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lw.add_child(l_tip)

		var rw := Node3D.new()
		rw.position = Vector3(0.06, 0.02, -0.04)
		bird.add_child(rw)
		var r_in := MeshInstance3D.new()
		r_in.mesh = inner_wing_mesh
		r_in.position = Vector3(0.22, 0.0, 0.0)
		r_in.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rw.add_child(r_in)
		var r_tip := MeshInstance3D.new()
		r_tip.mesh = tip_wing_mesh
		r_tip.position = Vector3(0.56, 0.0, 0.03)
		r_tip.rotation_degrees.y = -14.0
		r_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rw.add_child(r_tip)

		_gulls.append({
			"node": bird,
			"left_wing": lw,
			"right_wing": rw,
			"center": cfg["center"],
			"rx": cfg["rx"],
			"rz": cfg["rz"],
			"speed": cfg["speed"],
			"phase": cfg["phase"],
			"dir": cfg["dir"],
		})
