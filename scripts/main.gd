extends Node3D
## Runs the pool encounters, switches between above-water and underwater views,
## and updates the HUD as the player finds and returns lost treasures.

signal encounter_cue_played(cue: StringName)

enum State {
	LOOKING,
	CARRYING,
	RETURNED,
}

const CONTROLS_HINT := "WASD / arrows: swim    Shift / LT: fast    Mouse: look\nCtrl or C: dive    Space: rise    E / X: interact\nTab / Y: journal    Esc / Start: pause"
const PICKUP_PROMPT := "Press E / X to pick up"
const DIVING_BOARD_PROMPT := "Press E / X to climb the diving board"
const LADDER_PROMPT := "Press E / X to climb out of the pool"
const LOUNGER_PROMPT := "Press E / X to rest on the lounger"
const STAND_UP_PROMPT := "Move or press E / Space to stand up"
const FLIP_PROMPT := "Press Space / A to flip!"
const VAULT_PROMPT := "Press Space / A to climb out"
const SCOOTER_MOUNT_PROMPT := "Press E / X to ride the beach scooter"
const SCOOTER_DISMOUNT_PROMPT := "Press E / X to get off scooter    Space / A: hop"
const BENCH_PROMPT := "Press E / X to sit on the bench"
const LEMONADE_PROMPT := "Press E / X for fresh lemonade"
const RADIO_PROMPT := "Press E / X to toggle the radio"
const SHOWER_PROMPT := "Press E / X to toggle the shower"
const PIER_LADDER_PROMPT := "Press E / X to climb onto the pier"
const PADDLE_MOUNT_PROMPT := "Press E / X to ride the paddleboard"
const PADDLE_DISMOUNT_PROMPT := "Press E / X to get off paddleboard"
const RACE_START_PROMPT := "Press E / X to start Scooter Time Trial"
const FISHING_START_PROMPT := "Press E / X to fish from the pier"
const FISHING_WAIT_PROMPT := "Waiting for a nibble... (E or move to stop)"
const FISHING_BITE_DISCOVERY := "A tropical fish is tugging on the line!"
const FISHING_BITE_PROMPT := "Press E / Space to reel in!"
const SHOP_PROMPT := "Press E / X to browse Surf & Shell Kiosk"
const FLAMINGO_MOUNT_PROMPT := "Press E / X to ride the pink flamingo float"
const FLAMINGO_DISMOUNT_PROMPT := "Press E / X to get off flamingo float"
const JET_SKI_MOUNT_PROMPT := "Press E / X to ride the Jet Ski"
const JET_SKI_DISMOUNT_PROMPT := "Press E / X to get off Jet Ski    Space / A: wave hop"
const ISLAND_LADDER_PROMPT := "Press E / X to climb onto Lighthouse Island"
const CAVE_CHEST_PROMPT := "Press E / X to open the Sea Cave Treasure Chest"
const WEATHER_BELL_PROMPT := "Press E / X to ring the Tropical Weather Bell"
const BONFIRE_ROAST_PROMPT := "Press E / X to roast a marshmallow"
const BONFIRE_PUT_AWAY_PROMPT := "Press E / X to put away marshmallow skewer"
const SANDCASTLE_START_PROMPT := "Press E / X to start building a sandcastle"
const SANDCASTLE_TOWER_PROMPT := "Press E / X to add sandcastle towers (1 / 3)"
const SANDCASTLE_CROWN_PROMPT := "Press E / X to crown the royal sandcastle (2 / 3)"
const WATERSLIDE_PROMPT := "Press E / X to ride the Giant Spiral Waterslide"
const GLIDER_LAUNCH_PROMPT := "Press E / X to launch the Tropical Hang Glider"
const GLIDER_FLY_PROMPT := "A/D: steer    Space: rise    Ctrl: dive    E / X: release"
const FIREWORKS_PROMPT := "Press E / X to launch Beach Fireworks Show"
const DANCE_START_PROMPT := "Press E / X to dance on the Sunset Floor"
const DANCE_STOP_PROMPT := "Press E / X or move to stop dancing"
const LADDERS := [
	{"water": Vector3(-5.25, -0.1, 5.8), "deck": Vector3(-6.9, 1.38, 5.8), "yaw": PI * 0.5},
	{"water": Vector3(5.25, -0.1, -6.5), "deck": Vector3(6.9, 1.38, -6.5), "yaw": -PI * 0.5},
]
const LOUNGERS := [
	{"seat": Vector3(-7.95, 0.78, -6.2), "yaw": PI * 0.5, "stand": Vector3(-6.85, 1.38, -6.2)},
	{"seat": Vector3(7.95, 0.78, 8.4), "yaw": -PI * 0.5, "stand": Vector3(6.85, 1.38, 8.4)},
	{"seat": Vector3(7.95, 0.78, -9.2), "yaw": -PI * 0.5, "stand": Vector3(6.85, 1.38, -9.2)},
]
const COMPLETION_DELAY := 1.8
const TITLE_SCENE := "res://scenes/title_screen.tscn"
const SWIMMER_LABELS := {
	&"fish_bracelet": "Girl by the diving board",
	&"red_goggles": "Swimmer on the east deck",
	&"brass_key": "Swimmer on the west edge",
	&"starfish_charm": "Swimmer by the northeast ladder",
	&"painted_shell": "Swimmer by the southeast umbrella",
}
const EPILOGUE_LINES := {
	&"fish_bracelet": "Look at the fairy lights coming on—everyone's staying until the stars come out!",
	&"red_goggles": "With my red goggles back and the water turning gold, I could swim laps all evening.",
	&"brass_key": "Glad everyone found what they dropped—the sunset reflects off the tiles so softly now.",
	&"starfish_charm": "Listen to the evening crickets starting up by the fence. Best afternoon at the pool all summer.",
	&"painted_shell": "The painted seashell shines even warmer in this light—thanks for bringing the whole pool together.",
}
const MEMORIES := [
	{"id": &"deck_walk", "title": "Sunlit deck stroll", "description": "Climb out of the pool via a chrome ladder."},
	{"id": &"lounger_nap", "title": "Poolside lounger rest", "description": "Stretch out and relax on a poolside lounger."},
	{"id": &"board_flip", "title": "Acrobatic dive", "description": "Perform a mid-air flip off the diving board."},
	{"id": &"duck_squeak", "title": "Rubber duck friend", "description": "Nudge the floating yellow rubber duck."},
	{"id": &"hoop_goal", "title": "Beach ball goal", "description": "Push the beach ball into the floating goal hoop."},
	{"id": &"photo_snap", "title": "Sunset photographer", "description": "Take a snapshot in Photo mode."},
	{"id": &"scooter_ride", "title": "Boardwalk cruiser", "description": "Ride the beach scooter around the resort."},
	{"id": &"lemonade_break", "title": "Sunset bar break", "description": "Grab fresh lemonade at the Sunset Terrace Bar."},
	{"id": &"beach_soccer", "title": "Beach soccer star", "description": "Kick the soccer ball into the lawn goal."},
	{"id": &"ocean_paddle", "title": "Ocean explorer", "description": "Cruise the turquoise ocean on the stand-up paddleboard."},
	{"id": &"resort_helper", "title": "Resort friend", "description": "Help Mateo, Sofía, and Capitán Leo recover their lost resort treasures."},
	{"id": &"scooter_champion", "title": "Scooter time-trial racer", "description": "Finish the 6-gate scooter checkpoint circuit around the resort."},
	{"id": &"master_angler", "title": "Pier angler", "description": "Catch a tropical reef fish from the Sunset Pier."},
	{"id": &"flamingo_cruise", "title": "Flamingo captain", "description": "Unlock and ride the giant pink flamingo float on the ocean."},
	{"id": &"wave_jumper", "title": "Ocean wave jumper", "description": "Ride the Jet Ski and launch off a floating ocean wave ramp."},
	{"id": &"lighthouse_explorer", "title": "Lighthouse explorer", "description": "Discover the Bioluminescent Sea Cave chest beneath Lighthouse Island."},
	{"id": &"reef_naturalist", "title": "Reef naturalist", "description": "Spot all 4 marine wonders across the coral reef and sea cave."},
	{"id": &"beach_companion", "title": "Crab companion", "description": "Adopt Coralito the beach crab pet at the Surf & Shell Kiosk."},
	{"id": &"rainbow_chaser", "title": "Rainbow chaser", "description": "Experience a warm tropical sun-shower and ocean rainbow."},
	{"id": &"bonfire_night", "title": "Bonfire night", "description": "Roast a golden marshmallow by the crackling beach bonfire."},
	{"id": &"sandcastle_architect", "title": "Sandcastle architect", "description": "Sculpt a grand 3-stage royal sandcastle on Golden Beach."},
	{"id": &"waterslide_thrill", "title": "Waterslide thrill", "description": "Zoom down the Giant Spiral Resort Waterslide into the ocean."},
	{"id": &"sky_glider", "title": "Sky glider", "description": "Launch the Tropical Hang Glider from Lighthouse Island over the resort."},
	{"id": &"fireworks_show", "title": "Fireworks finale", "description": "Launch a multicolored fireworks show over the Turquoise Ocean."},
	{"id": &"sunset_dancer", "title": "Sunset dancer", "description": "Dance on the illuminated floor beside the Sunset Terrace Bar."},
	{"id": &"all_returned", "title": "Every treasure found", "description": "Return all five lost treasures around the pool."},
]

var _encounters: Array[Dictionary] = []
var _resort_quests: Array[Dictionary] = []
var _completion_pending := false
var _completion_elapsed := 0.0
var _near_diving_board := false
var _was_at_board_surface := false
var _last_deck_prompt_key := ""
var _toast_remaining := 0.0
var _toast_text := ""
var _current_zone := "Pool Courtyard"
var _resort_world: Node
var _scooter_race: Node
var _pier_fishing: Node
var _lighthouse_island: Node
var _marine_life: Node
var _tropical_weather: Node
var _beach_bonfire: Node
var _waterslide: Node
var _hang_glider: Node
var _fireworks: Node
var _dance_floor: Node
var _sandcastle_spots: Array[Node] = []
var _minimap_hud: Control

@onready var _pool_environment: Node3D = $PoolEnvironment
@onready var _pool_atmosphere: Node = $PoolEnvironment/PoolAtmosphere
@onready var _diving_board_zone: Area3D = $DivingBoardZone
@onready var _swimmer: CharacterBody3D = $Swimmer
@onready var _camera_rig: Node3D = $CameraRig
@onready var _environment: Environment = $PoolEnvironment/WorldEnvironment.environment
@onready var _underwater_tint: ColorRect = $HUD/UnderwaterTint
@onready var _controls_label: Label = $HUD/ControlsLabel
@onready var _discovery_label: Label = $HUD/DiscoveryLabel
@onready var _prompt_label: Label = $HUD/PromptLabel
@onready var _progress_label: Label = $HUD/ProgressLabel
@onready var _shells_label: Label = $HUD/ShellsLabel
@onready var _carrying_label: Label = $HUD/CarryingLabel
@onready var _encounter_complete: Control = $HUD/EncounterComplete
@onready var _pickup_audio: AudioStreamPlayer = $EncounterAudio/Pickup
@onready var _return_audio: AudioStreamPlayer = $EncounterAudio/Return
@onready var _complete_audio: AudioStreamPlayer = $EncounterAudio/Complete
@onready var _pause_menu: CanvasLayer = $PauseMenu
@onready var _shop_overlay: CanvasLayer = $ShopOverlay


func _ready() -> void:
	_discovery_label.text = ""
	_prompt_label.text = ""
	_carrying_label.visible = false
	_encounter_complete.visible = false
	for player in [_pickup_audio, _return_audio, _complete_audio]:
		player.tree_exiting.connect(player.stop)
	_register_encounters()
	_diving_board_zone.body_entered.connect(_on_diving_board_entered)
	_diving_board_zone.body_exited.connect(_on_diving_board_exited)
	_encounter_complete.return_to_title_requested.connect(_on_return_to_title_requested)
	_encounter_complete.keep_swimming_requested.connect(_on_keep_swimming_requested)
	_pause_menu.resumed.connect(_on_pause_resumed)
	_pause_menu.photo_mode_changed.connect(_on_photo_mode_changed)
	_pause_menu.photo_saved.connect(_unlock_memory.bind(&"photo_snap"))
	_pause_menu.photo_saved.connect(_on_photo_saved_marine_check)
	_pause_menu.quit_requested.connect($PoolEnvironment/PoolAmbience.quit_game)
	_swimmer.climbed_to_deck.connect(_unlock_memory.bind(&"deck_walk"))
	_swimmer.lounger_rested.connect(_unlock_memory.bind(&"lounger_nap"))
	_swimmer.board_flipped.connect(_unlock_memory.bind(&"board_flip"))
	_swimmer.scooter_mounted.connect(_unlock_memory.bind(&"scooter_ride"))
	_swimmer.ocean_paddled.connect(_unlock_memory.bind(&"ocean_paddle"))
	_swimmer.flamingo_ridden.connect(_unlock_memory.bind(&"flamingo_cruise"))
	_swimmer.wave_ramp_jumped.connect(_on_wave_ramp_jumped)
	_swimmer.waterslide_finished.connect(_on_waterslide_finished)
	_swimmer.hang_glider_launched.connect(_on_hang_glider_launched)
	_shop_overlay.item_purchased.connect(_on_shop_item_purchased)
	SaveGame.changed.connect(_refresh_shells_label)
	$PoolEnvironment/PoolAmbience.preparing_to_quit.connect($Swimmer/SwimmerAudio.stop_cues)
	$PoolEnvironment/PoolAmbience.preparing_to_quit.connect(_stop_encounter_audio)
	encounter_cue_played.connect(PoolMusic.duck_for_cue)
	GameSettings.changed.connect(_apply_hud_preferences)
	var hoop := _pool_environment.get_node_or_null("PoolsideProps/PoolHoop")
	if hoop and hoop.has_signal("goal_scored"):
		hoop.goal_scored.connect(_on_hoop_goal_scored)
	var duck := _pool_environment.get_node_or_null("PoolsideProps/RubberDuck")
	if duck and duck.has_signal("duck_squeaked"):
		duck.duck_squeaked.connect(_unlock_memory.bind(&"duck_squeak"))
	_resort_world = _pool_environment.get_node_or_null("PoolsideProps/ResortWorld")
	if _resort_world and _resort_world.has_method("get_resort_quests"):
		_resort_quests = _resort_world.get_resort_quests()
	if _resort_world and _resort_world.has_method("get_shell_pickups"):
		for sh: Node in _resort_world.get_shell_pickups():
			if sh.has_signal("shell_picked_up"):
				sh.shell_picked_up.connect(_on_shell_picked_up)
	if _resort_world and _resort_world.has_method("get_soccer_ball"):
		var soccer: Node = _resort_world.get_soccer_ball()
		if soccer and soccer.has_signal("soccer_goal_scored"):
			soccer.soccer_goal_scored.connect(_on_soccer_goal_scored)
	if _resort_world and _resort_world.has_method("get_scooter_race"):
		_scooter_race = _resort_world.get_scooter_race()
		if _scooter_race:
			_scooter_race.gate_passed.connect(_on_race_gate_passed)
			_scooter_race.race_finished.connect(_on_race_finished)
	if _resort_world and _resort_world.has_method("get_pier_fishing"):
		_pier_fishing = _resort_world.get_pier_fishing()
		if _pier_fishing:
			_pier_fishing.bite_ready.connect(_on_fishing_bite_ready)
			_pier_fishing.fish_caught.connect(_on_fish_caught)
			_pier_fishing.fishing_stopped.connect(_refresh_active_hud)
	if _resort_world and _resort_world.has_method("get_lighthouse_island"):
		_lighthouse_island = _resort_world.get_lighthouse_island()
	if _resort_world and _resort_world.has_method("get_marine_life"):
		_marine_life = _resort_world.get_marine_life()
		if _marine_life and _marine_life.has_signal("marine_sighted"):
			_marine_life.marine_sighted.connect(_on_marine_sighted)
	if _resort_world and _resort_world.has_method("get_beach_pet"):
		var pet: Node = _resort_world.get_beach_pet()
		if pet and pet.has_method("set_swimmer"):
			pet.set_swimmer(_swimmer)
	if _resort_world and _resort_world.has_method("get_tropical_weather"):
		_tropical_weather = _resort_world.get_tropical_weather()
		if _tropical_weather and _tropical_weather.has_method("set_camera"):
			_tropical_weather.set_camera(_camera_rig.camera)
	if _resort_world and _resort_world.has_method("get_beach_bonfire"):
		_beach_bonfire = _resort_world.get_beach_bonfire()
	if _resort_world and _resort_world.has_method("get_waterslide"):
		_waterslide = _resort_world.get_waterslide()
	if _resort_world and _resort_world.has_method("get_hang_glider"):
		_hang_glider = _resort_world.get_hang_glider()
	if _resort_world and _resort_world.has_method("get_fireworks"):
		_fireworks = _resort_world.get_fireworks()
		if _fireworks and _fireworks.has_signal("rocket_burst"):
			_fireworks.rocket_burst.connect(_on_firework_burst)
	if _resort_world and _resort_world.has_method("get_dance_floor"):
		_dance_floor = _resort_world.get_dance_floor()
	if _resort_world and _resort_world.has_method("get_sandcastle_spots"):
		_sandcastle_spots = _resort_world.get_sandcastle_spots()
	_minimap_hud = Control.new()
	_minimap_hud.set_script(load("res://scripts/ui/minimap_hud.gd"))
	$HUD.add_child(_minimap_hud)
	_minimap_hud.configure(_swimmer, _camera_rig, _resort_world)
	GameSettings.changed.connect(_on_weather_preference_changed)
	_on_weather_preference_changed()
	_restore_saved_state()
	_update_atmosphere(true)
	_apply_hud_preferences()
	_refresh_carrying_label()
	_refresh_progress_label()
	_refresh_shells_label()
	if "--autotest" in OS.get_cmdline_user_args():
		add_child(load("res://tools/autotest.gd").new())
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var underwater: bool = _camera_rig.camera.global_position.y < Water.LEVEL
	_environment.fog_enabled = underwater
	_underwater_tint.visible = underwater
	if _near_diving_board:
		var at_board_surface: bool = _swimmer.is_at_surface() and not _swimmer.is_diving_from_board()
		if at_board_surface != _was_at_board_surface:
			_was_at_board_surface = at_board_surface
			_refresh_active_hud()
	var deck_prompt_key := _current_deck_prompt_key()
	if deck_prompt_key != _last_deck_prompt_key:
		_last_deck_prompt_key = deck_prompt_key
		_refresh_active_hud()
	if _pier_fishing and _pier_fishing.is_fishing() and not _pier_fishing.is_player_near_stand(_swimmer):
		_pier_fishing.stop_fishing()
	if _scooter_race and _scooter_race.is_active() and _toast_remaining <= 0.0:
		_discovery_label.text = Locale.fmt("Scooter Race: %.1fs · Gate %d / %d", [
			_scooter_race.get_elapsed(),
			_scooter_race.get_gate_index() + 1,
			_scooter_race.get_total_gates(),
		])
	if _marine_life and _marine_life.has_method("check_sightings"):
		_marine_life.check_sightings(_swimmer.global_position)
	if _resort_world and _resort_world.has_method("get_zone_for_position"):
		var zone := String(_resort_world.get_zone_for_position(_swimmer.global_position))
		if zone != _current_zone:
			_current_zone = zone
			if zone != "Pool Courtyard":
				show_toast(Locale.t(zone), 2.2)
	if _toast_remaining > 0.0:
		_toast_remaining = maxf(0.0, _toast_remaining - delta)
		if _toast_remaining == 0.0:
			_toast_text = ""
			_refresh_active_hud()
	if _completion_pending:
		_completion_elapsed += delta
		if _completion_elapsed >= COMPLETION_DELAY:
			_completion_pending = false
			_open_encounter_complete()


func _unhandled_input(event: InputEvent) -> void:
	if _encounter_complete.visible:
		return
	if event.is_action_pressed("toggle_minimap", false):
		GameSettings.set_preference("minimap_enabled", not GameSettings.minimap_enabled)
		get_viewport().set_input_as_handled()
		return
	if _pier_fishing and _pier_fishing.is_fishing() and _pier_fishing.has_bite() and event.is_action_pressed("rise", false):
		_pier_fishing.reel_in()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact", false):
		if _pier_fishing and _pier_fishing.is_fishing():
			_pier_fishing.reel_in()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		for enc in _encounters:
			var item: LostItem = enc["item"]
			if enc["state"] == State.LOOKING and enc["near_item"] and not item.is_collected():
				_pick_up_item(enc)
				get_viewport().set_input_as_handled()
				return
		for enc in _encounters:
			var owner: PoolsideOwner = enc["owner"]
			if enc["state"] == State.CARRYING and owner.is_swimmer_engaged_at_surface():
				_return_item(enc)
				get_viewport().set_input_as_handled()
				return
		for rq in _resort_quests:
			var r_item: Node = rq["item"]
			if int(rq["state"]) == State.LOOKING and r_item.is_player_near(_swimmer) and not r_item.is_collected():
				_pick_up_resort_item(rq)
				get_viewport().set_input_as_handled()
				return
		for rq in _resort_quests:
			var r_npc: Node = rq["npc"]
			if int(rq["state"]) == State.CARRYING and r_npc.is_player_engaged(_swimmer):
				_return_resort_item(rq)
				get_viewport().set_input_as_handled()
				return
		if _swimmer.is_resting_on_lounger():
			_swimmer.stand_up_from_lounger()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.is_sitting_on_bench():
			_swimmer.stand_up_from_bench()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.is_riding_scooter():
			if _is_near_race_starter() and (_scooter_race == null or not _scooter_race.is_active()):
				start_scooter_time_trial()
				get_viewport().set_input_as_handled()
				return
			_swimmer.dismount_scooter()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.has_method("is_riding_paddleboard") and bool(_swimmer.is_riding_paddleboard()):
			_swimmer.dismount_paddleboard()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.has_method("is_riding_flamingo") and bool(_swimmer.is_riding_flamingo()):
			_swimmer.dismount_flamingo_float()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.has_method("is_riding_jet_ski") and bool(_swimmer.is_riding_jet_ski()):
			_swimmer.dismount_jet_ski()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.has_method("is_hang_gliding") and bool(_swimmer.is_hang_gliding()):
			_swimmer.release_hang_glider()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _swimmer.has_method("is_dancing") and bool(_swimmer.is_dancing()):
			_swimmer.stop_dancing()
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_cave_chest():
			_open_cave_chest()
			get_viewport().set_input_as_handled()
			return
		if _can_use_diving_board():
			_swimmer.start_diving_board_jump()
			_was_at_board_surface = false
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		var ladder := _nearby_ladder()
		if not ladder.is_empty():
			_swimmer.start_ladder_climb(ladder["deck"], float(ladder["yaw"]))
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		var pier_ladder := _nearby_pier_ladder()
		if not pier_ladder.is_empty():
			_swimmer.start_ladder_climb(pier_ladder["deck"], float(pier_ladder["yaw"]))
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		var island_ladder := _nearby_island_ladder()
		if not island_ladder.is_empty():
			_swimmer.start_ladder_climb(island_ladder["deck"], float(island_ladder["yaw"]))
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_jet_ski():
			_swimmer.mount_jet_ski(_resort_world.get_jet_ski())
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_paddleboard():
			_swimmer.mount_paddleboard(_resort_world.get_paddleboard())
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_flamingo_float():
			_swimmer.mount_flamingo_float(_resort_world.get_flamingo_float())
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_shop():
			_shop_overlay.open_shop()
			get_viewport().set_input_as_handled()
			return
		if _is_near_race_starter() and (_scooter_race == null or not _scooter_race.is_active()):
			start_scooter_time_trial()
			get_viewport().set_input_as_handled()
			return
		if _is_near_fishing_stand():
			_pier_fishing.start_fishing()
			_play_encounter_cue(_pickup_audio, &"cast")
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		var lounger := _nearby_lounger()
		if not lounger.is_empty():
			_swimmer.start_lounger_rest(lounger["seat"], float(lounger["yaw"]), lounger["stand"])
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_scooter():
			_swimmer.mount_scooter(_resort_world.get_scooter())
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_lemonade():
			interact_lemonade()
			get_viewport().set_input_as_handled()
			return
		if _is_near_radio():
			interact_radio()
			get_viewport().set_input_as_handled()
			return
		if _is_near_shower():
			interact_shower()
			get_viewport().set_input_as_handled()
			return
		if _is_near_weather_bell():
			interact_weather_bell()
			get_viewport().set_input_as_handled()
			return
		if _is_near_bonfire():
			interact_bonfire()
			get_viewport().set_input_as_handled()
			return
		if _is_near_waterslide():
			if _swimmer.start_waterslide_ride(_waterslide):
				_play_encounter_cue(_pickup_audio, &"waterslide_start")
				show_toast(Locale.t("Whoosh! Down the Giant Spiral Waterslide!"), 2.4)
				_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_hang_glider():
			_swimmer.launch_hang_glider(_hang_glider)
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return
		if _is_near_fireworks():
			interact_fireworks()
			get_viewport().set_input_as_handled()
			return
		if _is_on_dance_floor():
			interact_dance_floor()
			get_viewport().set_input_as_handled()
			return
		var castle := _nearby_sandcastle()
		if castle != null:
			interact_sandcastle(castle)
			get_viewport().set_input_as_handled()
			return
		var bench := _nearby_bench()
		if not bench.is_empty():
			_swimmer.start_bench_sit(bench["seat"], float(bench["yaw"]), bench["stand"])
			_refresh_active_hud()
			get_viewport().set_input_as_handled()
			return


func get_encounter_state(encounter_id: StringName) -> State:
	for enc in _encounters:
		if enc["id"] == encounter_id:
			return enc["state"]
	return State.LOOKING


func get_returned_count() -> int:
	var count := 0
	for enc in _encounters:
		if enc["state"] == State.RETURNED:
			count += 1
	return count


func get_total_encounters() -> int:
	return _encounters.size()


func get_journal_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for enc in _encounters:
		var id: StringName = enc["id"]
		var item: LostItem = enc["item"]
		var owner: PoolsideOwner = enc["owner"]
		var state_name := "looking"
		if enc["state"] == State.CARRYING:
			state_name = "carrying"
		elif enc["state"] == State.RETURNED:
			state_name = "returned"
		entries.append({
			"id": id,
			"swimmer_label": SWIMMER_LABELS.get(id, "Poolside swimmer"),
			"item_name": item.item_name,
			"state": state_name,
			"met": bool(enc["met"]),
			"hint": owner.dialogue.hint_line if owner.dialogue else "",
		})
	return entries


func get_resort_journal_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for rq in _resort_quests:
		var npc: Node = rq["npc"]
		var st := int(rq["state"])
		var state_name := "returned" if st == State.RETURNED else ("carrying" if st == State.CARRYING else "looking")
		entries.append({
			"id": rq["id"],
			"swimmer_label": npc.npc_label,
			"item_name": npc.item_name,
			"state": state_name,
			"met": npc.is_met(),
			"hint": npc.hint_line,
		})
	return entries


func get_resort_records() -> Array[Dictionary]:
	var best_time := SaveGame.get_best_scooter_time()
	var race_badge := ("%.2fs" % best_time) if best_time > 0.0 else Locale.t("Not yet")
	var race_note := Locale.t("Start at the RACE post outside the South Gate and clear all 6 glowing gates.")
	var goals := SaveGame.get_soccer_goals()
	var caught := SaveGame.get_caught_fish()
	var species_names: PackedStringArray = []
	if _pier_fishing:
		for sp in _pier_fishing.FISH_SPECIES:
			if SaveGame.has_caught_fish(sp["id"]):
				species_names.append(Locale.t(String(sp["name"])))
	var fish_note := (", ".join(species_names)) if not species_names.is_empty() else Locale.t("Cast a bamboo rod near the tip of the Sunset Pier.")
	var marine_seen := SaveGame.get_marine_sightings()
	var marine_names: PackedStringArray = []
	if _marine_life:
		for mw in _marine_life.MARINE_WONDERS:
			if SaveGame.has_marine_sighting(mw["id"]):
				marine_names.append(Locale.t(String(mw["name"])))
	var marine_note := (", ".join(marine_names)) if not marine_names.is_empty() else Locale.t("Dive the coral reef and sea cave to spot 4 marine wonders.")
	return [
		{
			"title": "Scooter Time Trial",
			"badge": race_badge,
			"color": Color(0.58, 0.95, 0.72) if best_time > 0.0 else Color(0.62, 0.74, 0.78),
			"note": race_note,
		},
		{
			"title": "Beach Soccer Scoreboard",
			"badge": Locale.fmt("Goals: %d", [goals]),
			"color": Color(0.58, 0.95, 0.72) if goals > 0 else Color(0.62, 0.74, 0.78),
			"note": Locale.t("Kick the beach soccer ball into the southwest lawn goal."),
		},
		{
			"title": "Sunset Pier Tropical Fish",
			"badge": "%d / 5" % caught.size(),
			"color": Color(0.58, 0.95, 0.72) if not caught.is_empty() else Color(0.62, 0.74, 0.78),
			"note": fish_note,
		},
		{
			"title": "Marine Reef Life",
			"badge": "%d / 4" % marine_seen.size(),
			"color": Color(0.58, 0.95, 0.72) if not marine_seen.is_empty() else Color(0.62, 0.74, 0.78),
			"note": marine_note,
		},
	]


func get_resort_returned_count() -> int:
	var count := 0
	for rq in _resort_quests:
		if int(rq["state"]) == State.RETURNED:
			count += 1
	return count


func is_carrying_bracelet() -> bool:
	return get_encounter_state(&"fish_bracelet") == State.CARRYING


func is_bracelet_returned() -> bool:
	return get_encounter_state(&"fish_bracelet") == State.RETURNED


func _register_encounters() -> void:
	var owners_by_id: Dictionary[StringName, PoolsideOwner] = {}
	for child in _pool_environment.get_children():
		if child is PoolsideOwner and child.encounter_id != &"":
			owners_by_id[child.encounter_id] = child
			DialogueReader.validate(child.dialogue, child.name)

	for child in get_children():
		if child is LostItem and child.encounter_id != &"" and owners_by_id.has(child.encounter_id):
			var owner: PoolsideOwner = owners_by_id[child.encounter_id]
			var enc := {
				"id": child.encounter_id,
				"item": child,
				"owner": owner,
				"state": State.LOOKING,
				"near_item": false,
				"met": false,
			}
			_encounters.append(enc)
			child.swimmer_approached.connect(_on_item_approached.bind(enc))
			child.swimmer_left.connect(_on_item_left.bind(enc))
			owner.swimmer_engaged_at_surface.connect(_on_owner_engaged_at_surface.bind(enc))
			owner.swimmer_disengaged.connect(_on_owner_disengaged.bind(enc))


func _restore_saved_state() -> void:
	if SaveGame.consume_load_mode() != SaveGame.LoadMode.CONTINUE:
		SaveGame.clear_save()
		if _resort_world and _resort_world.has_method("update_soccer_scoreboard"):
			_resort_world.update_soccer_scoreboard(0)
		return
	if _resort_world and _resort_world.has_method("get_soccer_ball"):
		var soccer: Node = _resort_world.get_soccer_ball()
		if soccer and soccer.has_method("set_goals"):
			soccer.set_goals(SaveGame.get_soccer_goals())
	if _resort_world and _resort_world.has_method("update_soccer_scoreboard"):
		_resort_world.update_soccer_scoreboard(SaveGame.get_soccer_goals())
	if _resort_world and _resort_world.has_method("get_shell_pickups"):
		for sh: Node in _resort_world.get_shell_pickups():
			if SaveGame.is_shell_collected(sh.shell_id):
				sh.restore_collected()
	if _resort_world and _resort_world.has_method("refresh_shop_unlocks"):
		_resort_world.refresh_shop_unlocks()
	if _lighthouse_island and SaveGame.is_cave_chest_opened() and _lighthouse_island.has_method("restore_chest_opened"):
		_lighthouse_island.restore_chest_opened()
	for enc in _encounters:
		var item: LostItem = enc["item"]
		var owner: PoolsideOwner = enc["owner"]
		match SaveGame.get_encounter_state(enc["id"]):
			"carrying":
				enc["state"] = State.CARRYING
				enc["met"] = true
				item.restore_collected()
			"returned":
				enc["state"] = State.RETURNED
				enc["met"] = true
				item.restore_collected()
				owner.restore_returned()
	for rq in _resort_quests:
		var r_item: Node = rq["item"]
		var r_npc: Node = rq["npc"]
		match SaveGame.get_resort_quest_state(rq["id"]):
			"carrying":
				rq["state"] = State.CARRYING
				r_npc.mark_met()
				r_item.restore_collected()
			"returned":
				rq["state"] = State.RETURNED
				r_npc.restore_returned()
				r_item.restore_collected()


func _pick_up_item(enc: Dictionary) -> void:
	var item: LostItem = enc["item"]
	enc["state"] = State.CARRYING
	enc["near_item"] = false
	item.collect()
	SaveGame.set_encounter_state(enc["id"], "carrying")
	_refresh_carrying_label()
	_refresh_active_hud()
	_play_encounter_cue(_pickup_audio, &"pickup")


func _return_item(enc: Dictionary) -> void:
	if enc["state"] != State.CARRYING:
		return
	var owner: PoolsideOwner = enc["owner"]
	enc["state"] = State.RETURNED
	SaveGame.set_encounter_state(enc["id"], "returned")
	_refresh_carrying_label()
	_refresh_progress_label()
	_update_atmosphere(false)
	_prompt_label.text = ""
	_discovery_label.text = Locale.t(DialogueReader.line_for_handover(owner.dialogue))
	owner.show_item_returned()
	_play_encounter_cue(_return_audio, &"return")
	if get_returned_count() == _encounters.size():
		SaveGame.unlock_memory(&"all_returned")
		if _encounters.size() > 1:
			_encounter_complete.configure(
				"All treasures returned",
				"You returned all lost treasures to the swimmers by the pool."
			)
		_completion_pending = true
		_completion_elapsed = 0.0


func _open_encounter_complete() -> void:
	_swimmer.controls_enabled = false
	_controls_label.visible = false
	_encounter_complete.open()
	_play_encounter_cue(_complete_audio, &"complete")


func _play_encounter_cue(player: AudioStreamPlayer, cue: StringName) -> void:
	player.play()
	encounter_cue_played.emit(cue)


func _stop_encounter_audio() -> void:
	for enc in _encounters:
		var item: LostItem = enc["item"]
		item.stop_cues()
	for rq in _resort_quests:
		var r_item: Node = rq["item"]
		if r_item and r_item.has_method("stop_cues"):
			r_item.stop_cues()
	_pickup_audio.stop()
	_return_audio.stop()
	_complete_audio.stop()


func _pick_up_resort_item(rq: Dictionary) -> void:
	var r_item: Node = rq["item"]
	rq["state"] = State.CARRYING
	r_item.collect()
	SaveGame.set_resort_quest_state(rq["id"], "carrying")
	_refresh_carrying_label()
	_refresh_active_hud()
	_play_encounter_cue(_pickup_audio, &"resort_pickup")


func _return_resort_item(rq: Dictionary) -> void:
	if int(rq["state"]) != State.CARRYING:
		return
	var r_npc: Node = rq["npc"]
	rq["state"] = State.RETURNED
	SaveGame.set_resort_quest_state(rq["id"], "returned")
	SaveGame.add_shells(5)
	r_npc.show_item_returned()
	_refresh_carrying_label()
	_play_encounter_cue(_return_audio, &"resort_return")
	show_toast(Locale.t(r_npc.thank_line), 3.0)
	if get_resort_returned_count() == _resort_quests.size() and not _resort_quests.is_empty():
		_unlock_memory(&"resort_helper")


func _refresh_carrying_label() -> void:
	var carried: PackedStringArray = []
	for enc in _encounters:
		if enc["state"] == State.CARRYING:
			var item: LostItem = enc["item"]
			carried.append(Locale.t(item.item_name))
	for rq in _resort_quests:
		if int(rq["state"]) == State.CARRYING:
			var r_item: Node = rq["item"]
			carried.append(Locale.t(r_item.item_name))
	if carried.is_empty():
		_carrying_label.visible = false
	else:
		_carrying_label.text = Locale.fmt("Carrying: %s", [", ".join(carried)])
		_carrying_label.visible = true


func _refresh_progress_label() -> void:
	if _encounters.size() <= 1:
		_progress_label.visible = false
		return
	_progress_label.text = Locale.fmt("Returned: %d / %d", [get_returned_count(), _encounters.size()])
	_progress_label.visible = true


func _refresh_shells_label() -> void:
	if _shells_label:
		_shells_label.text = Locale.fmt("Shells: %d", [SaveGame.get_shells()])


func _apply_hud_preferences() -> void:
	var s := GameSettings.text_scale
	_discovery_label.add_theme_font_size_override("font_size", roundi(26.0 * s))
	_prompt_label.add_theme_font_size_override("font_size", roundi(20.0 * s))
	_progress_label.add_theme_font_size_override("font_size", roundi(20.0 * s))
	if _shells_label:
		_shells_label.add_theme_font_size_override("font_size", roundi(18.0 * s))
	_carrying_label.add_theme_font_size_override("font_size", roundi(20.0 * s))
	_controls_label.add_theme_font_size_override("font_size", roundi(16.0 * s))
	_controls_label.text = Locale.t(CONTROLS_HINT)
	_refresh_carrying_label()
	_refresh_progress_label()
	_refresh_shells_label()
	_refresh_active_hud()


func _update_atmosphere(immediate: bool) -> void:
	if _pool_atmosphere == null or _encounters.is_empty():
		return
	var ratio := float(get_returned_count()) / float(_encounters.size())
	_pool_atmosphere.set_progress(ratio, immediate)


func _refresh_active_hud() -> void:
	for enc in _encounters:
		var owner: PoolsideOwner = enc["owner"]
		if owner.is_swimmer_engaged_at_surface():
			var item: LostItem = enc["item"]
			if enc["state"] == State.RETURNED and not _completion_pending and not _encounters.is_empty() and get_returned_count() == _encounters.size() and EPILOGUE_LINES.has(enc["id"]):
				_discovery_label.text = Locale.t(String(EPILOGUE_LINES[enc["id"]]))
			else:
				_discovery_label.text = Locale.t(DialogueReader.line_for_surface_approach(owner.dialogue, int(enc["state"])))
			_prompt_label.text = Locale.t(item.handover_prompt) if enc["state"] == State.CARRYING else ""
			return
	for enc in _encounters:
		var item: LostItem = enc["item"]
		if enc["near_item"] and enc["state"] == State.LOOKING and not item.is_collected():
			_discovery_label.text = Locale.t(item.description)
			_prompt_label.text = Locale.t(PICKUP_PROMPT)
			return
	for rq in _resort_quests:
		var r_item: Node = rq["item"]
		if int(rq["state"]) == State.LOOKING and r_item.is_player_near(_swimmer) and not r_item.is_collected():
			_discovery_label.text = Locale.t(r_item.description)
			_prompt_label.text = Locale.t(PICKUP_PROMPT)
			return
	for rq in _resort_quests:
		var r_npc: Node = rq["npc"]
		if r_npc.is_player_engaged(_swimmer):
			r_npc.mark_met()
			var st := int(rq["state"])
			if st == State.CARRYING:
				_discovery_label.text = Locale.t(r_npc.line_for_state(st))
				_prompt_label.text = Locale.t(r_npc.handover_prompt)
				return
			# When not carrying their item, show their greeting line unless a closer bar prop prompt also needs _prompt_label.
			if _toast_remaining <= 0.0:
				_discovery_label.text = Locale.t(r_npc.line_for_state(st))
			var sub_prompt := _non_quest_prompt_text()
			_prompt_label.text = sub_prompt
			if sub_prompt == "":
				return
	if _swimmer.is_airborne_from_board() and not _swimmer.has_board_flipped():
		_discovery_label.text = ""
		_prompt_label.text = Locale.t(FLIP_PROMPT)
		return
	if _swimmer.is_resting_on_lounger() or _swimmer.is_sitting_on_bench():
		_discovery_label.text = ""
		_prompt_label.text = Locale.t(STAND_UP_PROMPT)
		return
	if _pier_fishing and _pier_fishing.is_fishing():
		_discovery_label.text = Locale.t(FISHING_BITE_DISCOVERY) if _pier_fishing.has_bite() else ""
		_prompt_label.text = Locale.t(FISHING_BITE_PROMPT if _pier_fishing.has_bite() else FISHING_WAIT_PROMPT)
		return
	if _swimmer.is_riding_scooter():
		if _toast_remaining > 0.0:
			_discovery_label.text = _toast_text
		elif not (_scooter_race and _scooter_race.is_active()):
			_discovery_label.text = ""
		_prompt_label.text = Locale.t(RACE_START_PROMPT if (_is_near_race_starter() and (_scooter_race == null or not _scooter_race.is_active())) else SCOOTER_DISMOUNT_PROMPT)
		return
	if _swimmer.has_method("is_riding_paddleboard") and bool(_swimmer.is_riding_paddleboard()):
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(PADDLE_DISMOUNT_PROMPT)
		return
	if _swimmer.has_method("is_riding_flamingo") and bool(_swimmer.is_riding_flamingo()):
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(FLAMINGO_DISMOUNT_PROMPT)
		return
	if _swimmer.has_method("is_riding_jet_ski") and bool(_swimmer.is_riding_jet_ski()):
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(JET_SKI_DISMOUNT_PROMPT)
		return
	if _is_near_cave_chest():
		_discovery_label.text = Locale.t("A sunken captain's chest glowing inside the sea cave!")
		_prompt_label.text = Locale.t(CAVE_CHEST_PROMPT)
		return
	if _can_use_diving_board():
		_discovery_label.text = ""
		_prompt_label.text = Locale.t(DIVING_BOARD_PROMPT)
		return
	if not _nearby_ladder().is_empty():
		_discovery_label.text = ""
		_prompt_label.text = Locale.t(LADDER_PROMPT)
		return
	if not _nearby_pier_ladder().is_empty():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(PIER_LADDER_PROMPT)
		return
	if not _nearby_island_ladder().is_empty():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(ISLAND_LADDER_PROMPT)
		return
	if _is_near_jet_ski():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(JET_SKI_MOUNT_PROMPT)
		return
	if _is_near_paddleboard():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(PADDLE_MOUNT_PROMPT)
		return
	if _is_near_flamingo_float():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(FLAMINGO_MOUNT_PROMPT)
		return
	if _is_near_shop():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(SHOP_PROMPT)
		return
	if _is_near_race_starter() and (_scooter_race == null or not _scooter_race.is_active()):
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(RACE_START_PROMPT)
		return
	if _is_near_fishing_stand():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(FISHING_START_PROMPT)
		return
	if not _nearby_lounger().is_empty():
		_discovery_label.text = ""
		_prompt_label.text = Locale.t(LOUNGER_PROMPT)
		return
	if _is_near_scooter():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(SCOOTER_MOUNT_PROMPT)
		return
	if _is_near_lemonade():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(LEMONADE_PROMPT)
		return
	if _is_near_radio():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(RADIO_PROMPT)
		return
	if _is_near_shower():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(SHOWER_PROMPT)
		return
	if not _nearby_bench().is_empty():
		_discovery_label.text = _toast_text if _toast_remaining > 0.0 else ""
		_prompt_label.text = Locale.t(BENCH_PROMPT)
		return
	if _swimmer.has_method("can_vault_pool_edge") and bool(_swimmer.can_vault_pool_edge()):
		_discovery_label.text = ""
		_prompt_label.text = Locale.t(VAULT_PROMPT)
		return
	if _toast_remaining > 0.0 and _toast_text != "":
		_discovery_label.text = _toast_text
		_prompt_label.text = ""
		return
	_discovery_label.text = ""
	_prompt_label.text = ""


func show_toast(message: String, duration: float = 2.4) -> void:
	_toast_text = message
	_toast_remaining = duration
	_refresh_active_hud()


func _on_hoop_goal_scored(total_goals: int) -> void:
	SaveGame.unlock_memory(&"hoop_goal")
	show_toast(Locale.fmt("Nice shot! Goals: %d", [total_goals]))


func _on_soccer_goal_scored(total_goals: int) -> void:
	SaveGame.unlock_memory(&"beach_soccer")
	SaveGame.add_shells(2)
	if _resort_world and _resort_world.has_method("update_soccer_scoreboard"):
		_resort_world.update_soccer_scoreboard(total_goals)
	show_toast(Locale.fmt("GOAL! Beach soccer: %d (+2 shells)", [total_goals]))


func start_scooter_time_trial() -> void:
	if _scooter_race == null or _resort_world == null:
		return
	if not _swimmer.is_riding_scooter():
		var scooter: Node3D = _resort_world.get_scooter()
		if scooter:
			scooter.global_position = Vector3(2.0, 0.34, 24.5)
			scooter.rotation.y = PI
			_swimmer.mount_scooter(scooter)
	_scooter_race.start_race(_swimmer)
	_play_encounter_cue(_pickup_audio, &"race_start")
	_refresh_active_hud()


func _on_race_gate_passed(_gate_num: int, _total_gates: int) -> void:
	_play_encounter_cue(_pickup_audio, &"race_gate")


func _on_race_finished(elapsed_seconds: float, is_new_record: bool) -> void:
	_unlock_memory(&"scooter_champion")
	SaveGame.add_shells(3)
	_play_encounter_cue(_return_audio, &"race_finish")
	var msg := "New Scooter Record! %.2fs (+3 shells)" if is_new_record else "Scooter Race finished: %.2fs (+3 shells)"
	show_toast(Locale.fmt(msg, [elapsed_seconds]), 3.2)


func _on_fishing_bite_ready() -> void:
	_play_encounter_cue(_pickup_audio, &"fish_bite")
	_refresh_active_hud()


func _on_fish_caught(_fish_id: StringName, fish_name: String, is_new_species: bool) -> void:
	_unlock_memory(&"master_angler")
	SaveGame.add_shells(2)
	_play_encounter_cue(_return_audio, &"fish_caught")
	var tmpl := "Caught %s! (New species! +2 shells)" if is_new_species else "Caught %s! (+2 shells)"
	show_toast(Locale.fmt(tmpl, [Locale.t(fish_name)]), 3.0)
	_refresh_active_hud()


func _on_shell_picked_up(_shell_id: StringName) -> void:
	_play_encounter_cue(_pickup_audio, &"shell_pickup")
	show_toast(Locale.fmt("+1 Sea Shell (Total: %d)", [SaveGame.get_shells()]), 1.6)


func _on_shop_item_purchased(item_id: StringName) -> void:
	_play_encounter_cue(_return_audio, &"shop_buy")
	if item_id == &"crab_pet":
		_unlock_memory(&"beach_companion")
		show_toast(Locale.t("Coralito the Beach Crab joined you!"), 2.8)


func _on_wave_ramp_jumped() -> void:
	_unlock_memory(&"wave_jumper")
	_play_encounter_cue(_pickup_audio, &"wave_jump")
	show_toast(Locale.t("Big air off the ocean wave ramp!"), 2.2)


func _on_waterslide_finished() -> void:
	_unlock_memory(&"waterslide_thrill")
	if _waterslide and _waterslide.has_method("mark_ridden") and bool(_waterslide.mark_ridden()):
		SaveGame.add_shells(2)
		_play_encounter_cue(_return_audio, &"waterslide_splash")
		show_toast(Locale.t("Splashdown off the Giant Waterslide! (+2 shells)"), 2.8)
	else:
		show_toast(Locale.t("Splashdown off the Giant Waterslide!"), 2.2)


func _on_hang_glider_launched() -> void:
	_unlock_memory(&"sky_glider")
	_play_encounter_cue(_pickup_audio, &"glider_launch")
	if _hang_glider and _hang_glider.has_method("mark_flown") and bool(_hang_glider.mark_flown()):
		SaveGame.add_shells(3)
		show_toast(Locale.t("Soaring over the resort on the Tropical Hang Glider! (+3 shells)"), 3.0)
	else:
		show_toast(Locale.t("Soaring over the resort on the Tropical Hang Glider!"), 2.4)


func _on_firework_burst() -> void:
	_play_encounter_cue(_pickup_audio, &"firework_burst")


func interact_fireworks() -> void:
	if _fireworks == null or not _fireworks.has_method("trigger_show"):
		return
	_fireworks.trigger_show()
	_unlock_memory(&"fireworks_show")
	if _fireworks.has_method("mark_launched") and bool(_fireworks.mark_launched()):
		SaveGame.add_shells(2)
		show_toast(Locale.t("Beach Fireworks Show launched over the ocean! (+2 shells)"), 3.0)
	else:
		show_toast(Locale.t("Beach Fireworks Show launched over the ocean!"), 2.4)
	_refresh_active_hud()


func interact_dance_floor() -> void:
	if _dance_floor == null or not _swimmer.has_method("start_dancing"):
		return
	if _swimmer.start_dancing(_dance_floor):
		_unlock_memory(&"sunset_dancer")
		_play_encounter_cue(_return_audio, &"dance_party")
		if _dance_floor.has_method("mark_danced") and bool(_dance_floor.mark_danced()):
			SaveGame.add_shells(2)
			show_toast(Locale.t("Grooving on the Sunset Bar Dance Floor! (+2 shells)"), 2.8)
		else:
			show_toast(Locale.t("Grooving on the Sunset Bar Dance Floor!"), 2.2)
		_refresh_active_hud()


func _on_marine_sighted(_wonder_id: StringName, wonder_name: String) -> void:
	SaveGame.add_shells(2)
	_play_encounter_cue(_pickup_audio, &"marine_sight")
	show_toast(Locale.fmt("Marine Sighting: %s! (+2 shells)", [Locale.t(wonder_name)]), 2.8)
	if SaveGame.get_marine_sightings().size() >= 4:
		_unlock_memory(&"reef_naturalist")


func _on_photo_saved_marine_check() -> void:
	if _marine_life and _marine_life.has_method("check_photo_sightings"):
		_marine_life.check_photo_sightings(_camera_rig.camera.global_position)


func _open_cave_chest() -> void:
	if _lighthouse_island == null or not _lighthouse_island.open_treasure_chest():
		return
	SaveGame.add_shells(12)
	_unlock_memory(&"lighthouse_explorer")
	_play_encounter_cue(_return_audio, &"cave_chest")
	show_toast(Locale.t("Sea Cave Treasure! +12 Sea Shells!"), 3.2)
	_refresh_active_hud()


func interact_lemonade() -> void:
	var holding: bool = not _swimmer.is_holding_lemonade()
	_swimmer.set_holding_lemonade(holding)
	if holding:
		SaveGame.unlock_memory(&"lemonade_break")
		_play_encounter_cue(_pickup_audio, &"lemonade")
		show_toast(Locale.t("Refreshing chilled lemonade!"))
	else:
		show_toast(Locale.t("Set cup down at the bar."))


func interact_radio() -> void:
	var muted: bool = not PoolMusic.is_radio_muted()
	PoolMusic.set_radio_muted(muted)
	if _resort_world and _resort_world.has_method("set_radio_playing"):
		_resort_world.set_radio_playing(not muted)
	show_toast(Locale.t("Radio off") if muted else Locale.t("Radio on"))


func interact_weather_bell() -> void:
	if _tropical_weather == null or not _tropical_weather.has_method("toggle_weather"):
		return
	var next_w := String(_tropical_weather.toggle_weather())
	_play_encounter_cue(_pickup_audio, &"weather_bell")
	if next_w == "rain":
		_unlock_memory(&"rainbow_chaser")
		show_toast(Locale.t("Tropical sun-shower & ocean rainbow!"), 2.8)
	else:
		show_toast(Locale.t("Clear sunny skies returned!"), 2.4)


func _on_weather_preference_changed() -> void:
	if GameSettings.weather == "rain":
		_unlock_memory(&"rainbow_chaser")


func interact_bonfire() -> void:
	if _swimmer.has_method("is_holding_marshmallow") and bool(_swimmer.is_holding_marshmallow()):
		_swimmer.set_holding_marshmallow(false)
		show_toast(Locale.t("Enjoyed the warm toasted marshmallow!"), 2.2)
		_refresh_active_hud()
		return
	_swimmer.set_holding_marshmallow(true)
	_unlock_memory(&"bonfire_night")
	_play_encounter_cue(_pickup_audio, &"bonfire_roast")
	if _beach_bonfire and _beach_bonfire.has_method("mark_roasted") and bool(_beach_bonfire.mark_roasted()):
		SaveGame.add_shells(2)
		show_toast(Locale.t("Toasted a golden beach marshmallow! (+2 shells)"), 2.8)
	else:
		show_toast(Locale.t("Toasting a golden beach marshmallow!"), 2.4)
	_refresh_active_hud()


func interact_sandcastle(spot: Node) -> void:
	if spot == null or not spot.has_method("advance_stage"):
		return
	var stage := int(spot.advance_stage())
	_play_encounter_cue(_pickup_audio, &"sandcastle")
	if stage >= 3:
		_unlock_memory(&"sandcastle_architect")
		SaveGame.add_shells(2)
		show_toast(Locale.t("Grand Royal Sandcastle complete! (+2 shells)"), 2.8)
	else:
		show_toast(Locale.fmt("Sandcastle sculpted! (Stage %d / 3)", [stage]), 2.2)
	_refresh_active_hud()


func interact_shower() -> void:
	if _resort_world == null or not _resort_world.has_method("toggle_shower"):
		return
	var is_on: bool = bool(_resort_world.toggle_shower())
	show_toast(Locale.t("Outdoor shower on") if is_on else Locale.t("Outdoor shower off"))


func _unlock_memory(memory_id: StringName) -> void:
	if not SaveGame.unlock_memory(memory_id):
		return
	for mem in MEMORIES:
		if mem["id"] == memory_id:
			show_toast(Locale.fmt("Memory unlocked: %s", [Locale.t(String(mem["title"]))]))
			return


func get_memory_entries() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for mem in MEMORIES:
		list.append({
			"id": mem["id"],
			"title": mem["title"],
			"description": mem["description"],
			"unlocked": SaveGame.has_memory(mem["id"]),
		})
	return list


func _can_use_diving_board() -> bool:
	if _swimmer.is_busy_in_transition() or _swimmer.is_resting_on_lounger():
		return false
	if _near_diving_board and _swimmer.is_at_surface():
		return true
	if _swimmer.is_walking_on_deck():
		var p: Vector3 = _swimmer.global_position
		return absf(p.x) < 1.35 and p.z <= -12.0 and p.z >= -14.2
	return false


func _nearby_ladder() -> Dictionary:
	if not _swimmer.is_at_surface():
		return {}
	for ladder in LADDERS:
		var w: Vector3 = ladder["water"]
		var dist_xz := Vector2(_swimmer.global_position.x - w.x, _swimmer.global_position.z - w.z).length()
		if dist_xz <= 1.85:
			return ladder
	return {}


func _nearby_pier_ladder() -> Dictionary:
	if not _swimmer.is_at_surface() or _resort_world == null or not _resort_world.has_method("get_pier_ladder"):
		return {}
	var ladder: Dictionary = _resort_world.get_pier_ladder()
	var w: Vector3 = ladder["water"]
	var dist_xz := Vector2(_swimmer.global_position.x - w.x, _swimmer.global_position.z - w.z).length()
	if dist_xz <= 2.15:
		return ladder
	return {}


func _is_near_paddleboard() -> bool:
	if (not _swimmer.is_walking_on_deck() and not _swimmer.is_at_surface()) or _resort_world == null or not _resort_world.has_method("get_paddleboard"):
		return false
	var board: Node3D = _resort_world.get_paddleboard()
	if board == null:
		return false
	return Vector2(_swimmer.global_position.x - board.global_position.x, _swimmer.global_position.z - board.global_position.z).length() <= 2.65


func _is_near_race_starter() -> bool:
	if (not _swimmer.is_walking_on_deck() and not _swimmer.is_riding_scooter()) or _scooter_race == null:
		return false
	return _scooter_race.is_player_near_starter(_swimmer)


func _is_near_fishing_stand() -> bool:
	if not _swimmer.is_walking_on_deck() or _pier_fishing == null or _pier_fishing.is_fishing():
		return false
	return _pier_fishing.is_player_near_stand(_swimmer)


func _is_near_shop() -> bool:
	if not _swimmer.is_walking_on_deck() or _resort_world == null or not _resort_world.has_method("get_shop_anchor"):
		return false
	var a: Vector3 = _resort_world.get_shop_anchor()
	return Vector2(_swimmer.global_position.x - a.x, _swimmer.global_position.z - a.z).length() <= 2.45


func _is_near_flamingo_float() -> bool:
	if (not _swimmer.is_walking_on_deck() and not _swimmer.is_at_surface()) or _resort_world == null or not _resort_world.has_method("get_flamingo_float"):
		return false
	var fl: Node3D = _resort_world.get_flamingo_float()
	if fl == null or not fl.visible:
		return false
	return Vector2(_swimmer.global_position.x - fl.global_position.x, _swimmer.global_position.z - fl.global_position.z).length() <= 2.75


func _is_near_jet_ski() -> bool:
	if (not _swimmer.is_walking_on_deck() and not _swimmer.is_at_surface()) or _resort_world == null or not _resort_world.has_method("get_jet_ski"):
		return false
	var js: Node3D = _resort_world.get_jet_ski()
	if js == null:
		return false
	return Vector2(_swimmer.global_position.x - js.global_position.x, _swimmer.global_position.z - js.global_position.z).length() <= 3.6


func _nearby_island_ladder() -> Dictionary:
	if not _swimmer.is_at_surface() or _lighthouse_island == null or not _lighthouse_island.has_method("get_island_ladder"):
		return {}
	var ladder: Dictionary = _lighthouse_island.get_island_ladder()
	var w: Vector3 = ladder["water"]
	if Vector2(_swimmer.global_position.x - w.x, _swimmer.global_position.z - w.z).length() <= 2.25:
		return ladder
	return {}


func _is_near_cave_chest() -> bool:
	if _lighthouse_island == null or not _lighthouse_island.has_method("is_player_near_chest"):
		return false
	return bool(_lighthouse_island.is_player_near_chest(_swimmer))


func _nearby_lounger() -> Dictionary:
	if not _swimmer.is_walking_on_deck():
		return {}
	for lounger in LOUNGERS:
		var s: Vector3 = lounger["seat"]
		var dist_xz := Vector2(_swimmer.global_position.x - s.x, _swimmer.global_position.z - s.z).length()
		if dist_xz <= 1.75:
			return lounger
	return {}


func _nearby_bench() -> Dictionary:
	if not _swimmer.is_walking_on_deck() or _resort_world == null or not _resort_world.has_method("get_benches"):
		return {}
	for bench in _resort_world.get_benches():
		var s: Vector3 = bench["seat"]
		var dist_xz := Vector2(_swimmer.global_position.x - s.x, _swimmer.global_position.z - s.z).length()
		if dist_xz <= 1.85:
			return bench
	return {}


func _is_near_scooter() -> bool:
	if not _swimmer.is_walking_on_deck() or _resort_world == null or not _resort_world.has_method("get_scooter"):
		return false
	var scooter: Node3D = _resort_world.get_scooter()
	if scooter == null:
		return false
	return Vector2(_swimmer.global_position.x - scooter.global_position.x, _swimmer.global_position.z - scooter.global_position.z).length() <= 2.15


func _is_near_lemonade() -> bool:
	if not _swimmer.is_walking_on_deck() or _resort_world == null or not _resort_world.has_method("get_lemonade_anchor"):
		return false
	var a: Vector3 = _resort_world.get_lemonade_anchor()
	return Vector2(_swimmer.global_position.x - a.x, _swimmer.global_position.z - a.z).length() <= 2.3


func _is_near_radio() -> bool:
	if not _swimmer.is_walking_on_deck() or _resort_world == null or not _resort_world.has_method("get_radio_anchor"):
		return false
	var a: Vector3 = _resort_world.get_radio_anchor()
	return Vector2(_swimmer.global_position.x - a.x, _swimmer.global_position.z - a.z).length() <= 2.1


func _is_near_shower() -> bool:
	if not _swimmer.is_walking_on_deck() or _resort_world == null or not _resort_world.has_method("get_shower_anchor"):
		return false
	var a: Vector3 = _resort_world.get_shower_anchor()
	return Vector2(_swimmer.global_position.x - a.x, _swimmer.global_position.z - a.z).length() <= 2.1


func _is_near_weather_bell() -> bool:
	if not _swimmer.is_walking_on_deck() or _tropical_weather == null or not _tropical_weather.has_method("get_weather_bell_anchor"):
		return false
	var a: Vector3 = _tropical_weather.get_weather_bell_anchor()
	return Vector2(_swimmer.global_position.x - a.x, _swimmer.global_position.z - a.z).length() <= 1.95


func _is_near_bonfire() -> bool:
	if (not _swimmer.is_walking_on_deck() and not _swimmer.is_sitting_on_bench()) or _beach_bonfire == null or not _beach_bonfire.has_method("get_bonfire_anchor"):
		return false
	var a: Vector3 = _beach_bonfire.get_bonfire_anchor()
	return Vector2(_swimmer.global_position.x - a.x, _swimmer.global_position.z - a.z).length() <= 2.15


func _is_near_waterslide() -> bool:
	if not _swimmer.is_walking_on_deck() or _waterslide == null or not _waterslide.has_method("is_player_near_entry"):
		return false
	return bool(_waterslide.is_player_near_entry(_swimmer))


func _is_near_hang_glider() -> bool:
	if not _swimmer.is_walking_on_deck() or _hang_glider == null or not _hang_glider.has_method("is_player_near_launch"):
		return false
	return bool(_hang_glider.is_player_near_launch(_swimmer))


func _is_near_fireworks() -> bool:
	if not _swimmer.is_walking_on_deck() or _fireworks == null or not _fireworks.has_method("is_player_near"):
		return false
	return bool(_fireworks.is_player_near(_swimmer))


func _is_on_dance_floor() -> bool:
	if not _swimmer.is_walking_on_deck() or _dance_floor == null or not _dance_floor.has_method("is_player_on_floor"):
		return false
	return bool(_dance_floor.is_player_on_floor(_swimmer))


func _nearby_sandcastle() -> Node:
	if not _swimmer.is_walking_on_deck():
		return null
	for spot: Node in _sandcastle_spots:
		if spot and spot.has_method("is_player_near") and bool(spot.is_player_near(_swimmer)) and not bool(spot.is_complete()):
			return spot
	return null


func _current_deck_prompt_key() -> String:
	for rq in _resort_quests:
		var r_item: Node = rq["item"]
		if int(rq["state"]) == State.LOOKING and r_item.is_player_near(_swimmer) and not r_item.is_collected():
			return "rq_item_" + String(rq["id"])
	for rq in _resort_quests:
		var r_npc: Node = rq["npc"]
		if r_npc.is_player_engaged(_swimmer):
			return "rq_npc_" + String(rq["id"]) + "_" + str(rq["state"]) + "_" + _non_quest_prompt_key()
	return _non_quest_prompt_key()


func _non_quest_prompt_text() -> String:
	var key := _non_quest_prompt_key()
	return Locale.t(key) if key != "" else ""


func _non_quest_prompt_key() -> String:
	if _swimmer.is_airborne_from_board() and not _swimmer.has_board_flipped():
		return FLIP_PROMPT
	if _swimmer.is_resting_on_lounger() or _swimmer.is_sitting_on_bench():
		return STAND_UP_PROMPT
	if _pier_fishing and _pier_fishing.is_fishing():
		return FISHING_BITE_PROMPT if _pier_fishing.has_bite() else FISHING_WAIT_PROMPT
	if _swimmer.is_riding_scooter():
		return RACE_START_PROMPT if (_is_near_race_starter() and (_scooter_race == null or not _scooter_race.is_active())) else SCOOTER_DISMOUNT_PROMPT
	if _swimmer.has_method("is_riding_paddleboard") and bool(_swimmer.is_riding_paddleboard()):
		return PADDLE_DISMOUNT_PROMPT
	if _swimmer.has_method("is_riding_flamingo") and bool(_swimmer.is_riding_flamingo()):
		return FLAMINGO_DISMOUNT_PROMPT
	if _swimmer.has_method("is_riding_jet_ski") and bool(_swimmer.is_riding_jet_ski()):
		return JET_SKI_DISMOUNT_PROMPT
	if _swimmer.has_method("is_hang_gliding") and bool(_swimmer.is_hang_gliding()):
		return GLIDER_FLY_PROMPT
	if _swimmer.has_method("is_dancing") and bool(_swimmer.is_dancing()):
		return DANCE_STOP_PROMPT
	if _is_near_cave_chest():
		return CAVE_CHEST_PROMPT
	if _can_use_diving_board():
		return DIVING_BOARD_PROMPT
	if not _nearby_ladder().is_empty():
		return LADDER_PROMPT
	if not _nearby_pier_ladder().is_empty():
		return PIER_LADDER_PROMPT
	if not _nearby_island_ladder().is_empty():
		return ISLAND_LADDER_PROMPT
	if _is_near_jet_ski():
		return JET_SKI_MOUNT_PROMPT
	if _is_near_paddleboard():
		return PADDLE_MOUNT_PROMPT
	if _is_near_flamingo_float():
		return FLAMINGO_MOUNT_PROMPT
	if _is_near_shop():
		return SHOP_PROMPT
	if _is_near_race_starter() and (_scooter_race == null or not _scooter_race.is_active()):
		return RACE_START_PROMPT
	if _is_near_fishing_stand():
		return FISHING_START_PROMPT
	if not _nearby_lounger().is_empty():
		return LOUNGER_PROMPT
	if _is_near_scooter():
		return SCOOTER_MOUNT_PROMPT
	if _is_near_lemonade():
		return LEMONADE_PROMPT
	if _is_near_radio():
		return RADIO_PROMPT
	if _is_near_shower():
		return SHOWER_PROMPT
	if _is_near_weather_bell():
		return WEATHER_BELL_PROMPT
	if _is_near_bonfire():
		return BONFIRE_PUT_AWAY_PROMPT if (_swimmer.has_method("is_holding_marshmallow") and bool(_swimmer.is_holding_marshmallow())) else BONFIRE_ROAST_PROMPT
	if _is_near_waterslide():
		return WATERSLIDE_PROMPT
	if _is_near_hang_glider():
		return GLIDER_LAUNCH_PROMPT
	if _is_near_fireworks():
		return FIREWORKS_PROMPT
	if _is_on_dance_floor():
		return DANCE_START_PROMPT
	var castle := _nearby_sandcastle()
	if castle != null:
		var st := int(castle.get_stage())
		if st == 0:
			return SANDCASTLE_START_PROMPT
		elif st == 1:
			return SANDCASTLE_TOWER_PROMPT
		return SANDCASTLE_CROWN_PROMPT
	if not _nearby_bench().is_empty():
		return BENCH_PROMPT
	if _swimmer.has_method("can_vault_pool_edge") and bool(_swimmer.can_vault_pool_edge()):
		return VAULT_PROMPT
	return ""


func _on_diving_board_entered(body: Node3D) -> void:
	if body == _swimmer:
		_near_diving_board = true
		_was_at_board_surface = _can_use_diving_board()
		_refresh_active_hud()


func _on_diving_board_exited(body: Node3D) -> void:
	if body == _swimmer:
		_near_diving_board = false
		_was_at_board_surface = false
		_refresh_active_hud()


func _on_keep_swimming_requested() -> void:
	_encounter_complete.close()
	_controls_label.visible = true
	_swimmer.controls_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_refresh_active_hud()


func _on_return_to_title_requested() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


func _on_pause_resumed() -> void:
	if _encounter_complete.visible:
		_encounter_complete.restore_focus()


func _on_photo_mode_changed(active: bool) -> void:
	$HUD.visible = not active
	_camera_rig.set_photo_mode(active)


func _on_item_approached(enc: Dictionary) -> void:
	var item: LostItem = enc["item"]
	if enc["state"] != State.LOOKING or item.is_collected():
		return
	enc["near_item"] = true
	_refresh_active_hud()


func _on_item_left(enc: Dictionary) -> void:
	enc["near_item"] = false
	_refresh_active_hud()


func _on_owner_engaged_at_surface(enc: Dictionary) -> void:
	enc["met"] = true
	_refresh_active_hud()


func _on_owner_disengaged(_enc: Dictionary) -> void:
	_refresh_active_hud()
