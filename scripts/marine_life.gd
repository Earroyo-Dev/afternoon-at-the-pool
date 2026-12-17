extends Node3D
## Living underwater reef fauna: an articulated Friendly Sea Turtle, 2 undulating
## Coastal Manta Rays, 4 darting Tropical Fish Schools (Clownfish & Blue Tangs),
## and glowing Starlight Cave Starfish inside Lighthouse Island's sea cave.

signal marine_sighted(wonder_id: StringName, wonder_name: String)

const MARINE_WONDERS := [
	{"id": &"sea_turtle", "name": "Friendly Sea Turtle"},
	{"id": &"manta_ray", "name": "Coastal Manta Ray"},
	{"id": &"reef_school", "name": "Tropical Reef School"},
	{"id": &"cave_starfish", "name": "Starlight Cave Starfish"},
]

const SCHOOL_CENTERS := [
	Vector3(10.5, -1.82, 61.0),
	Vector3(-10.0, -1.82, 60.0),
	Vector3(2.8, -1.78, 73.2),
	Vector3(-4.2, -1.80, 72.8),
]
const CAVE_STAR_CENTER := Vector3(11.1, -2.25, 106.4)

var _time := 0.0
var _turtle_root: Node3D
var _turtle_flippers: Array[Node3D] = []
var _manta_roots: Array[Node3D] = []
var _manta_wings: Array[Array] = []
var _school_pivots: Array[Node3D] = []
var _fish_tails: Array[Node3D] = []
var _star_mat: StandardMaterial3D


func _ready() -> void:
	_build_sea_turtle()
	_build_manta_rays()
	_build_reef_schools()
	_build_cave_starfish()
	_step_creatures(0.0)


func _process(delta: float) -> void:
	_time += delta
	_step_creatures(delta)


func get_turtle_position() -> Vector3:
	return _turtle_root.global_position if _turtle_root else Vector3(2.0, -1.25, 68.5)


func get_manta_position(index: int = 0) -> Vector3:
	if index >= 0 and index < _manta_roots.size():
		return _manta_roots[index].global_position
	return Vector3(-6.0, -1.55, 81.0)


func check_sightings(swimmer_pos: Vector3, radius: float = 4.0) -> void:
	if swimmer_pos.y > Water.LEVEL + 0.35:
		return
	if _turtle_root and swimmer_pos.distance_to(_turtle_root.global_position) <= radius:
		_trigger_sighting(&"sea_turtle", "Friendly Sea Turtle")
	for manta in _manta_roots:
		if swimmer_pos.distance_to(manta.global_position) <= radius + 0.4:
			_trigger_sighting(&"manta_ray", "Coastal Manta Ray")
			break
	for sc in SCHOOL_CENTERS:
		if swimmer_pos.distance_to(sc) <= radius:
			_trigger_sighting(&"reef_school", "Tropical Reef School")
			break
	if swimmer_pos.distance_to(CAVE_STAR_CENTER) <= radius:
		_trigger_sighting(&"cave_starfish", "Starlight Cave Starfish")


func check_photo_sightings(camera_pos: Vector3) -> void:
	check_sightings(camera_pos, 9.0)


func _trigger_sighting(wonder_id: StringName, wonder_name: String) -> void:
	if SaveGame.has_marine_sighting(wonder_id):
		return
	if SaveGame.record_marine_sighting(wonder_id):
		marine_sighted.emit(wonder_id, wonder_name)


func _step_creatures(_delta: float) -> void:
	# 1. Friendly Sea Turtle figure-eight glide over the central coral reef.
	if _turtle_root:
		var t := _time * 0.28
		var next_t := t + 0.04
		var pos := _turtle_curve(t)
		var ahead := _turtle_curve(next_t)
		_turtle_root.position = pos
		var dir := ahead - pos
		if dir.length_squared() > 0.00001:
			_turtle_root.rotation.y = atan2(-dir.x, -dir.z)
			_turtle_root.rotation.x = clampf(dir.y * 1.4, -0.22, 0.22)
		_turtle_root.rotation.z = sin(_time * 0.7) * 0.08
		var stroke := sin(_time * 2.4)
		var lift := cos(_time * 2.4)
		if _turtle_flippers.size() == 4:
			_turtle_flippers[0].rotation_degrees = Vector3(lift * 14.0, stroke * 18.0, -12.0 + stroke * 28.0)
			_turtle_flippers[1].rotation_degrees = Vector3(lift * 14.0, -stroke * 18.0, 12.0 - stroke * 28.0)
			_turtle_flippers[2].rotation_degrees = Vector3(0.0, -stroke * 12.0, -6.0 - stroke * 12.0)
			_turtle_flippers[3].rotation_degrees = Vector3(0.0, stroke * 12.0, 6.0 + stroke * 12.0)

	# 2. Two Coastal Manta Rays sweeping serenely through the deeper channel.
	var manta_centers := [Vector3(-6.0, -1.52, 80.5), Vector3(11.0, -1.62, 88.0)]
	var manta_radii := [Vector2(7.5, 5.2), Vector2(6.8, 4.8)]
	for i in range(_manta_roots.size()):
		var mroot := _manta_roots[i]
		var phase := _time * (0.30 if i == 0 else -0.26) + float(i) * 2.1
		var c: Vector3 = manta_centers[i]
		var r: Vector2 = manta_radii[i]
		var p := Vector3(c.x + cos(phase) * r.x, c.y + sin(phase * 2.0) * 0.18, c.z + sin(phase) * r.y)
		var p2 := Vector3(c.x + cos(phase + 0.04 * (1.0 if i == 0 else -1.0)) * r.x, p.y, c.z + sin(phase + 0.04 * (1.0 if i == 0 else -1.0)) * r.y)
		mroot.position = p
		var mdir := p2 - p
		if mdir.length_squared() > 0.00001:
			mroot.rotation.y = atan2(-mdir.x, -mdir.z)
		mroot.rotation.z = sin(phase) * 0.10
		var flap := sin(_time * 2.8 + float(i) * 1.4) * 24.0
		var wings: Array = _manta_wings[i]
		if wings.size() == 2:
			(wings[0] as Node3D).rotation_degrees.z = flap
			(wings[1] as Node3D).rotation_degrees.z = -flap

	# 3. Four Tropical Reef Fish Schools circling the coral outcrops with wagging tails.
	for s in range(_school_pivots.size()):
		var sp := _school_pivots[s]
		var dir_sign := 1.0 if s % 2 == 0 else -1.0
		sp.rotation.y = fmod(_time * 0.72 * dir_sign + float(s) * 1.3, TAU)
		sp.position.y = SCHOOL_CENTERS[s].y + sin(_time * 1.5 + float(s)) * 0.10
	for f in range(_fish_tails.size()):
		_fish_tails[f].rotation_degrees.y = sin(_time * 9.5 + float(f) * 0.9) * 24.0

	# 4. Pulsing Starlight Cave Starfish bioluminescence.
	if _star_mat:
		_star_mat.emission_energy_multiplier = 1.9 + 0.65 * sin(_time * 2.2)


func _turtle_curve(t: float) -> Vector3:
	return Vector3(
		2.0 + sin(t) * 8.2,
		-1.22 + sin(t * 2.0) * 0.16,
		67.5 + sin(t * 2.0) * 4.6
	)


func _build_sea_turtle() -> void:
	var mat_shell := _make_mat(Color(0.18, 0.48, 0.32), 0.45)
	var mat_scute := _make_mat(Color(0.68, 0.58, 0.28), 0.52)
	var mat_skin := _make_mat(Color(0.32, 0.68, 0.46), 0.62)
	var mat_eye := _make_mat(Color(0.08, 0.10, 0.12), 0.25)

	_turtle_root = Node3D.new()
	_turtle_root.name = "FriendlySeaTurtle"
	add_child(_turtle_root)

	# Domed oval carapace + golden ridge pattern.
	var carapace := _make_sphere(0.55, mat_shell)
	carapace.scale = Vector3(0.86, 0.36, 1.08)
	_turtle_root.add_child(carapace)

	var ridge := _make_sphere(0.46, mat_scute)
	ridge.scale = Vector3(0.58, 0.26, 0.86)
	ridge.position = Vector3(0.0, 0.10, 0.0)
	_turtle_root.add_child(ridge)

	# Gentle head & eyes looking forward (-Z).
	var neck := _make_box(Vector3(0.16, 0.14, 0.24), mat_skin)
	neck.position = Vector3(0.0, 0.02, -0.58)
	_turtle_root.add_child(neck)

	var head := _make_sphere(0.15, mat_skin)
	head.scale = Vector3(0.88, 0.78, 1.15)
	head.position = Vector3(0.0, 0.05, -0.72)
	_turtle_root.add_child(head)

	for sx in [-1.0, 1.0]:
		var eye := _make_sphere(0.032, mat_eye)
		eye.position = Vector3(sx * 0.10, 0.08, -0.79)
		_turtle_root.add_child(eye)

	# 4 articulated flipper pivots (front left, front right, rear left, rear right).
	var front_offsets := [Vector3(-0.40, -0.02, -0.26), Vector3(0.40, -0.02, -0.26)]
	for i in range(2):
		var sx := -1.0 if i == 0 else 1.0
		var pivot := Node3D.new()
		pivot.position = front_offsets[i]
		_turtle_root.add_child(pivot)
		var blade := _make_box(Vector3(0.56, 0.045, 0.20), mat_skin)
		blade.position = Vector3(sx * 0.26, 0.0, 0.04)
		blade.rotation_degrees.y = sx * -16.0
		pivot.add_child(blade)
		_turtle_flippers.append(pivot)

	var rear_offsets := [Vector3(-0.28, -0.04, 0.44), Vector3(0.28, -0.04, 0.44)]
	for i in range(2):
		var sx := -1.0 if i == 0 else 1.0
		var pivot := Node3D.new()
		pivot.position = rear_offsets[i]
		_turtle_root.add_child(pivot)
		var blade := _make_box(Vector3(0.30, 0.04, 0.16), mat_skin)
		blade.position = Vector3(sx * 0.14, 0.0, 0.10)
		blade.rotation_degrees.y = sx * -32.0
		pivot.add_child(blade)
		_turtle_flippers.append(pivot)


func _build_manta_rays() -> void:
	var mat_back := _make_mat(Color(0.14, 0.30, 0.52), 0.42)
	var mat_belly := _make_mat(Color(0.88, 0.94, 0.96), 0.55)
	var mat_stripe := _make_mat(Color(0.36, 0.78, 0.88), 0.45)

	for m in range(2):
		var mroot := Node3D.new()
		mroot.name = "MantaRay_%d" % m
		add_child(mroot)
		_manta_roots.append(mroot)

		var body := _make_sphere(0.46, mat_back)
		body.scale = Vector3(0.75, 0.22, 1.22)
		mroot.add_child(body)

		var belly := _make_sphere(0.42, mat_belly)
		belly.scale = Vector3(0.70, 0.16, 1.12)
		belly.position = Vector3(0.0, -0.03, 0.0)
		mroot.add_child(belly)

		# Cephalic horn lobes & graceful whip tail.
		for sx in [-1.0, 1.0]:
			var horn := _make_box(Vector3(0.08, 0.04, 0.26), mat_back)
			horn.position = Vector3(sx * 0.18, 0.0, -0.58)
			horn.rotation_degrees.y = sx * -12.0
			mroot.add_child(horn)

		var tail := _make_box(Vector3(0.04, 0.035, 0.95), mat_back)
		tail.position = Vector3(0.0, 0.0, 0.95)
		mroot.add_child(tail)

		var pair: Array = []
		for i in range(2):
			var sx := -1.0 if i == 0 else 1.0
			var wpivot := Node3D.new()
			wpivot.position = Vector3(sx * 0.24, 0.0, -0.04)
			mroot.add_child(wpivot)
			var wing := _make_box(Vector3(0.88, 0.045, 0.62), mat_back)
			wing.position = Vector3(sx * 0.42, 0.0, 0.06)
			wing.rotation_degrees.y = sx * -22.0
			wpivot.add_child(wing)
			var tip := _make_box(Vector3(0.32, 0.05, 0.16), mat_stripe)
			tip.position = Vector3(sx * 0.62, 0.005, -0.04)
			tip.rotation_degrees.y = sx * -22.0
			wpivot.add_child(tip)
			pair.append(wpivot)
		_manta_wings.append(pair)


func _build_reef_schools() -> void:
	var mat_clown_orange := _make_mat(Color(1.0, 0.44, 0.12), 0.40)
	var mat_white := _make_mat(Color(0.97, 0.98, 1.0), 0.42)
	var mat_tang_blue := _make_mat(Color(0.14, 0.48, 0.96), 0.38)
	var mat_tang_yellow := _make_mat(Color(1.0, 0.88, 0.18), 0.40)

	for s in range(SCHOOL_CENTERS.size()):
		var pivot := Node3D.new()
		pivot.name = "ReefSchool_%d" % s
		pivot.position = SCHOOL_CENTERS[s]
		add_child(pivot)
		_school_pivots.append(pivot)

		var dir_sign := 1.0 if s % 2 == 0 else -1.0
		for f in range(6):
			var ang := float(f) * TAU / 6.0
			var rad := 1.05 + float(f % 2) * 0.38
			var fish := Node3D.new()
			fish.position = Vector3(cos(ang) * rad, (float(f % 3) - 1.0) * 0.18, sin(ang) * rad)
			# Tangent heading around the circle (+Y rotation moves -X*sin, -Z*cos).
			var tangent := Vector3(-sin(ang) * dir_sign, 0.0, cos(ang) * dir_sign)
			fish.rotation.y = atan2(-tangent.x, -tangent.z)
			pivot.add_child(fish)

			var is_clown := (s + f) % 2 == 0
			var body_mat := mat_clown_orange if is_clown else mat_tang_blue
			var accent_mat := mat_white if is_clown else mat_tang_yellow

			var body := _make_sphere(0.11, body_mat)
			body.scale = Vector3(0.52, 0.82, 1.35)
			fish.add_child(body)

			var band := _make_box(Vector3(0.125, 0.15, 0.045), accent_mat)
			fish.add_child(band)

			var tail_pivot := Node3D.new()
			tail_pivot.position = Vector3(0.0, 0.0, 0.14)
			fish.add_child(tail_pivot)
			var tail := _make_box(Vector3(0.025, 0.13, 0.10), accent_mat)
			tail.position = Vector3(0.0, 0.0, 0.05)
			tail_pivot.add_child(tail)
			_fish_tails.append(tail_pivot)


func _build_cave_starfish() -> void:
	_star_mat = StandardMaterial3D.new()
	_star_mat.albedo_color = Color(0.32, 0.98, 0.86)
	_star_mat.roughness = 0.30
	_star_mat.emission_enabled = true
	_star_mat.emission = Color(0.24, 0.95, 0.88)
	_star_mat.emission_energy_multiplier = 2.0

	var star_spots := [
		[Vector3(11.2, -2.41, 106.2), Vector3.ZERO],
		[Vector3(10.3, -2.41, 106.0), Vector3(0.0, 28.0, 0.0)],
		[Vector3(11.5, -2.41, 108.6), Vector3(0.0, -40.0, 0.0)],
		[Vector3(10.6, -1.75, 104.82), Vector3(90.0, 15.0, 0.0)],
		[Vector3(11.1, -1.55, 110.18), Vector3(-90.0, -22.0, 0.0)],
	]
	for cfg in star_spots:
		var star := Node3D.new()
		star.position = cfg[0]
		star.rotation_degrees = cfg[1]
		add_child(star)
		for arm_i in range(5):
			var arm := _make_box(Vector3(0.085, 0.045, 0.28), _star_mat)
			var a := float(arm_i) * TAU / 5.0
			arm.position = Vector3(sin(a) * 0.11, 0.02, cos(a) * 0.11)
			arm.rotation.y = a
			arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			star.add_child(arm)


func _make_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m


func _make_sphere(radius: float, mat: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 16
	sm.rings = 10
	sm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _make_box(size: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
