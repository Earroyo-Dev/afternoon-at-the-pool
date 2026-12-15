extends Node3D
## Relaxed Sunset Pier fishing spot with bamboo rod stand, floating red-and-white
## bobber, gentle bite timer, and 5 collectible tropical fish species.

signal bite_ready
signal fish_caught(fish_id: StringName, fish_name: String, is_new_species: bool)
signal fishing_stopped

const STAND_POS := Vector3(-2.05, 0.62, 66.0)
const BOBBER_BASE := Vector3(-5.2, 0.04, 67.2)
const FISH_SPECIES := [
	{"id": &"sunny_tang", "name": "Sunny Tang"},
	{"id": &"coral_clownfish", "name": "Coral Clownfish"},
	{"id": &"azure_damselfish", "name": "Azure Damselfish"},
	{"id": &"golden_butterflyfish", "name": "Golden Butterflyfish"},
	{"id": &"starlight_angelfish", "name": "Starlight Angelfish"},
]

var _fishing := false
var _has_bite := false
var _bite_timer := 0.0
var _bite_window := 0.0
var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _bobber: Node3D
var _cast_rod: Node3D


func _ready() -> void:
	_rng.seed = 42
	_build_pier_stand()
	_build_active_bobber_and_rod()


func _process(delta: float) -> void:
	_time += delta
	if not _fishing:
		return
	if not _has_bite:
		_bobber.position = BOBBER_BASE + Vector3(0.0, sin(_time * 2.4) * 0.03, 0.0)
		_bite_timer -= delta
		if _bite_timer <= 0.0:
			_has_bite = true
			_bite_window = 4.5
			bite_ready.emit()
	else:
		_bobber.position = BOBBER_BASE + Vector3(0.0, -0.10 + sin(_time * 16.0) * 0.07, 0.0)
		_bite_window -= delta
		if _bite_window <= 0.0:
			# Fish nibbled away; reset line gently for the next bite.
			_has_bite = false
			_bite_timer = _rng.randf_range(1.6, 2.5)


func is_player_near_stand(swimmer: Node3D) -> bool:
	if swimmer == null:
		return false
	return Vector2(swimmer.global_position.x - STAND_POS.x, swimmer.global_position.z - STAND_POS.z).length() <= 2.35


func is_fishing() -> bool:
	return _fishing


func has_bite() -> bool:
	return _fishing and _has_bite


func start_fishing() -> void:
	_fishing = true
	_has_bite = false
	_bite_timer = _rng.randf_range(1.4, 2.2)
	_bobber.visible = true
	_cast_rod.visible = true


func stop_fishing() -> void:
	if not _fishing:
		return
	_fishing = false
	_has_bite = false
	_bobber.visible = false
	_cast_rod.visible = false
	fishing_stopped.emit()


func force_bite_for_test() -> void:
	if _fishing and not _has_bite:
		_has_bite = true
		_bite_window = 5.0
		bite_ready.emit()


func reel_in() -> bool:
	if not _fishing:
		return false
	if not _has_bite:
		stop_fishing()
		return false
	var chosen: Dictionary = _pick_species()
	var fid: StringName = chosen["id"]
	var fname: String = chosen["name"]
	var is_new := SaveGame.record_caught_fish(fid)
	_fishing = false
	_has_bite = false
	_bobber.visible = false
	_cast_rod.visible = false
	fish_caught.emit(fid, fname, is_new)
	return true


func _pick_species() -> Dictionary:
	# Favor uncaught species first so players enjoy completing their 5-fish reef guide!
	var uncaught: Array[Dictionary] = []
	for sp in FISH_SPECIES:
		if not SaveGame.has_caught_fish(sp["id"]):
			uncaught.append(sp)
	if not uncaught.is_empty():
		return uncaught[_rng.randi_range(0, uncaught.size() - 1)]
	return FISH_SPECIES[_rng.randi_range(0, FISH_SPECIES.size() - 1)]


func _build_pier_stand() -> void:
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.58, 0.40, 0.24)
	wood_mat.roughness = 0.78
	var bamboo_mat := StandardMaterial3D.new()
	bamboo_mat.albedo_color = Color(0.84, 0.72, 0.40)
	bamboo_mat.roughness = 0.62
	var aqua_mat := StandardMaterial3D.new()
	aqua_mat.albedo_color = Color(0.18, 0.74, 0.78)
	aqua_mat.roughness = 0.45

	var root := Node3D.new()
	root.position = STAND_POS
	add_child(root)

	# Wooden tackle bucket.
	var bucket_mesh := CylinderMesh.new()
	bucket_mesh.top_radius = 0.20
	bucket_mesh.bottom_radius = 0.16
	bucket_mesh.height = 0.34
	bucket_mesh.material = aqua_mat
	var bucket := MeshInstance3D.new()
	bucket.mesh = bucket_mesh
	bucket.position = Vector3(0.0, 0.17, 0.0)
	root.add_child(bucket)

	# Leaning spare bamboo fishing rod.
	var rod_mesh := CylinderMesh.new()
	rod_mesh.top_radius = 0.014
	rod_mesh.bottom_radius = 0.024
	rod_mesh.height = 1.85
	rod_mesh.material = bamboo_mat
	var rod := MeshInstance3D.new()
	rod.mesh = rod_mesh
	rod.position = Vector3(-0.08, 0.90, 0.05)
	rod.rotation_degrees = Vector3(8.0, 0.0, 16.0)
	root.add_child(rod)


func _build_active_bobber_and_rod() -> void:
	var bamboo_mat := StandardMaterial3D.new()
	bamboo_mat.albedo_color = Color(0.86, 0.74, 0.42)
	bamboo_mat.roughness = 0.58
	var red_mat := StandardMaterial3D.new()
	red_mat.albedo_color = Color(0.96, 0.26, 0.24)
	red_mat.emission_enabled = true
	red_mat.emission = Color(0.96, 0.26, 0.24)
	red_mat.emission_energy_multiplier = 0.5
	var white_mat := StandardMaterial3D.new()
	white_mat.albedo_color = Color(0.98, 0.98, 0.98)

	_cast_rod = Node3D.new()
	_cast_rod.position = STAND_POS + Vector3(-0.35, 1.15, 0.35)
	_cast_rod.visible = false
	add_child(_cast_rod)
	var active_rod_mesh := CylinderMesh.new()
	active_rod_mesh.top_radius = 0.012
	active_rod_mesh.bottom_radius = 0.024
	active_rod_mesh.height = 2.25
	active_rod_mesh.material = bamboo_mat
	var ar := MeshInstance3D.new()
	ar.mesh = active_rod_mesh
	ar.position = Vector3(-0.65, 0.35, 0.25)
	ar.rotation_degrees = Vector3(-12.0, 0.0, 56.0)
	_cast_rod.add_child(ar)

	_bobber = Node3D.new()
	_bobber.position = BOBBER_BASE
	_bobber.visible = false
	add_child(_bobber)

	var top_sp := SphereMesh.new()
	top_sp.radius = 0.11
	top_sp.height = 0.22
	top_sp.material = red_mat
	var t_inst := MeshInstance3D.new()
	t_inst.mesh = top_sp
	t_inst.position = Vector3(0.0, 0.04, 0.0)
	_bobber.add_child(t_inst)

	var bot_sp := SphereMesh.new()
	bot_sp.radius = 0.105
	bot_sp.height = 0.14
	bot_sp.material = white_mat
	var b_inst := MeshInstance3D.new()
	b_inst.mesh = bot_sp
	b_inst.position = Vector3(0.0, -0.03, 0.0)
	_bobber.add_child(b_inst)
