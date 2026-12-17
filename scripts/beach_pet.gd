extends Node3D
## Coralito the Loyal Hermit-Crab Beach Pet!
## Unlocked & equipped at the Surf & Shell Kiosk. Trots happily beside the
## player on dry land and perches on the front deck/nose of the player's
## Scooter, Stand-Up Paddleboard, Flamingo Float, or Jet Ski!

const STAND_CENTER_OFFSET := 1.08

var _swimmer: Node3D
var _time := 0.0
var _scuttle_phase := 0.0
var _riding_vehicle := false
var _claws: Array[Node3D] = []
var _legs: Array[Node3D] = []


func _ready() -> void:
	_build_crab_mesh()
	SaveGame.changed.connect(_refresh_visibility)
	_refresh_visibility()


func set_swimmer(swimmer: Node3D) -> void:
	_swimmer = swimmer
	if _swimmer:
		global_position = _swimmer.global_position + Vector3(0.85, -STAND_CENTER_OFFSET, 0.45)


func is_riding_with_player() -> bool:
	return visible and _riding_vehicle


func _refresh_visibility() -> void:
	visible = SaveGame.is_pet_equipped()


func _process(delta: float) -> void:
	if not visible or _swimmer == null or not is_instance_valid(_swimmer):
		return
	_time += delta

	# 1. Perch proudly on the front nose/deck when riding any vehicle or watercraft!
	if _swimmer.has_method("get_pet_vehicle_perch"):
		var perch: Dictionary = _swimmer.get_pet_vehicle_perch()
		if bool(perch.get("active", false)):
			_riding_vehicle = true
			global_position = perch["position"]
			rotation.y = float(perch["yaw"])
			rotation.x = 0.0
			rotation.z = sin(_time * 4.2) * 0.06
			_animate_claws(1.0, 0.0)
			return

	_riding_vehicle = false

	# 2. Follow smoothly across dry land (deck, resort lawn, golden beach, pier, Lighthouse Island).
	var on_land := false
	if _swimmer.has_method("is_walking_on_deck") and bool(_swimmer.is_walking_on_deck()):
		on_land = true
	elif _swimmer.has_method("is_resting_on_lounger") and bool(_swimmer.is_resting_on_lounger()):
		on_land = true
	elif _swimmer.has_method("is_sitting_on_bench") and bool(_swimmer.is_sitting_on_bench()):
		on_land = true

	if not on_land:
		# Wait cheerfully on the nearest deck/shore edge waving claws toward the swimmer!
		var to_player := _swimmer.global_position - global_position
		if Vector2(to_player.x, to_player.z).length() > 0.2:
			rotation.y = lerp_angle(rotation.y, atan2(-to_player.x, -to_player.z), 1.0 - exp(-6.0 * delta))
		_animate_claws(0.8, 0.0)
		return

	var yaw := float(_swimmer.get_heading_yaw()) if _swimmer.has_method("get_heading_yaw") else _swimmer.rotation.y
	var side_offset := Vector3(0.88, 0.0, 0.42).rotated(Vector3.UP, yaw)
	var feet_y := _swimmer.global_position.y - STAND_CENTER_OFFSET
	if _swimmer.has_method("is_resting_on_lounger") and bool(_swimmer.is_resting_on_lounger()):
		feet_y = 0.30
	elif _swimmer.has_method("is_sitting_on_bench") and bool(_swimmer.is_sitting_on_bench()):
		feet_y = maxf(0.295, _swimmer.global_position.y - 0.88)
	var target := Vector3(_swimmer.global_position.x + side_offset.x, maxf(0.28, feet_y), _swimmer.global_position.z + side_offset.z)

	var dist := global_position.distance_to(target)
	if dist > 9.0:
		global_position = target
		dist = 0.0

	var prev := global_position
	var follow_blend := 1.0 - exp(-7.5 * delta)
	global_position = global_position.lerp(target, follow_blend)
	var moved := (global_position - prev).length() / maxf(delta, 0.001)
	if moved > 0.12:
		var move_dir := global_position - prev
		rotation.y = lerp_angle(rotation.y, atan2(-move_dir.x, -move_dir.z), 1.0 - exp(-10.0 * delta))
	else:
		rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-5.0 * delta))

	_scuttle_phase = fmod(_scuttle_phase + delta * clampf(moved * 4.5, 0.0, 18.0), TAU)
	_animate_claws(0.35, clampf(moved / 4.0, 0.0, 1.2))


func _animate_claws(wave_strength: float, scuttle_weight: float) -> void:
	var wave := sin(_time * 4.5) * 18.0 * wave_strength
	if _claws.size() == 2:
		_claws[0].rotation_degrees = Vector3(-12.0 + wave, 18.0, -10.0)
		_claws[1].rotation_degrees = Vector3(-12.0 - wave, -18.0, 10.0)
	for i in range(_legs.size()):
		var side := -1.0 if i < 3 else 1.0
		var phase := _scuttle_phase + float(i) * 1.1
		_legs[i].rotation_degrees.z = side * (22.0 + sin(phase) * 18.0 * scuttle_weight)


func _build_crab_mesh() -> void:
	var mat_coral := StandardMaterial3D.new()
	mat_coral.albedo_color = Color(0.98, 0.36, 0.28)
	mat_coral.roughness = 0.45

	var mat_shell_cream := StandardMaterial3D.new()
	mat_shell_cream.albedo_color = Color(0.98, 0.90, 0.74)
	mat_shell_cream.roughness = 0.42

	var mat_shell_aqua := StandardMaterial3D.new()
	mat_shell_aqua.albedo_color = Color(0.24, 0.82, 0.84)
	mat_shell_aqua.roughness = 0.40

	var mat_eye := StandardMaterial3D.new()
	mat_eye.albedo_color = Color(0.06, 0.08, 0.10)
	mat_eye.roughness = 0.15

	# Plump coral crab body.
	var body := _make_sphere(0.16, mat_coral)
	body.scale = Vector3(1.15, 0.65, 0.95)
	body.position = Vector3(0.0, 0.12, 0.0)
	add_child(body)

	# Spiral pastel hermit-crab shell perched jauntily on Coralito's back!
	var shell_root := Node3D.new()
	shell_root.position = Vector3(0.0, 0.22, 0.06)
	shell_root.rotation_degrees = Vector3(-24.0, 0.0, 8.0)
	add_child(shell_root)

	var tier_0 := _make_sphere(0.17, mat_shell_cream)
	tier_0.scale = Vector3(0.95, 0.88, 1.10)
	shell_root.add_child(tier_0)

	var tier_1 := _make_sphere(0.125, mat_shell_aqua)
	tier_1.position = Vector3(0.0, 0.07, 0.12)
	shell_root.add_child(tier_1)

	var tier_2 := _make_sphere(0.08, mat_shell_cream)
	tier_2.position = Vector3(0.0, 0.13, 0.21)
	shell_root.add_child(tier_2)

	# Two cheerful periscope eye stalks looking forward (-Z).
	for sx in [-1.0, 1.0]:
		var stalk := _make_box(Vector3(0.028, 0.10, 0.028), mat_coral)
		stalk.position = Vector3(sx * 0.075, 0.22, -0.12)
		add_child(stalk)
		var eye := _make_sphere(0.036, mat_eye)
		eye.position = Vector3(sx * 0.075, 0.28, -0.13)
		add_child(eye)

	# Two expressive front pincer claws!
	for i in range(2):
		var sx := -1.0 if i == 0 else 1.0
		var cpivot := Node3D.new()
		cpivot.position = Vector3(sx * 0.16, 0.13, -0.11)
		add_child(cpivot)
		var arm := _make_box(Vector3(0.05, 0.045, 0.14), mat_coral)
		arm.position = Vector3(sx * 0.03, 0.0, -0.06)
		cpivot.add_child(arm)
		var pincer := _make_sphere(0.058, mat_coral)
		pincer.scale = Vector3(0.85, 0.65, 1.35)
		pincer.position = Vector3(sx * 0.04, 0.01, -0.14)
		cpivot.add_child(pincer)
		_claws.append(cpivot)

	# Six scuttling side legs (3 left, 3 right).
	for side_i in range(2):
		var sx := -1.0 if side_i == 0 else 1.0
		for leg_i in range(3):
			var lpivot := Node3D.new()
			lpivot.position = Vector3(sx * 0.15, 0.10, -0.05 + float(leg_i) * 0.075)
			add_child(lpivot)
			var leg := _make_box(Vector3(0.14, 0.028, 0.03), mat_coral)
			leg.position = Vector3(sx * 0.06, -0.03, 0.0)
			lpivot.add_child(leg)
			_legs.append(lpivot)


func _make_sphere(radius: float, mat: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	sm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	return mi


func _make_box(size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	return mi
