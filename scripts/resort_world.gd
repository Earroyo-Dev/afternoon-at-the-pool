extends Node3D
## Builds the open Beach Club & Resort surrounding the pool courtyard:
## Sunset Terrace Bar, Outdoor Rinse Shower, Tropical Beach Cabanas,
## Palm Boardwalk, Beach Soccer Lawn, Golden Sand Beach, Turquoise Ocean,
## and Wooden Sunset Pier—using shared meshes and solid layer-1 colliders.

const LAWN_Y := 0.28
const BEACH_Y := 0.295
const BOARDWALK_Y := 0.32
const PIER_Y := 0.62
const OCEAN_Y := 0.0
const SEABED_Y := -2.45

var _time := 0.0
var _evening_intensity := 0.0
var _mat_wood: StandardMaterial3D
var _mat_wood_dark: StandardMaterial3D
var _mat_sand: StandardMaterial3D
var _mat_stone: StandardMaterial3D
var _mat_white: StandardMaterial3D
var _mat_coral: StandardMaterial3D
var _mat_aqua: StandardMaterial3D
var _mat_yellow: StandardMaterial3D
var _mat_palm_trunk: StandardMaterial3D
var _mat_palm_leaf: StandardMaterial3D
var _mat_chrome: StandardMaterial3D
var _mat_lantern: StandardMaterial3D
var _mat_ocean: StandardMaterial3D
var _ocean_shader_mat: ShaderMaterial
var _mat_foam: StandardMaterial3D

var _foam_strip: MeshInstance3D
var _palm_crowns: Array[Node3D] = []
var _kelp_fronds: Array[Node3D] = []
var _resort_lights: Array[OmniLight3D] = []
var _benches: Array[Dictionary] = []
var _scooter: Node3D
var _paddleboard: Node3D
var _flamingo_float: Node3D
var _jet_ski: Node3D
var _lighthouse_island: Node3D
var _soccer_ball: Node3D
var _scooter_race: Node3D
var _pier_fishing: Node3D
var _coastal_life: Node3D
var _marine_life: Node3D
var _vip_cabana: Node3D
var _beach_pet: Node3D
var _tropical_weather: Node3D
var _beach_bonfire: Node3D
var _waterslide: Node3D
var _hang_glider: Node3D
var _fireworks: Node3D
var _dance_floor: Node3D
var _sandcastle_spots: Array[Node] = []
var _soccer_score_label: Label3D
var _soccer_score_count := 0
var _resort_quests: Array[Dictionary] = []
var _shell_pickups: Array[Node] = []
var _shower_spray: CPUParticles3D
var _radio_notes: CPUParticles3D
var _shower_on := false


func _ready() -> void:
	_init_materials()
	_build_boardwalks_and_signpost()
	_build_sunset_terrace_bar()
	_build_outdoor_shower()
	_build_tropical_cabanas()
	_build_beach_soccer_lawn()
	_build_golden_beach_and_ocean()
	_build_sunset_pier()
	_build_palm_trees()
	_build_sandbox_actors()
	_build_surf_and_shell_kiosk()
	_build_sea_shells()
	_build_resort_npcs_and_quests()
	GameSettings.changed.connect(_refresh_soccer_scoreboard)
	SaveGame.changed.connect(refresh_shop_unlocks)
	refresh_shop_unlocks()
	set_evening_intensity(0.0)


func _process(delta: float) -> void:
	_time += delta
	if _foam_strip:
		var wave := sin(_time * 1.35) * 0.45
		_foam_strip.position.z = 51.6 + wave
		if _mat_foam:
			_mat_foam.albedo_color.a = 0.55 + 0.22 * sin(_time * 1.35 + 0.6)
	for i in range(_palm_crowns.size()):
		var crown := _palm_crowns[i]
		crown.rotation_degrees.z = sin(_time * 1.1 + float(i) * 0.9) * 2.2
	for i in range(_kelp_fronds.size()):
		var kelp := _kelp_fronds[i]
		kelp.rotation_degrees.z = sin(_time * 1.65 + float(i) * 0.75) * 7.5
	if _evening_intensity > 0.01 and _mat_lantern:
		var shimmer := 0.94 + 0.06 * sin(_time * 2.1)
		_mat_lantern.emission_energy_multiplier = _evening_intensity * 3.8 * shimmer


func set_evening_intensity(intensity: float) -> void:
	_evening_intensity = clampf(intensity, 0.0, 1.0)
	if _mat_lantern:
		_mat_lantern.emission_energy_multiplier = _evening_intensity * 3.8
		_mat_lantern.albedo_color = Color(0.96, 0.95, 0.90).lerp(Color(1.0, 0.90, 0.66), _evening_intensity)
	for light in _resort_lights:
		light.light_energy = _evening_intensity * 1.15
		light.visible = _evening_intensity > 0.02
	if _mat_ocean:
		_mat_ocean.albedo_color = Color(0.08, 0.58, 0.72, 0.92).lerp(Color(0.04, 0.22, 0.36, 0.94), _evening_intensity * 0.65)
	if _ocean_shader_mat:
		var shallow := Color(0.16, 0.78, 0.84).lerp(Color(0.06, 0.34, 0.52), _evening_intensity * 0.72)
		var grazing := Color(0.05, 0.36, 0.56).lerp(Color(0.02, 0.14, 0.28), _evening_intensity * 0.78)
		_ocean_shader_mat.set_shader_parameter("shallow_color", shallow)
		_ocean_shader_mat.set_shader_parameter("grazing_color", grazing)
	if _coastal_life and _coastal_life.has_method("set_night_intensity"):
		_coastal_life.set_night_intensity(_evening_intensity)
	if _lighthouse_island and _lighthouse_island.has_method("set_evening_intensity"):
		_lighthouse_island.set_evening_intensity(_evening_intensity)
	if _vip_cabana and _vip_cabana.has_method("set_evening_intensity"):
		_vip_cabana.set_evening_intensity(_evening_intensity)
	if _beach_bonfire and _beach_bonfire.has_method("set_evening_intensity"):
		_beach_bonfire.set_evening_intensity(_evening_intensity)


func get_benches() -> Array[Dictionary]:
	return _benches


func get_scooter() -> Node3D:
	return _scooter


func get_paddleboard() -> Node3D:
	return _paddleboard


func get_flamingo_float() -> Node3D:
	return _flamingo_float


func get_jet_ski() -> Node3D:
	return _jet_ski


func get_lighthouse_island() -> Node3D:
	return _lighthouse_island


func get_shop_anchor() -> Vector3:
	return Vector3(4.2, BOARDWALK_Y, 27.5)


func get_shell_pickups() -> Array[Node]:
	return _shell_pickups


func refresh_shop_unlocks() -> void:
	if _flamingo_float:
		_flamingo_float.visible = SaveGame.is_shop_unlocked(&"flamingo_float")
	if _scooter and _scooter.has_method("apply_paint"):
		_scooter.apply_paint(SaveGame.get_scooter_paint())
	if _vip_cabana and _vip_cabana.has_method("apply_theme"):
		_vip_cabana.apply_theme(SaveGame.get_cabana_theme())
	if _vip_cabana and _vip_cabana.has_method("refresh_trophies"):
		_vip_cabana.refresh_trophies()


func get_pier_ladder() -> Dictionary:
	return {
		"water": Vector3(3.4, -0.1, 64.5),
		"deck": Vector3(1.5, PIER_Y + 1.08, 64.5),
		"yaw": PI * 0.5,
	}


func get_resort_quests() -> Array[Dictionary]:
	return _resort_quests


func get_soccer_ball() -> Node3D:
	return _soccer_ball


func get_scooter_race() -> Node3D:
	return _scooter_race


func get_pier_fishing() -> Node3D:
	return _pier_fishing


func get_coastal_life() -> Node3D:
	return _coastal_life


func get_marine_life() -> Node3D:
	return _marine_life


func get_vip_cabana() -> Node3D:
	return _vip_cabana


func get_beach_pet() -> Node3D:
	return _beach_pet


func get_tropical_weather() -> Node3D:
	return _tropical_weather


func get_beach_bonfire() -> Node3D:
	return _beach_bonfire


func get_waterslide() -> Node3D:
	return _waterslide


func get_hang_glider() -> Node3D:
	return _hang_glider


func get_fireworks() -> Node3D:
	return _fireworks


func get_dance_floor() -> Node3D:
	return _dance_floor


func get_sandcastle_spots() -> Array[Node]:
	return _sandcastle_spots


func update_soccer_scoreboard(goals: int) -> void:
	_soccer_score_count = maxi(0, goals)
	_refresh_soccer_scoreboard()


func _refresh_soccer_scoreboard() -> void:
	if _soccer_score_label:
		_soccer_score_label.text = Locale.fmt("GOALS: %d", [_soccer_score_count])


func get_lemonade_anchor() -> Vector3:
	return Vector3(-25.4, LAWN_Y, -4.1)


func get_radio_anchor() -> Vector3:
	return Vector3(-25.4, LAWN_Y, -1.85)


func get_shower_anchor() -> Vector3:
	return Vector3(-18.6, LAWN_Y, -10.2)


func toggle_shower() -> bool:
	_shower_on = not _shower_on
	if _shower_spray:
		_shower_spray.emitting = _shower_on
	return _shower_on


func is_shower_on() -> bool:
	return _shower_on


func set_radio_playing(playing: bool) -> void:
	if _radio_notes:
		_radio_notes.emitting = playing


func _build_sandbox_actors() -> void:
	_scooter = Node3D.new()
	_scooter.name = "ResortScooter"
	_scooter.set_script(load("res://scripts/resort_scooter.gd"))
	_scooter.position = Vector3(2.0, BOARDWALK_Y + 0.02, 23.2)
	_scooter.rotation.y = PI
	add_child(_scooter)

	_paddleboard = Node3D.new()
	_paddleboard.name = "Paddleboard"
	_paddleboard.set_script(load("res://scripts/paddleboard.gd"))
	_paddleboard.position = Vector3(6.8, OCEAN_Y + 0.05, 54.2)
	_paddleboard.rotation.y = PI
	add_child(_paddleboard)

	_flamingo_float = Node3D.new()
	_flamingo_float.name = "FlamingoFloat"
	_flamingo_float.set_script(load("res://scripts/flamingo_float.gd"))
	_flamingo_float.position = Vector3(-6.8, OCEAN_Y + 0.08, 54.2)
	_flamingo_float.rotation.y = PI
	_flamingo_float.visible = false
	add_child(_flamingo_float)

	_jet_ski = Node3D.new()
	_jet_ski.name = "JetSki"
	_jet_ski.set_script(load("res://scripts/jet_ski.gd"))
	_jet_ski.position = Vector3(5.2, OCEAN_Y + 0.08, 66.8)
	_jet_ski.rotation.y = PI
	add_child(_jet_ski)

	_lighthouse_island = Node3D.new()
	_lighthouse_island.name = "LighthouseIsland"
	_lighthouse_island.set_script(load("res://scripts/lighthouse_island.gd"))
	add_child(_lighthouse_island)
	var island_bench: Dictionary = _lighthouse_island.get_island_bench()
	if not island_bench.is_empty():
		_benches.append(island_bench)

	_soccer_ball = Node3D.new()
	_soccer_ball.name = "SoccerBall"
	_soccer_ball.set_script(load("res://scripts/soccer_ball.gd"))
	add_child(_soccer_ball)

	_scooter_race = Node3D.new()
	_scooter_race.name = "ScooterRace"
	_scooter_race.set_script(load("res://scripts/scooter_race.gd"))
	add_child(_scooter_race)

	_pier_fishing = Node3D.new()
	_pier_fishing.name = "PierFishing"
	_pier_fishing.set_script(load("res://scripts/pier_fishing.gd"))
	add_child(_pier_fishing)

	_coastal_life = Node3D.new()
	_coastal_life.name = "CoastalLife"
	_coastal_life.set_script(load("res://scripts/coastal_life.gd"))
	add_child(_coastal_life)

	_marine_life = Node3D.new()
	_marine_life.name = "MarineLife"
	_marine_life.set_script(load("res://scripts/marine_life.gd"))
	add_child(_marine_life)

	_vip_cabana = Node3D.new()
	_vip_cabana.name = "VipCabana"
	_vip_cabana.set_script(load("res://scripts/vip_cabana.gd"))
	add_child(_vip_cabana)
	var vip_bench: Dictionary = _vip_cabana.get_vip_bench()
	if not vip_bench.is_empty():
		_benches.append(vip_bench)

	_beach_pet = Node3D.new()
	_beach_pet.name = "BeachPet"
	_beach_pet.set_script(load("res://scripts/beach_pet.gd"))
	add_child(_beach_pet)

	_tropical_weather = Node3D.new()
	_tropical_weather.name = "TropicalWeather"
	_tropical_weather.set_script(load("res://scripts/tropical_weather.gd"))
	add_child(_tropical_weather)

	_beach_bonfire = Node3D.new()
	_beach_bonfire.name = "BeachBonfire"
	_beach_bonfire.set_script(load("res://scripts/beach_bonfire.gd"))
	add_child(_beach_bonfire)
	for b_bench: Dictionary in _beach_bonfire.get_bonfire_benches():
		_benches.append(b_bench)

	_waterslide = Node3D.new()
	_waterslide.name = "ResortWaterslide"
	_waterslide.set_script(load("res://scripts/resort_waterslide.gd"))
	add_child(_waterslide)

	_hang_glider = Node3D.new()
	_hang_glider.name = "HangGlider"
	_hang_glider.set_script(load("res://scripts/hang_glider.gd"))
	add_child(_hang_glider)

	_fireworks = Node3D.new()
	_fireworks.name = "BeachFireworks"
	_fireworks.set_script(load("res://scripts/beach_fireworks.gd"))
	add_child(_fireworks)

	_dance_floor = Node3D.new()
	_dance_floor.name = "DanceFloor"
	_dance_floor.set_script(load("res://scripts/dance_floor.gd"))
	add_child(_dance_floor)

	var castle_script := load("res://scripts/sandcastle_spot.gd")
	var castle_cfgs := [
		[&"west", Vector3(-6.5, BEACH_Y, 47.2), Color(0.96, 0.38, 0.32)],
		[&"central", Vector3(5.8, BEACH_Y, 46.8), Color(0.98, 0.80, 0.22)],
		[&"east", Vector3(19.5, BEACH_Y, 47.5), Color(0.58, 0.42, 0.92)],
	]
	for cfg in castle_cfgs:
		var spot := Node3D.new()
		spot.set_script(castle_script)
		spot.set("spot_id", cfg[0])
		spot.set("pail_color", cfg[2])
		spot.position = cfg[1]
		add_child(spot)
		_sandcastle_spots.append(spot)

	# Sparkling outdoor shower mist spray.
	var drop_mat := StandardMaterial3D.new()
	drop_mat.albedo_color = Color(0.84, 0.96, 1.0, 0.78)
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var drop_mesh := SphereMesh.new()
	drop_mesh.radius = 0.032
	drop_mesh.height = 0.064
	drop_mesh.radial_segments = 6
	drop_mesh.rings = 4
	drop_mesh.material = drop_mat
	_shower_spray = CPUParticles3D.new()
	_shower_spray.name = "ShowerSpray"
	_shower_spray.position = Vector3(-18.6, LAWN_Y + 2.28, -10.24)
	_shower_spray.amount = 34
	_shower_spray.lifetime = 0.65
	_shower_spray.emitting = false
	_shower_spray.mesh = drop_mesh
	_shower_spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_shower_spray.emission_sphere_radius = 0.12
	_shower_spray.direction = Vector3(0.0, -1.0, 0.0)
	_shower_spray.spread = 22.0
	_shower_spray.gravity = Vector3(0.0, -6.5, 0.0)
	_shower_spray.initial_velocity_min = 1.6
	_shower_spray.initial_velocity_max = 2.6
	add_child(_shower_spray)

	# Cheerful golden floating note sparkles above the portable terrace radio.
	var note_mat := StandardMaterial3D.new()
	note_mat.albedo_color = Color(1.0, 0.90, 0.42)
	note_mat.emission_enabled = true
	note_mat.emission = Color(1.0, 0.86, 0.34)
	note_mat.emission_energy_multiplier = 1.4
	var note_mesh := BoxMesh.new()
	note_mesh.size = Vector3(0.07, 0.07, 0.07)
	note_mesh.material = note_mat
	_radio_notes = CPUParticles3D.new()
	_radio_notes.name = "RadioNotes"
	_radio_notes.position = Vector3(-26.4, LAWN_Y + 1.56, -1.85)
	_radio_notes.amount = 8
	_radio_notes.lifetime = 1.4
	_radio_notes.emitting = not PoolMusic.is_radio_muted() if PoolMusic.has_method("is_radio_muted") else true
	_radio_notes.mesh = note_mesh
	_radio_notes.direction = Vector3(0.0, 1.0, 0.0)
	_radio_notes.spread = 28.0
	_radio_notes.gravity = Vector3(0.0, 0.35, 0.0)
	_radio_notes.initial_velocity_min = 0.45
	_radio_notes.initial_velocity_max = 0.85
	add_child(_radio_notes)


func _build_surf_and_shell_kiosk() -> void:
	var kx := 6.8
	var kz := 27.5
	# Wooden kiosk deck platform beside the South Boardwalk.
	_add_solid_box(Vector3(kx, LAWN_Y + 0.04, kz), Vector3(4.2, 0.10, 4.6), _mat_wood, false)
	for px in [kx - 1.8, kx + 1.8]:
		for pz in [kz - 2.0, kz + 2.0]:
			_add_solid_box(Vector3(px, LAWN_Y + 1.35, pz), Vector3(0.18, 2.7, 0.18), _mat_wood_dark, true)
	# Counter facing west (-X) toward the boardwalk.
	_add_solid_box(Vector3(kx - 1.1, LAWN_Y + 0.56, kz), Vector3(0.85, 1.02, 3.4), _mat_wood, true)
	_add_visual_box(Vector3(kx - 1.1, LAWN_Y + 1.09, kz), Vector3(1.0, 0.07, 3.55), _mat_white)
	# Striped aqua & sunny-yellow awning roof.
	for i in range(5):
		var z_off := kz - 1.8 + float(i) * 0.9
		var rmat := _mat_aqua if i % 2 == 0 else _mat_yellow
		var roof_slat := _add_visual_box(Vector3(kx - 0.1, LAWN_Y + 2.72, z_off), Vector3(4.8, 0.12, 0.88), rmat)
		roof_slat.rotation_degrees.z = 8.0
	# Decorative vertical display surfboards leaning at the side of the kiosk.
	var pink_mat := _make_mat(Color(0.98, 0.38, 0.64), 0.34)
	var surf_a := _add_visual_box(Vector3(kx + 1.2, LAWN_Y + 1.15, kz - 1.5), Vector3(0.08, 2.0, 0.48), _mat_coral)
	surf_a.rotation_degrees.z = -8.0
	var surf_b := _add_visual_box(Vector3(kx + 1.2, LAWN_Y + 1.05, kz + 1.5), Vector3(0.08, 1.8, 0.44), pink_mat)
	surf_b.rotation_degrees.z = -10.0
	# 3D SURF SHOP sign facing the boardwalk.
	var sign_board := _add_visual_box(Vector3(kx - 1.92, LAWN_Y + 2.32, kz), Vector3(0.08, 0.44, 2.4), _mat_wood_dark)
	sign_board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shop_label := Label3D.new()
	shop_label.text = "SURF & SHELLS"
	shop_label.font_size = 42
	shop_label.pixel_size = 0.0055
	shop_label.modulate = Color(1.0, 0.92, 0.48)
	shop_label.outline_size = 9
	shop_label.position = Vector3(kx - 1.98, LAWN_Y + 2.32, kz)
	shop_label.rotation_degrees.y = -90.0
	add_child(shop_label)
	var bulb := _add_sphere_mesh(Vector3(kx - 0.9, LAWN_Y + 2.38, kz), 0.11, _mat_lantern)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_sea_shells() -> void:
	var shell_script: GDScript = load("res://scripts/sea_shell_pickup.gd")
	var spots := [
		Vector3(-2.1, BOARDWALK_Y, 26.5),
		Vector3(2.1, BOARDWALK_Y, 34.0),
		Vector3(-2.1, BOARDWALK_Y, 41.5),
		Vector3(-8.5, BEACH_Y, 36.0),
		Vector3(-16.0, BEACH_Y, 41.5),
		Vector3(-26.0, BEACH_Y, 45.0),
		Vector3(-5.0, BEACH_Y, 48.8),
		Vector3(6.5, BEACH_Y, 48.5),
		Vector3(14.5, BEACH_Y, 37.5),
		Vector3(21.0, BEACH_Y, 46.5),
		Vector3(29.0, BEACH_Y, 41.0),
		Vector3(-20.0, LAWN_Y, 4.0),
		Vector3(19.5, BOARDWALK_Y, -4.0),
		Vector3(19.5, BOARDWALK_Y, 11.5),
		Vector3(-7.6, 0.30, 11.2),
		Vector3(7.6, 0.30, -11.2),
		Vector3(-10.0, SEABED_Y + 0.15, 60.8),
		Vector3(16.2, SEABED_Y + 0.15, 66.8),
	]
	var tints := [
		Color(1.0, 0.84, 0.36),
		Color(0.98, 0.54, 0.46),
		Color(0.46, 0.92, 0.92),
		Color(0.98, 0.72, 0.86),
	]
	for i in range(spots.size()):
		var sh := Node3D.new()
		var sid := StringName("shell_%02d" % (i + 1))
		sh.name = "SeaShell_%02d" % (i + 1)
		sh.set_script(shell_script)
		add_child(sh)
		sh.configure(sid, spots[i], tints[i % tints.size()])
		_shell_pickups.append(sh)


func _build_resort_npcs_and_quests() -> void:
	var npc_script: GDScript = load("res://scripts/resort_npc.gd")
	var item_script: GDScript = load("res://scripts/resort_quest_item.gd")
	var specs := [
		{
			"id": &"coconut_cup",
			"npc_pos": Vector3(-27.45, LAWN_Y + 0.06, -3.0),
			"npc_yaw": PI * 0.5,
			"talk_radius": 3.45,
			"npc_label": "Mateo at the Sunset Terrace Bar",
			"item_name": "Carved coconut cup",
			"description": "A carved coconut cup topped with a tiny coral paper umbrella.",
			"hint_line": "A gust of sea breeze rolled my carved coconut cup all the way toward the south palm cabana!",
			"carrying_line": "Hey—is that my carved coconut cup?",
			"thank_line": "My carved coconut cup! Now the Sunset Terrace Bar is back in full tropical style—thank you!",
			"after_line": "Nothing beats serving chilled lemonade with my carved coconut cup back on the bar.",
			"handover_prompt": "Press E / X to give the carved coconut cup",
			"skin": Color(0.78, 0.54, 0.38),
			"shirt": Color(0.96, 0.44, 0.34),
			"shorts": Color(0.95, 0.92, 0.84),
			"hat_style": "visor",
			"prop_color": Color(0.56, 0.34, 0.18),
			"item_pos": Vector3(22.1, LAWN_Y + 0.04, 16.0),
			"style": "coconut",
		},
		{
			"id": &"pearl_anklet",
			"npc_pos": Vector3(22.3, LAWN_Y + 0.08, 4.0),
			"npc_yaw": -PI * 0.5,
			"talk_radius": 3.1,
			"npc_label": "Sofía by the Palm Cabanas",
			"item_name": "Pearl anklet",
			"description": "A braided turquoise pearl anklet resting beside the coral reef.",
			"hint_line": "My pearl anklet slipped off while I was swimming over the coral reef east of the sunset pier.",
			"carrying_line": "Oh! Did you dive down and find my pearl anklet?",
			"thank_line": "My pearl anklet! Thank you—those sea pearls shimmer like moonlight!",
			"after_line": "I tied a double knot on my pearl anklet before my next ocean swim.",
			"handover_prompt": "Press E / X to give the pearl anklet",
			"skin": Color(0.86, 0.62, 0.48),
			"shirt": Color(0.18, 0.76, 0.78),
			"shorts": Color(0.98, 0.96, 0.92),
			"hat_style": "sunhat",
			"prop_color": Color(0.96, 0.96, 0.98),
			"item_pos": Vector3(10.5, SEABED_Y + 0.28, 62.1),
			"style": "anklet",
		},
		{
			"id": &"brass_compass",
			"npc_pos": Vector3(-1.55, PIER_Y, 63.2),
			"npc_yaw": PI * 0.35,
			"talk_radius": 3.1,
			"npc_label": "Capitán Leo on the Sunset Pier",
			"item_name": "Lucky brass compass",
			"description": "A heavy lucky brass compass glinting on the sandy seabed past the pier tip.",
			"hint_line": "A playful wave knocked my lucky brass compass off the pier tip into the deep ocean water.",
			"carrying_line": "Ahoy! Is that my lucky brass compass?",
			"thank_line": "My lucky brass compass! Still pointing true north after a dip in the sea—much obliged!",
			"after_line": "With my lucky brass compass back in hand, the ocean breeze feels extra lucky today.",
			"handover_prompt": "Press E / X to give the lucky brass compass",
			"skin": Color(0.76, 0.55, 0.42),
			"shirt": Color(0.16, 0.34, 0.62),
			"shorts": Color(0.88, 0.84, 0.74),
			"hat_style": "captain",
			"prop_color": Color(0.96, 0.78, 0.22),
			"item_pos": Vector3(1.6, SEABED_Y + 0.16, 72.4),
			"style": "compass",
		},
	]
	for spec in specs:
		var npc := Node3D.new()
		npc.name = "NPC_" + String(spec["id"])
		npc.set_script(npc_script)
		npc.position = spec["npc_pos"]
		npc.rotation.y = float(spec["npc_yaw"])
		add_child(npc)
		npc.configure(spec)

		var item := Node3D.new()
		item.name = "QuestItem_" + String(spec["id"])
		item.set_script(item_script)
		item.position = spec["item_pos"]
		add_child(item)
		item.configure(spec)

		_resort_quests.append({
			"id": spec["id"],
			"npc": npc,
			"item": item,
			"state": 0,
		})


func get_zone_for_position(pos: Vector3) -> String:
	if _lighthouse_island and _lighthouse_island.has_method("is_on_island") and bool(_lighthouse_island.is_on_island(pos)) and pos.y >= 0.15:
		return "Lighthouse Island"
	if pos.z >= 47.0 and absf(pos.x) <= 3.1 and pos.y >= 0.35:
		return "Ocean Sunset Pier"
	if pos.z >= 52.0:
		return "Turquoise Ocean"
	if pos.z >= 27.5:
		return "Golden Beach"
	if pos.x <= -16.0 and pos.z <= 8.0:
		return "Sunset Terrace Bar"
	if pos.x <= -16.0 and pos.z > 8.0:
		return "Beach Soccer Lawn"
	if pos.x >= 16.0:
		return "Palm Cabanas"
	return "Pool Courtyard"


func _init_materials() -> void:
	_mat_wood = _make_mat(Color(0.76, 0.57, 0.38), 0.76)
	_mat_wood_dark = _make_mat(Color(0.46, 0.31, 0.20), 0.82)
	_mat_sand = _make_mat(Color(0.94, 0.85, 0.64), 0.94)
	_mat_stone = _make_mat(Color(0.88, 0.84, 0.76), 0.78)
	_mat_white = _make_mat(Color(0.97, 0.97, 0.95), 0.55)
	_mat_coral = _make_mat(Color(0.95, 0.42, 0.34), 0.68)
	_mat_aqua = _make_mat(Color(0.18, 0.74, 0.76), 0.62)
	_mat_yellow = _make_mat(Color(0.98, 0.80, 0.22), 0.60)
	_mat_palm_trunk = _make_mat(Color(0.54, 0.38, 0.25), 0.88)
	_mat_palm_leaf = _make_mat(Color(0.24, 0.60, 0.28), 0.78)
	_mat_chrome = _make_mat(Color(0.84, 0.88, 0.92), 0.18, 0.85)

	_mat_lantern = StandardMaterial3D.new()
	_mat_lantern.albedo_color = Color(0.96, 0.95, 0.90)
	_mat_lantern.roughness = 0.24
	_mat_lantern.emission_enabled = true
	_mat_lantern.emission = Color(1.0, 0.74, 0.34)
	_mat_lantern.emission_energy_multiplier = 0.0

	_mat_ocean = StandardMaterial3D.new()
	_mat_ocean.albedo_color = Color(0.08, 0.58, 0.72, 0.92)
	_mat_ocean.roughness = 0.14
	_mat_ocean.metallic = 0.08
	_mat_ocean.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	_ocean_shader_mat = ShaderMaterial.new()
	_ocean_shader_mat.shader = load("res://shaders/water.gdshader")
	_ocean_shader_mat.set_shader_parameter("shallow_color", Color(0.16, 0.78, 0.84))
	_ocean_shader_mat.set_shader_parameter("grazing_color", Color(0.05, 0.36, 0.56))
	_ocean_shader_mat.set_shader_parameter("clarity", 0.55)
	_ocean_shader_mat.set_shader_parameter("wave_height", 0.048)
	_ocean_shader_mat.set_shader_parameter("wave_scale", 0.42)
	_ocean_shader_mat.set_shader_parameter("wave_speed", 0.92)
	_ocean_shader_mat.set_shader_parameter("normal_strength", 5.2)

	_mat_foam = StandardMaterial3D.new()
	_mat_foam.albedo_color = Color(0.96, 0.99, 1.0, 0.65)
	_mat_foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_foam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func _build_boardwalks_and_signpost() -> void:
	# Main south palm boardwalk from pool deck out to the beach and pier.
	_add_solid_box(Vector3(0.0, BOARDWALK_Y - 0.04, 32.0), Vector3(4.8, 0.08, 31.5), _mat_wood, false)
	# West boardwalk connecting Pool West Gate to Sunset Terrace Bar.
	_add_solid_box(Vector3(-15.5, BOARDWALK_Y - 0.04, -2.5), Vector3(11.0, 0.08, 4.0), _mat_wood, false)
	# East boardwalk connecting Pool East Gate to Tropical Cabanas.
	_add_solid_box(Vector3(15.5, BOARDWALK_Y - 0.04, 2.0), Vector3(11.0, 0.08, 4.0), _mat_wood, false)
	# North-south cabana promenade on the east side.
	_add_solid_box(Vector3(20.0, BOARDWALK_Y - 0.04, 8.0), Vector3(3.4, 0.08, 40.0), _mat_wood, false)

	# Timber gateway arches framing the three open resort entrances.
	_add_gateway_arch(Vector3(0.0, LAWN_Y, 21.5), 6.4, 0.0)
	_add_gateway_arch(Vector3(-15.5, LAWN_Y, -2.5), 7.6, PI * 0.5)
	_add_gateway_arch(Vector3(15.5, LAWN_Y, 2.0), 7.6, PI * 0.5)

	# Directional resort wooden signpost outside the South Gate.
	var sign_pos := Vector3(-3.8, LAWN_Y, 23.0)
	_add_solid_box(sign_pos + Vector3(0.0, 1.15, 0.0), Vector3(0.18, 2.3, 0.18), _mat_wood_dark, true)
	var board_a := _add_visual_box(sign_pos + Vector3(-0.35, 1.95, 0.0), Vector3(0.95, 0.22, 0.06), _mat_coral)
	board_a.rotation_degrees.y = 14.0
	var board_b := _add_visual_box(sign_pos + Vector3(0.35, 1.65, 0.0), Vector3(0.95, 0.22, 0.06), _mat_aqua)
	board_b.rotation_degrees.y = -12.0
	var board_c := _add_visual_box(sign_pos + Vector3(0.0, 1.35, 0.32), Vector3(0.06, 0.22, 0.92), _mat_yellow)
	board_c.rotation_degrees.y = 6.0

	# Warm boardwalk lantern posts leading toward the beach.
	for z_pos in [25.5, 34.0, 42.5]:
		_add_lantern_post(Vector3(-3.1, LAWN_Y, z_pos))
		_add_lantern_post(Vector3(3.1, LAWN_Y, z_pos))

	# Scenic boardwalk benches.
	_add_bench(Vector3(-3.4, BOARDWALK_Y, 30.0), -PI * 0.5)
	_add_bench(Vector3(3.4, BOARDWALK_Y, 38.0), PI * 0.5)


func _build_sunset_terrace_bar() -> void:
	var cx := -25.0
	var cz := -3.0
	# Warm sandstone terrace patio.
	_add_solid_box(Vector3(cx, LAWN_Y + 0.02, cz), Vector3(10.8, 0.08, 12.6), _mat_stone, false)

	# Shaded wooden pergola posts & overhead rafters.
	for px in [cx - 4.4, cx + 4.4]:
		for pz in [cz - 5.2, cz + 5.2]:
			_add_solid_box(Vector3(px, LAWN_Y + 1.72, pz), Vector3(0.24, 3.44, 0.24), _mat_wood_dark, true)
	for rz in [cz - 5.2, cz - 2.6, cz, cz + 2.6, cz + 5.2]:
		_add_visual_box(Vector3(cx, LAWN_Y + 3.48, rz), Vector3(9.4, 0.16, 0.18), _mat_wood_dark)

	# Juice bar pavilion counter + striped tropical roof canopy.
	var bar_x := cx - 1.6
	_add_solid_box(Vector3(bar_x, LAWN_Y + 0.56, cz), Vector3(1.15, 1.08, 5.4), _mat_wood, true)
	_add_visual_box(Vector3(bar_x, LAWN_Y + 1.12, cz), Vector3(1.32, 0.08, 5.6), _mat_white)
	# Striped awning slats over the bar.
	for i in range(6):
		var z_off := cz - 2.5 + float(i) * 1.0
		var stripe_mat := _mat_coral if i % 2 == 0 else _mat_white
		var slat := _add_visual_box(Vector3(bar_x + 0.35, LAWN_Y + 3.12, z_off), Vector3(3.4, 0.10, 0.98), stripe_mat)
		slat.rotation_degrees.z = -12.0

	# Four colorful bar stools facing the counter.
	var stool_colors := [_mat_aqua, _mat_yellow, _mat_coral, _mat_aqua]
	for i in range(4):
		var sz := cz - 1.8 + float(i) * 1.2
		_add_cylinder_mesh(Vector3(bar_x + 1.35, LAWN_Y + 0.36, sz), 0.05, 0.06, 0.68, _mat_chrome)
		_add_cylinder_mesh(Vector3(bar_x + 1.35, LAWN_Y + 0.72, sz), 0.24, 0.24, 0.08, stool_colors[i])

	# Lemonade pitcher + sunny cups on the bar counter.
	var pitcher := _add_cylinder_mesh(Vector3(bar_x + 0.15, LAWN_Y + 1.34, cz - 1.25), 0.13, 0.16, 0.34, _mat_yellow)
	pitcher.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for cup_z in [cz - 0.85, cz - 0.58]:
		var cup := _add_cylinder_mesh(Vector3(bar_x + 0.28, LAWN_Y + 1.24, cup_z), 0.06, 0.05, 0.16, _mat_yellow)
		cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Retro portable Pool Radio on the south end of the bar counter.
	var radio_pos := Vector3(bar_x + 0.18, LAWN_Y + 1.28, cz + 1.15)
	_add_visual_box(radio_pos, Vector3(0.24, 0.24, 0.44), _mat_aqua)
	_add_visual_box(radio_pos + Vector3(0.13, 0.0, -0.09), Vector3(0.02, 0.14, 0.14), _mat_wood_dark)
	_add_visual_box(radio_pos + Vector3(0.13, 0.0, 0.09), Vector3(0.02, 0.14, 0.14), _mat_wood_dark)
	_add_cylinder_mesh(radio_pos + Vector3(-0.04, 0.28, -0.15), 0.008, 0.008, 0.36, _mat_chrome)

	# Warm bar lantern light (non-shadow) for golden hour & night swim.
	var bulb := _add_sphere_mesh(Vector3(bar_x + 0.9, LAWN_Y + 2.75, cz), 0.14, _mat_lantern)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_resort_light(Vector3(bar_x + 1.2, LAWN_Y + 2.6, cz), 13.5)

	# Cozy terrace bench on the south edge of the patio.
	_add_bench(Vector3(cx + 1.8, LAWN_Y + 0.06, cz + 4.8), PI)


func _build_outdoor_shower() -> void:
	var pos := Vector3(-18.6, LAWN_Y, -10.2)
	# Slatted wooden floor mat & privacy screen.
	_add_solid_box(pos + Vector3(0.0, 0.03, 0.0), Vector3(1.8, 0.06, 1.8), _mat_wood, false)
	_add_solid_box(pos + Vector3(0.0, 1.1, -0.82), Vector3(1.8, 2.2, 0.14), _mat_wood_dark, true)
	_add_cylinder_mesh(pos + Vector3(0.0, 1.25, -0.66), 0.03, 0.03, 2.4, _mat_chrome)
	var arm := _add_cylinder_mesh(pos + Vector3(0.0, 2.42, -0.34), 0.025, 0.025, 0.65, _mat_chrome)
	arm.rotation_degrees.x = 90.0
	_add_cylinder_mesh(pos + Vector3(0.0, 2.34, -0.04), 0.12, 0.05, 0.10, _mat_chrome)


func _build_tropical_cabanas() -> void:
	var roof_mats := [_mat_coral, _mat_aqua, _mat_yellow]
	var z_positions := [-8.0, 4.0, 16.0]
	for idx in range(z_positions.size()):
		var cx := 25.0
		var cz: float = z_positions[idx]
		# Wooden deck floor.
		_add_solid_box(Vector3(cx, LAWN_Y + 0.06, cz), Vector3(4.8, 0.12, 4.4), _mat_wood, false)
		# Four corner timber posts (solid).
		for px in [cx - 2.1, cx + 2.1]:
			for pz in [cz - 1.9, cz + 1.9]:
				_add_solid_box(Vector3(px, LAWN_Y + 1.35, pz), Vector3(0.18, 2.6, 0.18), _mat_wood_dark, true)
		# Back & side privacy panels (leaving front -X side wide open!).
		_add_solid_box(Vector3(cx + 2.1, LAWN_Y + 1.15, cz), Vector3(0.12, 2.1, 3.8), _mat_white, true)
		# Peaked colorful canopy roof.
		_add_visual_box(Vector3(cx, LAWN_Y + 2.68, cz), Vector3(5.2, 0.18, 4.8), roof_mats[idx])
		_add_visual_box(Vector3(cx, LAWN_Y + 2.84, cz), Vector3(3.4, 0.16, 3.0), _mat_white)
		# Warm hanging cabana lantern.
		var lamp := _add_sphere_mesh(Vector3(cx - 0.8, LAWN_Y + 2.38, cz), 0.11, _mat_lantern)
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Cozy bench inside the cabana facing the pool/promenade.
		_add_bench(Vector3(cx + 1.0, LAWN_Y + 0.12, cz), -PI * 0.5)
	_add_resort_light(Vector3(23.2, LAWN_Y + 2.4, 4.0), 15.0)


func _build_beach_soccer_lawn() -> void:
	# Mini beach soccer goal on the southwest palm lawn facing +X toward the boardwalk.
	var gx := -34.0
	var gz := 16.5
	_add_solid_box(Vector3(gx, LAWN_Y + 1.05, gz - 1.85), Vector3(0.14, 2.1, 0.14), _mat_white, true)
	_add_solid_box(Vector3(gx, LAWN_Y + 1.05, gz + 1.85), Vector3(0.14, 2.1, 0.14), _mat_white, true)
	_add_solid_box(Vector3(gx, LAWN_Y + 2.10, gz), Vector3(0.14, 0.14, 3.84), _mat_coral, true)
	# Back net frame bars.
	_add_solid_box(Vector3(gx - 1.1, LAWN_Y + 0.9, gz - 1.85), Vector3(0.10, 1.8, 0.10), _mat_white, true)
	_add_solid_box(Vector3(gx - 1.1, LAWN_Y + 0.9, gz + 1.85), Vector3(0.10, 1.8, 0.10), _mat_white, true)
	_add_visual_box(Vector3(gx - 1.1, LAWN_Y + 1.78, gz), Vector3(0.08, 0.08, 3.76), _mat_white)
	# Translucent goal net panel.
	var net_mat := StandardMaterial3D.new()
	net_mat.albedo_color = Color(0.96, 0.98, 1.0, 0.28)
	net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add_visual_box(Vector3(gx - 1.1, LAWN_Y + 0.92, gz), Vector3(0.04, 1.74, 3.66), net_mat)
	# Sideline bench & 3D wooden goal scoreboard.
	_add_bench(Vector3(-25.5, LAWN_Y, 10.6), 0.0)
	var sb_pos := Vector3(-33.4, LAWN_Y, 11.8)
	for sz in [-0.75, 0.75]:
		_add_solid_box(sb_pos + Vector3(0.0, 0.95, sz), Vector3(0.14, 1.9, 0.14), _mat_wood_dark, true)
	var slate_mat := _make_mat(Color(0.10, 0.18, 0.22), 0.65)
	_add_solid_box(sb_pos + Vector3(0.0, 1.55, 0.0), Vector3(0.16, 0.72, 1.85), slate_mat, true)
	_soccer_score_label = Label3D.new()
	_soccer_score_label.position = sb_pos + Vector3(0.10, 1.55, 0.0)
	_soccer_score_label.rotation_degrees.y = 90.0
	_soccer_score_label.font_size = 54
	_soccer_score_label.pixel_size = 0.0065
	_soccer_score_label.modulate = Color(1.0, 0.88, 0.36)
	_soccer_score_label.outline_size = 10
	add_child(_soccer_score_label)
	_refresh_soccer_scoreboard()


func _build_golden_beach_and_ocean() -> void:
	# Wide golden sand beach south of the resort lawn (stopping cleanly at z=51.4 shoreline).
	_add_solid_box(Vector3(0.0, BEACH_Y - 0.05, 39.4), Vector3(128.0, 0.10, 24.0), _mat_sand, false)

	# Gentle sloped sandy shore ramp leading smoothly into the ocean down to SEABED_Y (-2.45).
	var shore_slope := _add_solid_box(Vector3(0.0, -1.18, 54.8), Vector3(128.0, 0.22, 8.6), _mat_sand, true)
	shore_slope.rotation_degrees.x = 18.95

	# Solid sunlit sandy ocean seabed floor for diving, coral exploration & Lighthouse Island.
	_add_solid_box(Vector3(0.0, SEABED_Y - 0.10, 99.0), Vector3(136.0, 0.20, 98.0), _mat_sand, true)

	# Sparkling swimmable turquoise ocean at Water.LEVEL (0.0) using animated wave shader.
	var ocean_mesh := PlaneMesh.new()
	ocean_mesh.size = Vector2(320.0, 180.0)
	ocean_mesh.subdivide_width = 64
	ocean_mesh.subdivide_depth = 72
	ocean_mesh.material = _ocean_shader_mat
	var ocean := MeshInstance3D.new()
	ocean.name = "OceanWater"
	ocean.mesh = ocean_mesh
	ocean.position = Vector3(0.0, OCEAN_Y, 141.5)
	ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ocean)

	# Gentle animated white shoreline sea-foam ribbon.
	var foam_mesh := BoxMesh.new()
	foam_mesh.size = Vector3(128.0, 0.025, 1.35)
	foam_mesh.material = _mat_foam
	_foam_strip = MeshInstance3D.new()
	_foam_strip.mesh = foam_mesh
	_foam_strip.position = Vector3(0.0, OCEAN_Y + 0.04, 51.6)
	_foam_strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_foam_strip)

	_build_ocean_coral_reef()

	# Colorful beach umbrellas & towels along the golden sand.
	var beach_spots := [
		[Vector3(-12.5, BEACH_Y, 39.0), _mat_coral],
		[Vector3(-22.0, BEACH_Y, 43.0), _mat_aqua],
		[Vector3(12.5, BEACH_Y, 39.5), _mat_yellow],
		[Vector3(23.0, BEACH_Y, 43.5), _mat_coral],
	]
	for spot in beach_spots:
		var p: Vector3 = spot[0]
		var mat: StandardMaterial3D = spot[1]
		_add_cylinder_mesh(p + Vector3(0.0, 1.2, 0.0), 0.036, 0.036, 2.4, _mat_white)
		var canopy := _add_cylinder_mesh(p + Vector3(0.0, 2.32, 0.0), 0.12, 1.68, 0.52, mat)
		canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_add_visual_box(p + Vector3(1.1, 0.02, 0.4), Vector3(1.1, 0.03, 1.9), mat)


func _build_sunset_pier() -> void:
	# Gentle ramp from boardwalk up onto the wooden pier.
	var ramp_body := _add_solid_box(Vector3(0.0, (BOARDWALK_Y + PIER_Y) * 0.5 - 0.05, 47.6), Vector3(5.2, 0.12, 3.0), _mat_wood, true)
	ramp_body.rotation_degrees.x = -5.8

	# Main wooden ocean pier stretching out over the turquoise water.
	_add_solid_box(Vector3(0.0, PIER_Y - 0.07, 59.0), Vector3(5.4, 0.14, 21.0), _mat_wood, true)

	# Cedar pilings anchoring the pier into the sea + bollards + evening lanterns.
	for pz in [50.0, 56.0, 62.0, 68.2]:
		for px in [-2.35, 2.35]:
			_add_cylinder_mesh(Vector3(px, PIER_Y - 1.55, pz), 0.16, 0.19, 3.2, _mat_wood_dark)
			_add_solid_box(Vector3(px, PIER_Y + 0.34, pz), Vector3(0.24, 0.68, 0.24), _mat_wood_dark, true)
		if pz >= 56.0:
			_add_lantern_post(Vector3(-2.35, PIER_Y, pz))
			_add_lantern_post(Vector3(2.35, PIER_Y, pz))

	# Scenic wooden lookout bench at the tip of the pier facing the open ocean.
	_add_bench(Vector3(0.0, PIER_Y, 67.2), 0.0)
	_add_resort_light(Vector3(0.0, PIER_Y + 2.5, 65.5), 14.5)
	_build_pier_ladder()


func _build_pier_ladder() -> void:
	var lx := 2.72
	var lz := 64.5
	for dz in [-0.26, 0.26]:
		_add_cylinder_mesh(Vector3(lx, 0.05, lz + dz), 0.028, 0.028, 2.05, _mat_chrome)
		var top_bar := _add_cylinder_mesh(Vector3(lx - 0.20, PIER_Y + 0.45, lz + dz), 0.026, 0.026, 0.44, _mat_chrome)
		top_bar.rotation_degrees.z = 90.0
	for ry in [-0.72, -0.36, 0.0, 0.36]:
		var rung := _add_cylinder_mesh(Vector3(lx + 0.02, ry, lz), 0.022, 0.022, 0.52, _mat_chrome)
		rung.rotation_degrees.x = 90.0


func _build_ocean_coral_reef() -> void:
	var mat_lavender := _make_mat(Color(0.68, 0.46, 0.88), 0.65)
	var mat_kelp := _make_mat(Color(0.16, 0.56, 0.34), 0.72)
	var reef_spots := [
		Vector3(10.5, SEABED_Y, 61.0),
		Vector3(-10.0, SEABED_Y, 60.0),
		Vector3(16.5, SEABED_Y, 66.5),
		Vector3(-15.5, SEABED_Y, 66.0),
		Vector3(2.8, SEABED_Y, 73.2),
		Vector3(-4.2, SEABED_Y, 72.8),
		Vector3(22.0, SEABED_Y, 59.5),
		Vector3(-22.0, SEABED_Y, 60.2),
	]
	var coral_mats := [_mat_coral, _mat_aqua, _mat_yellow, mat_lavender]
	for idx in range(reef_spots.size()):
		var base: Vector3 = reef_spots[idx]
		# Sandy reef boulder base.
		var rock := _add_sphere_mesh(base + Vector3(0.0, 0.16, 0.0), 0.62, _mat_stone)
		rock.scale = Vector3(1.35, 0.52, 1.15)
		# Colorful brain coral domes & coral tubes.
		var cmat_a: StandardMaterial3D = coral_mats[idx % coral_mats.size()]
		var cmat_b: StandardMaterial3D = coral_mats[(idx + 1) % coral_mats.size()]
		_add_sphere_mesh(base + Vector3(-0.28, 0.42, 0.14), 0.28, cmat_a)
		for tube_i in range(3):
			var angle := float(tube_i) * 2.1 + float(idx)
			var tube := _add_cylinder_mesh(
				base + Vector3(cos(angle) * 0.34 + 0.18, 0.55, sin(angle) * 0.32),
				0.07, 0.10, 0.68, cmat_b
			)
			tube.rotation_degrees = Vector3(sin(angle) * 14.0, 0.0, cos(angle) * 14.0)
		# Gently swaying sea-kelp ribbons.
		for k in range(2):
			var kelp_pivot := Node3D.new()
			kelp_pivot.position = base + Vector3(-0.45 + float(k) * 0.92, 0.05, -0.25)
			add_child(kelp_pivot)
			var blade_mesh := BoxMesh.new()
			blade_mesh.size = Vector3(0.14, 1.35, 0.04)
			blade_mesh.material = mat_kelp
			var blade := MeshInstance3D.new()
			blade.mesh = blade_mesh
			blade.position = Vector3(0.0, 0.68, 0.0)
			kelp_pivot.add_child(blade)
			_kelp_fronds.append(kelp_pivot)


func _build_palm_trees() -> void:
	var palm_spots := [
		Vector3(-6.2, LAWN_Y, 24.5),
		Vector3(6.2, LAWN_Y, 24.5),
		Vector3(-7.0, BEACH_Y, 34.5),
		Vector3(7.0, BEACH_Y, 34.5),
		Vector3(-17.5, BEACH_Y, 31.0),
		Vector3(17.5, BEACH_Y, 31.0),
		Vector3(-31.5, LAWN_Y, -9.5),
		Vector3(-32.0, LAWN_Y, 6.0),
		Vector3(31.5, LAWN_Y, -12.0),
		Vector3(31.5, LAWN_Y, 10.0),
		Vector3(30.5, BEACH_Y, 36.0),
		Vector3(-30.5, BEACH_Y, 36.5),
	]
	for i in range(palm_spots.size()):
		_add_palm_tree(palm_spots[i], float(i) * 1.15)


func _add_palm_tree(pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)

	# Gently curved segmented trunk + solid base collider.
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.28
	shape.height = 3.2
	col.shape = shape
	col.position = Vector3(0.0, 1.6, 0.0)
	body.add_child(col)
	root.add_child(body)

	var seg_pos := Vector3.ZERO
	for s in range(4):
		var seg_mesh := CylinderMesh.new()
		seg_mesh.top_radius = lerpf(0.24, 0.14, float(s + 1) / 4.0)
		seg_mesh.bottom_radius = lerpf(0.28, 0.16, float(s) / 4.0)
		seg_mesh.height = 1.45
		seg_mesh.radial_segments = 8
		seg_mesh.material = _mat_palm_trunk
		var inst := MeshInstance3D.new()
		inst.mesh = seg_mesh
		inst.position = seg_pos + Vector3(float(s) * 0.12, 0.7, 0.0)
		inst.rotation_degrees.z = -float(s) * 4.5
		root.add_child(inst)
		seg_pos = inst.position + Vector3(0.08, 0.65, 0.0)

	# Palm frond crown.
	var crown := Node3D.new()
	crown.position = seg_pos + Vector3(0.05, 0.1, 0.0)
	root.add_child(crown)
	_palm_crowns.append(crown)

	var frond_mesh := BoxMesh.new()
	frond_mesh.size = Vector3(0.46, 0.06, 2.35)
	frond_mesh.material = _mat_palm_leaf
	for f in range(6):
		var pivot := Node3D.new()
		pivot.rotation.y = float(f) * (TAU / 6.0)
		crown.add_child(pivot)
		var leaf := MeshInstance3D.new()
		leaf.mesh = frond_mesh
		leaf.position = Vector3(0.0, -0.18, 1.05)
		leaf.rotation_degrees.x = 24.0
		pivot.add_child(leaf)


func _add_gateway_arch(pos: Vector3, width: float, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	var half := width * 0.5
	for side in [-half, half]:
		_add_solid_box_to(root, Vector3(side, 1.95, 0.0), Vector3(0.24, 3.9, 0.24), _mat_wood_dark, true)
	var lintel := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(width + 0.7, 0.22, 0.28)
	box.material = _mat_wood_dark
	lintel.mesh = box
	lintel.position = Vector3(0.0, 3.88, 0.0)
	root.add_child(lintel)
	for side in [-half * 0.55, half * 0.55]:
		var bulb := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.095
		sp.height = 0.19
		sp.radial_segments = 10
		sp.rings = 6
		sp.material = _mat_lantern
		bulb.mesh = sp
		bulb.position = Vector3(side, 3.64, 0.0)
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(bulb)


func _add_lantern_post(base_pos: Vector3) -> void:
	_add_solid_box(base_pos + Vector3(0.0, 1.05, 0.0), Vector3(0.14, 2.1, 0.14), _mat_wood_dark, true)
	var bulb := _add_sphere_mesh(base_pos + Vector3(0.0, 2.22, 0.0), 0.11, _mat_lantern)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _add_bench(pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)

	_add_solid_box_to(root, Vector3(0.0, 0.44, 0.0), Vector3(1.85, 0.09, 0.56), _mat_wood, true)
	_add_solid_box_to(root, Vector3(0.0, 0.78, -0.24), Vector3(1.85, 0.42, 0.08), _mat_wood, true)
	for lx in [-0.74, 0.74]:
		_add_solid_box_to(root, Vector3(lx, 0.22, 0.0), Vector3(0.10, 0.44, 0.48), _mat_wood_dark, false)

	var forward := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, yaw)
	_benches.append({
		"seat": pos + Vector3(0.0, 0.86, 0.0),
		"yaw": yaw + PI,
		"stand": pos + forward * 1.15 + Vector3(0.0, 1.08, 0.0),
	})


func _add_resort_light(pos: Vector3, light_range: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = Color(1.0, 0.76, 0.44)
	light.omni_range = light_range
	light.omni_attenuation = 1.35
	light.shadow_enabled = false
	light.light_energy = 0.0
	light.visible = false
	add_child(light)
	_resort_lights.append(light)


func _add_solid_box(pos: Vector3, size: Vector3, mat: Material, with_collision: bool) -> Node3D:
	return _add_solid_box_to(self, pos, size, mat, with_collision)


func _add_solid_box_to(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, with_collision: bool) -> Node3D:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)

	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	body.add_child(inst)

	if with_collision or size.y <= 0.2:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
	return body


func _add_visual_box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	add_child(inst)
	return inst


func _add_cylinder_mesh(pos: Vector3, top_r: float, bot_r: float, h: float, mat: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = h
	mesh.radial_segments = 10
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	add_child(inst)
	return inst


func _add_sphere_mesh(pos: Vector3, r: float, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	mesh.material = mat
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	add_child(inst)
	return inst


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat
