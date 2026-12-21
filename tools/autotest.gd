extends Node
## Plays through both lost-treasure encounters (red goggles and fish bracelet)
## with simulated input and saves screenshots at key beats. Run with:
##   godot --path . --always-on-top -- --autotest --shots=/some/folder
## Keep the window visible: a hidden window may stop drawing and stall the run.
## This replaces neither a human playtest nor the issue's acceptance checks.

var _shots_dir := "user://autotest"
var _bracelet_approached := false
var _goggles_approached := false
var _key_approached := false
var _starfish_approached := false
var _shell_approached := false
var _swim_cues: Array[StringName] = []
var _encounter_cues: Array[StringName] = []

@onready var _main: Node3D = get_parent()
@onready var _bracelet: LostItem = _main.get_node("Bracelet")
@onready var _bracelet_glint_audio: AudioStreamPlayer3D = _bracelet.get_node("GlintAudio")
@onready var _goggles: LostItem = _main.get_node("Goggles")
@onready var _goggles_glint_audio: AudioStreamPlayer3D = _goggles.get_node("GlintAudio")
@onready var _locker_key: LostItem = _main.get_node("LockerKey")
@onready var _key_glint_audio: AudioStreamPlayer3D = _locker_key.get_node("GlintAudio")
@onready var _starfish: LostItem = _main.get_node("StarfishCharm")
@onready var _starfish_glint_audio: AudioStreamPlayer3D = _starfish.get_node("GlintAudio")
@onready var _painted_shell: LostItem = _main.get_node("PaintedShell")
@onready var _shell_glint_audio: AudioStreamPlayer3D = _painted_shell.get_node("GlintAudio")
@onready var _bracelet_owner: PoolsideOwner = _main.get_node("PoolEnvironment/BraceletOwner")
@onready var _goggles_owner: PoolsideOwner = _main.get_node("PoolEnvironment/GogglesOwner")
@onready var _key_owner: PoolsideOwner = _main.get_node("PoolEnvironment/KeyOwner")
@onready var _starfish_owner: PoolsideOwner = _main.get_node("PoolEnvironment/StarfishOwner")
@onready var _shell_owner: PoolsideOwner = _main.get_node("PoolEnvironment/ShellOwner")
@onready var _swimmer: CharacterBody3D = _main.get_node("Swimmer")
@onready var _rig: Node3D = _main.get_node("CameraRig")
@onready var _ambience: Node = _main.get_node("PoolEnvironment/PoolAmbience")
@onready var _atmosphere: Node = _main.get_node("PoolEnvironment/PoolAtmosphere")
@onready var _pool_float: Node3D = _main.get_node("PoolEnvironment/PoolsideProps/PoolFloat")
@onready var _beach_ball: Node3D = _main.get_node("PoolEnvironment/PoolsideProps/BeachBall")
@onready var _ambience_surface: AudioStreamPlayer = _ambience.get_node("Surface")
@onready var _ambience_underwater: AudioStreamPlayer = _ambience.get_node("Underwater")
@onready var _discovery_label: Label = _main.get_node("HUD/DiscoveryLabel")
@onready var _prompt_label: Label = _main.get_node("HUD/PromptLabel")
@onready var _progress_label: Label = _main.get_node("HUD/ProgressLabel")
@onready var _carrying_label: Label = _main.get_node("HUD/CarryingLabel")
@onready var _encounter_complete: Control = _main.get_node("HUD/EncounterComplete")


func _ready() -> void:
	# Mouse motion on the desktop must not steer the automated swim.
	_rig.set_process_unhandled_input(false)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots_dir = arg.trim_prefix("--shots=")
	DirAccess.make_dir_recursive_absolute(_shots_dir)
	_bracelet.swimmer_approached.connect(func() -> void: _bracelet_approached = true)
	_goggles.swimmer_approached.connect(func() -> void: _goggles_approached = true)
	_locker_key.swimmer_approached.connect(func() -> void: _key_approached = true)
	_starfish.swimmer_approached.connect(func() -> void: _starfish_approached = true)
	_painted_shell.swimmer_approached.connect(func() -> void: _shell_approached = true)
	_swimmer.get_node("SwimmerAudio").cue_played.connect(func(cue: StringName) -> void: _swim_cues.append(cue))
	_main.encounter_cue_played.connect(func(cue: StringName) -> void: _encounter_cues.append(cue))
	_run.call_deferred()


func _run() -> void:
	if not _check_audio_settings():
		_ambience.quit_game(1)
		return
	if SaveGame.has_save() or SaveGame.get_encounter_state(&"fish_bracelet") != "looking" or SaveGame.get_encounter_state(&"red_goggles") != "looking" or SaveGame.get_encounter_state(&"brass_key") != "looking" or SaveGame.get_encounter_state(&"starfish_charm") != "looking" or SaveGame.get_encounter_state(&"painted_shell") != "looking":
		push_error("Expected autotest to start with no saved progress.")
		_ambience.quit_game(1)
		return
	if not _progress_label.visible or _progress_label.text != "Returned: 0 / 5":
		push_error("Expected initial ProgressLabel 'Returned: 0 / 5', got '%s'." % _progress_label.text)
		_ambience.quit_game(1)
		return
	# Verify Glint Assist updates range and audio reach cleanly without mutating saved settings.
	_bracelet.apply_glint_assist(true)
	if not is_equal_approx(_bracelet_glint_audio.max_distance, LostItem.ASSIST_AUDIO_DISTANCE) or not is_equal_approx(_bracelet.get_node("GlintLight").omni_range, LostItem.ASSIST_OMNI_RANGE):
		push_error("Glint Assist did not expand audio distance and omni light range.")
		_ambience.quit_game(1)
		return
	_bracelet.apply_glint_assist(GameSettings.glint_assist)

	var float_before := _pool_float.position
	_pool_float.apply_nudge(Vector2(1.4, -0.8))
	var ball_before := _beach_ball.position
	_beach_ball.apply_bump(Vector2(-2.2, -1.4), 1.8)
	await _wait(1.0)
	if _pool_float.position.distance_to(float_before) < 0.15 or absf(_pool_float.position.x) > 5.0 or absf(_pool_float.position.z) > 11.4:
		push_error("PoolFloat did not drift smoothly inside basin bounds.")
		_ambience.quit_game(1)
		return
	if _beach_ball.position.distance_to(ball_before) < 0.25 or absf(_beach_ball.position.x) > 5.5 or absf(_beach_ball.position.z) > 11.9:
		push_error("BeachBall did not drift/bounce cleanly inside basin bounds.")
		_ambience.quit_game(1)
		return
	if _atmosphere.get_progress() > 0.01:
		push_error("Expected PoolAtmosphere to start at 0.0, got %.2f." % _atmosphere.get_progress())
		_ambience.quit_game(1)
		return
	if not _check_ambience("01_start_surface", false):
		_ambience.quit_game(1)
		return
	if not _swim_cues.is_empty():
		push_error("Expected the stationary swimmer to start without an effects cue.")
		_ambience.quit_game(1)
		return
	await _shot("01_start_surface")

	# 1. Swim to the east-edge swimmer for his red goggles hint.
	if not await _swim_to_xz(5.15, 3.2):
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.48
	await _wait(0.35)
	if not _swim_cues.has(&"stroke"):
		push_error("Expected strokes during the surface swim.")
		_ambience.quit_game(1)
		return
	await _shot("02_goggles_owner_hint")
	if not _goggles_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "My red goggles slipped off out in this lane—I can't see a thing in this glare.":
		push_error("Expected east swimmer hint at surface, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return

	# 2. Swim over the red goggles and dive down.
	_rig.yaw = 0.0
	if not await _swim_to_xz(3.8, 1.8):
		_ambience.quit_game(1)
		return
	if not await _dive_to_y(-3.0):
		_ambience.quit_game(1)
		return
	await _wait(0.45)
	if not _check_ambience("03_at_goggles", true):
		_ambience.quit_game(1)
		return
	if _swim_cues.count(&"dive") != 1 or _swim_cues.has(&"resurface"):
		push_error("Expected one dive splash before reaching the goggles.")
		_ambience.quit_game(1)
		return
	if not _goggles_glint_audio.playing or not _goggles_approached or _prompt_label.text == "":
		push_error("Expected goggles recognition prompt and glint audio before pickup.")
		_ambience.quit_game(1)
		return
	await _shot("03_at_goggles")
	if not await _check_pause():
		_ambience.quit_game(1)
		return

	# Pick up red goggles (double-tap for duplicate-press safety).
	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.25)
	await _shot("04_goggles_picked_up")
	if not _goggles.is_collected() or _goggles.visible or _goggles_glint_audio.playing:
		push_error("Goggles pickup did not hide floor item and stop glint audio.")
		_ambience.quit_game(1)
		return
	if not _carrying_label.visible or _carrying_label.text != "Carrying: Red goggles" or _encounter_cues.count(&"pickup") != 1:
		push_error("Unexpected carrying HUD or pickup cues after goggles pickup: '%s'" % _carrying_label.text)
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"red_goggles", "carrying"):
		_ambience.quit_game(1)
		return
	if PoolMusic.get_track_volume_db() > PoolMusic.BASE_VOLUME_DB - PoolMusic.UNDERWATER_ATTENUATION_DB - 2.0:
		push_error("Expected PoolMusic to duck briefly on pickup chime, got %.2f dB." % PoolMusic.get_track_volume_db())
		_ambience.quit_game(1)
		return
	print("AUTOTEST audio 04_goggles_picked_up glint_playing=%s pickup_cues=%d music_db=%.1f" % [
		_goggles_glint_audio.playing, _encounter_cues.count(&"pickup"), PoolMusic.get_track_volume_db(),
	])

	# Rise back to the surface and return the red goggles.
	_rig.pitch = -0.3
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return
	if not await _swim_to_xz(5.15, 3.2):
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.48
	await _wait(0.45)
	if not _check_ambience("05_goggles_carrying", false):
		_ambience.quit_game(1)
		return
	if _swim_cues.count(&"resurface") != 1 or not _swim_cues.has(&"bubbles"):
		push_error("Expected an underwater bubble cue and one surfacing splash.")
		_ambience.quit_game(1)
		return
	if not _goggles_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "Wait—are those my red goggles?" or _prompt_label.text == "":
		push_error("Expected goggles carrying dialogue and prompt, got: '%s' / '%s'" % [_discovery_label.text, _prompt_label.text])
		_ambience.quit_game(1)
		return

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.35)
	await _shot("05_goggles_returned")
	if not _goggles_owner.has_item_returned() or _carrying_label.visible or _progress_label.text != "Returned: 1 / 5" or _encounter_complete.visible:
		push_error("Goggles handover did not update owner/HUD cleanly or opened EncounterComplete early.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"red_goggles", "returned"):
		_ambience.quit_game(1)
		return

	# 2b. Swim to the seated west-edge swimmer for the locker key hint, dive for key, and return it.
	_rig.yaw = 0.0
	if not await _swim_to_xz(-5.1, -2.5):
		_ambience.quit_game(1)
		return
	_rig.yaw = PI * 0.48
	await _wait(0.35)
	await _shot("05b_key_owner_hint")
	if not _key_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "My locker key slipped off my wrist by the southwest ladder.":
		push_error("Expected west swimmer hint at surface, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return

	_rig.yaw = 0.0
	if not await _swim_to_xz(-3.9, 4.6):
		_ambience.quit_game(1)
		return
	if not await _dive_to_y(-3.0):
		_ambience.quit_game(1)
		return
	await _wait(0.3)
	if not _key_glint_audio.playing or not _key_approached or _prompt_label.text == "":
		push_error("Expected locker key recognition prompt and glint audio before pickup.")
		_ambience.quit_game(1)
		return
	await _shot("05c_at_locker_key")

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.2)
	if not _locker_key.is_collected() or _locker_key.visible or _key_glint_audio.playing or _carrying_label.text != "Carrying: Locker key":
		push_error("Locker key pickup did not update floor and HUD cleanly.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"brass_key", "carrying"):
		_ambience.quit_game(1)
		return

	_rig.pitch = -0.3
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return
	if not await _swim_to_xz(-5.1, -2.5):
		_ambience.quit_game(1)
		return
	_rig.yaw = PI * 0.48
	await _wait(0.35)
	if not _key_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "Hey—is that my locker key on the green band?" or _prompt_label.text == "":
		push_error("Expected key carrying dialogue and prompt, got: '%s' / '%s'" % [_discovery_label.text, _prompt_label.text])
		_ambience.quit_game(1)
		return

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.35)
	await _shot("05d_key_returned")
	if not _key_owner.has_item_returned() or _carrying_label.visible or _progress_label.text != "Returned: 2 / 5" or _encounter_complete.visible:
		push_error("Key handover did not update owner/HUD cleanly or opened EncounterComplete early.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"brass_key", "returned"):
		_ambience.quit_game(1)
		return

	# 2b1. Climb out via the southwest chrome ladder, rest on the west lounger, and leap back in.
	_rig.yaw = 0.0
	if not await _swim_to_xz(-5.25, 5.8):
		_ambience.quit_game(1)
		return
	await _wait(0.2)
	if _prompt_label.text != "Press E / X to climb out of the pool":
		push_error("Expected ladder climb-out prompt near southwest ladder, got: '%s'" % _prompt_label.text)
		_ambience.quit_game(1)
		return
	await _tap_action("interact")
	await _wait(0.85)
	if not _swimmer.is_walking_on_deck():
		push_error("Expected swimmer to be walking upright on the deck after ladder climb.")
		_ambience.quit_game(1)
		return
	await _shot("05b1_deck_walk")
	if not _swimmer.jump_on_land():
		push_error("Expected swimmer to jump freely on land.")
		_ambience.quit_game(1)
		return
	await _wait(0.22)
	if _swimmer.global_position.y < 1.85:
		push_error("Expected land jump to lift swimmer above deck, got y=%.2f" % _swimmer.global_position.y)
		_ambience.quit_game(1)
		return
	await _wait(0.75)
	if not _swimmer.is_on_floor():
		push_error("Expected swimmer to land solidly on the deck after jumping.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST land_jump ok y=%.2f" % _swimmer.global_position.y)
	var resort := _main.get_node("PoolEnvironment/PoolsideProps/ResortWorld")
	# Explore the Sunset Terrace Bar and Ocean Sunset Pier in the open resort world.
	_swimmer.global_position = Vector3(-22.2, 1.45, -3.0)
	_swimmer.velocity = Vector3.ZERO
	_rig.yaw = PI * 0.45
	_rig.pitch = -0.16
	await _wait(0.35)
	if resort.get_zone_for_position(_swimmer.global_position) != "Sunset Terrace Bar" or not _swimmer.is_on_floor():
		push_error("Expected swimmer grounded in Sunset Terrace Bar, got zone=%s on_floor=%s" % [resort.get_zone_for_position(_swimmer.global_position), _swimmer.is_on_floor()])
		_ambience.quit_game(1)
		return
	await _shot("05b3_resort_bar")
	_main.interact_lemonade()
	_main.interact_shower()
	_main.interact_radio()
	if not _swimmer.is_holding_lemonade() or not resort.is_shower_on() or not PoolMusic.is_radio_muted():
		push_error("Expected resort bar lemonade, outdoor shower, and pool radio interactions to trigger cleanly.")
		_ambience.quit_game(1)
		return
	_main.interact_radio()
	_main.interact_shower()
	var soccer: Node = resort.get_soccer_ball()
	soccer.trigger_goal()
	if soccer.get_goals() < 1:
		push_error("Expected beach soccer goal to score cleanly.")
		_ambience.quit_game(1)
		return
	var scooter: Node3D = resort.get_scooter()
	_swimmer.global_position = Vector3(2.0, 1.48, 23.2)
	if not _swimmer.mount_scooter(scooter):
		push_error("Expected swimmer to mount the beach cruiser scooter.")
		_ambience.quit_game(1)
		return
	_rig.yaw = PI
	_rig.pitch = -0.20
	Input.action_press("move_forward")
	await _wait(0.85)
	Input.action_release("move_forward")
	_rig.yaw = PI * 0.84
	await _wait(0.12)
	await _shot("05b5_resort_scooter")
	if not _swimmer.is_riding_scooter() or _swimmer.global_position.z < 26.5:
		push_error("Expected beach cruiser scooter to ride south along the boardwalk, got z=%.2f" % _swimmer.global_position.z)
		_ambience.quit_game(1)
		return
	_swimmer.dismount_scooter()
	_swimmer.global_position = Vector3(0.0, 1.85, 58.0)
	_swimmer.velocity = Vector3.ZERO
	_rig.yaw = PI * 0.92
	_rig.pitch = -0.18
	await _wait(0.35)
	if resort.get_zone_for_position(_swimmer.global_position) != "Ocean Sunset Pier" or not _swimmer.is_on_floor():
		push_error("Expected swimmer grounded on Ocean Sunset Pier, got zone=%s on_floor=%s" % [resort.get_zone_for_position(_swimmer.global_position), _swimmer.is_on_floor()])
		_ambience.quit_game(1)
		return
	await _shot("05b4_resort_pier")
	print("AUTOTEST resort_world bar_and_pier=ok pier_y=%.2f" % _swimmer.global_position.y)
	# Leap off the east edge of the Wooden Sunset Pier straight into the Turquoise Ocean!
	_rig.yaw = 0.0
	_swimmer.global_position = Vector3(2.4, 1.85, 62.0)
	_swimmer.velocity = Vector3(4.5, 2.2, 0.0)
	await _wait(0.85)
	if _swimmer.is_walking_on_deck() or resort.get_zone_for_position(_swimmer.global_position) != "Turquoise Ocean":
		push_error("Expected leaping off Sunset Pier to enter Turquoise Ocean swimming, got pos=%s zone=%s" % [_swimmer.global_position, resort.get_zone_for_position(_swimmer.global_position)])
		_ambience.quit_game(1)
		return
	# Dive over the coral reef seabed, resurface, ride the Stand-Up Paddleboard, and climb the Pier Ladder.
	if not await _dive_to_y(-1.9):
		_ambience.quit_game(1)
		return
	await _shot("05b6_ocean_coral_dive")
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return
	var paddleboard: Node3D = resort.get_paddleboard()
	if not _swimmer.mount_paddleboard(paddleboard):
		push_error("Expected swimmer to mount the Stand-Up Paddleboard in the ocean.")
		_ambience.quit_game(1)
		return
	_rig.yaw = PI
	Input.action_press("move_forward")
	await _wait(0.75)
	Input.action_release("move_forward")
	await _shot("05b7_ocean_paddleboard")
	if not _swimmer.is_riding_paddleboard() or _swimmer.global_position.z < 56.0:
		push_error("Expected Stand-Up Paddleboard to glide south across the ocean, got pos=%s" % _swimmer.global_position)
		_ambience.quit_game(1)
		return
	_swimmer.dismount_paddleboard()
	var pier_ladder: Dictionary = resort.get_pier_ladder()
	_swimmer.global_position = pier_ladder["water"]
	await _wait(0.2)
	if _prompt_label.text != "Press E / X to climb onto the pier":
		push_error("Expected pier ladder prompt in ocean beside pier, got: '%s'" % _prompt_label.text)
		_ambience.quit_game(1)
		return
	await _tap_action("interact")
	await _wait(0.85)
	if not _swimmer.is_walking_on_deck() or resort.get_zone_for_position(_swimmer.global_position) != "Ocean Sunset Pier":
		push_error("Expected Pier Ladder to climb cleanly back onto Ocean Sunset Pier, got pos=%s" % _swimmer.global_position)
		_ambience.quit_game(1)
		return
	print("AUTOTEST ocean_swim_and_paddle=ok pos=%s" % _swimmer.global_position)
	# 2b1b. Meet Mateo, Sofía, and Capitán Leo and complete all 3 open-resort & ocean quests!
	for rq: Dictionary in resort.get_resort_quests():
		var qid: StringName = rq["id"]
		var npc: Node3D = rq["npc"]
		var qitem: Node3D = rq["item"]
		_swimmer.global_position = npc.global_position + Vector3(0.0, 1.08, 0.0) + Vector3(0.0, 0.0, 1.6).rotated(Vector3.UP, npc.rotation.y)
		_swimmer.velocity = Vector3.ZERO
		await _wait(0.18)
		if not npc.is_player_engaged(_swimmer):
			push_error("Expected resort NPC '%s' to engage player." % qid)
			_ambience.quit_game(1)
			return
		# Teleport to quest item (on land or underwater on ocean reef) and pick up.
		if qitem.global_position.y < Water.LEVEL - 0.5:
			_swimmer._set_land_collider(false)
			_swimmer._locomotion = _swimmer.Locomotion.SWIMMING
			_swimmer.global_position = qitem.global_position + Vector3(0.0, 0.4, 0.0)
		else:
			_swimmer.global_position = qitem.global_position + Vector3(0.0, 1.08, 0.4)
		_swimmer.velocity = Vector3.ZERO
		await _wait(0.18)
		await _tap_action("interact")
		if SaveGame.get_resort_quest_state(qid) != "carrying" or not qitem.is_collected():
			push_error("Expected resort quest '%s' item pickup to persist 'carrying', got '%s'." % [qid, SaveGame.get_resort_quest_state(qid)])
			_ambience.quit_game(1)
			return
		# Return on foot to the resort NPC.
		_swimmer._locomotion = _swimmer.Locomotion.WALKING
		_swimmer._set_land_collider(true)
		_swimmer.global_position = npc.global_position + Vector3(0.0, 1.08, 0.0) + Vector3(0.0, 0.0, 1.6).rotated(Vector3.UP, npc.rotation.y)
		_swimmer.velocity = Vector3.ZERO
		await _wait(0.18)
		await _tap_action("interact")
		if SaveGame.get_resort_quest_state(qid) != "returned" or not npc.has_item_returned():
			push_error("Expected resort quest '%s' handover to persist 'returned', got '%s'." % [qid, SaveGame.get_resort_quest_state(qid)])
			_ambience.quit_game(1)
			return
	_rig.yaw = PI * 0.35
	await _shot("05b8_resort_npc_returned")
	print("AUTOTEST resort_quests returned=%d/3" % _main.get_resort_returned_count())
	# 2b1c. Test Pier Fishing on the Sunset Pier and the 6-gate Scooter Time Trial!
	var fishing: Node = resort.get_pier_fishing()
	_swimmer.global_position = Vector3(-1.45, 1.70, 66.0)
	_swimmer.velocity = Vector3.ZERO
	await _wait(0.15)
	fishing.start_fishing()
	fishing.force_bite_for_test()
	await _wait(0.12)
	await _shot("05b9_pier_fishing")
	if not fishing.reel_in() or SaveGame.get_caught_fish().is_empty():
		push_error("Expected Pier Fishing to catch and persist a tropical fish.")
		_ambience.quit_game(1)
		return
	var race: Node = resort.get_scooter_race()
	_swimmer.global_position = Vector3(2.8, 1.45, 24.5)
	_main.start_scooter_time_trial()
	if not race.is_active() or not _swimmer.is_riding_scooter():
		push_error("Expected Scooter Time Trial to activate and mount scooter.")
		_ambience.quit_game(1)
		return
	await _wait(0.15)
	await _shot("05b10_scooter_race")
	for _gi in range(race.get_total_gates()):
		var gp: Vector3 = race.get_current_gate_position()
		_swimmer.global_position = gp + Vector3(0.0, 1.15, 0.0)
		await _wait(0.08)
	if race.is_active() or SaveGame.get_best_scooter_time() <= 0.0 or SaveGame.get_soccer_goals() < 1:
		push_error("Expected Scooter Race best time and Beach Soccer goals to persist in SaveGame.")
		_ambience.quit_game(1)
		return
	_swimmer.dismount_scooter()
	print("AUTOTEST minigames race_best=%.2fs soccer_goals=%d fish=%d" % [
		SaveGame.get_best_scooter_time(), SaveGame.get_soccer_goals(), SaveGame.get_caught_fish().size()
	])
	# 2b1d. Collect sea shells, shop at Surf & Shell Kiosk (Sun Hat, Sunglasses, Coral Scooter, Flamingo Float), and cruise on the Flamingo!
	_swimmer.global_position = Vector3(-2.1, 1.40, 26.5)
	await _wait(0.15)
	SaveGame.add_shells(10)
	var shop := _main.get_node("ShopOverlay")
	shop.open_shop()
	await _wait(0.10)
	await _shot("05b11_surf_shop")
	if not shop.purchase_or_toggle(&"sun_hat") or not shop.purchase_or_toggle(&"sunglasses") or not shop.purchase_or_toggle(&"scooter_coral") or not shop.purchase_or_toggle(&"flamingo_float"):
		push_error("Expected Surf & Shell Kiosk purchases to succeed with earned shells (balance=%d)." % SaveGame.get_shells())
		_ambience.quit_game(1)
		return
	shop.close_shop()
	var flamingo: Node3D = resort.get_flamingo_float()
	if not _swimmer.has_hat_visible() or not _swimmer.has_sunglasses_visible() or SaveGame.get_scooter_paint() != "coral" or not flamingo.visible:
		push_error("Expected purchased Sun Hat, Sunglasses, Coral Scooter paint, and Flamingo Float to equip & appear immediately.")
		_ambience.quit_game(1)
		return
	if not _swimmer.mount_flamingo_float(flamingo):
		push_error("Expected swimmer to mount the Giant Pink Flamingo Float in the ocean.")
		_ambience.quit_game(1)
		return
	_rig.yaw = PI * 0.15
	_rig.pitch = -0.18
	Input.action_press("move_back")
	await _wait(0.60)
	Input.action_release("move_back")
	await _shot("05b12_flamingo_float")
	_swimmer.dismount_flamingo_float()
	_swimmer._locomotion = _swimmer.Locomotion.WALKING
	_swimmer._set_land_collider(true)
	_swimmer.global_position = Vector3(-6.9, 1.38, 5.8)
	print("AUTOTEST shop_and_flamingo=ok shells=%d paint=%s" % [SaveGame.get_shells(), SaveGame.get_scooter_paint()])
	var coastal: Node = resort.get_coastal_life()
	if coastal == null or coastal.get_seagull_count() != 6 or not coastal.is_ocean_surf_playing():
		push_error("Expected CoastalLife 3D ocean surf audio and 6 soaring seagulls to be active.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST coastal_life seagulls=6 surf_playing=true")
	# 2b1e. Ride the Jet Ski over a floating ocean wave ramp out to Lighthouse Island and open the Bioluminescent Sea Cave chest!
	var jet_ski: Node3D = resort.get_jet_ski()
	var island: Node = resort.get_lighthouse_island()
	if not _swimmer.mount_jet_ski(jet_ski):
		push_error("Expected swimmer to mount the Jet Ski beside the Sunset Pier.")
		_ambience.quit_game(1)
		return
	_swimmer.global_position = Vector3(10.5, _swimmer.global_position.y, 79.8)
	_rig.yaw = PI * 0.92
	_rig.pitch = -0.18
	Input.action_press("move_forward")
	await _wait(0.25)
	Input.action_release("move_forward")
	await _shot("05b13_jetski_lighthouse")
	if not SaveGame.has_memory(&"wave_jumper"):
		push_error("Expected riding Jet Ski across floating wave ramp to launch airborne and unlock wave_jumper.")
		_ambience.quit_game(1)
		return
	_swimmer.global_position = Vector3(17.5, _swimmer.global_position.y, 98.5)
	_swimmer.dismount_jet_ski()
	await _wait(0.2)
	if not _swimmer.is_walking_on_deck() or resort.get_zone_for_position(_swimmer.global_position) != "Lighthouse Island":
		push_error("Expected dismounting Jet Ski at Lighthouse Island cove to step ashore, got zone=%s" % resort.get_zone_for_position(_swimmer.global_position))
		_ambience.quit_game(1)
		return
	# Dive into the Bioluminescent Sea Cave and open the Captain's Treasure Chest (+12 shells).
	_swimmer._set_land_collider(false)
	_swimmer._locomotion = _swimmer.Locomotion.SWIMMING
	_swimmer.global_position = island.get_chest_position() + Vector3(-1.2, 0.4, 0.0)
	await _wait(0.15)
	await _tap_action("interact")
	if not island.is_chest_opened() or not SaveGame.is_cave_chest_opened() or not SaveGame.has_memory(&"lighthouse_explorer"):
		push_error("Expected Bioluminescent Sea Cave chest to open and persist in SaveGame.")
		_ambience.quit_game(1)
		return
	# 2b1f. Spot all 4 animated underwater marine wonders (Sea Turtle, Manta Ray, Reef School, Cave Starfish)!
	var marine: Node = resort.get_marine_life()
	if marine == null:
		push_error("Expected MarineLife underwater reef node to exist.")
		_ambience.quit_game(1)
		return
	var turtle_pos: Vector3 = marine.get_turtle_position()
	_swimmer.global_position = Vector3(turtle_pos.x - 0.9, -1.92, turtle_pos.z + 1.8)
	_rig.yaw = -0.35
	_rig.pitch = -0.10
	await _wait(0.25)
	await _shot("05b14_sea_turtle")
	_swimmer.global_position = marine.get_manta_position(0) + Vector3(0.0, 0.3, 1.8)
	await _wait(0.15)
	_swimmer.global_position = Vector3(10.5, -1.75, 61.5)
	await _wait(0.15)
	if SaveGame.get_marine_sightings().size() != 4 or not SaveGame.has_memory(&"reef_naturalist"):
		push_error("Expected all 4 marine wonders to be sighted and unlock reef_naturalist, got %d" % SaveGame.get_marine_sightings().size())
		_ambience.quit_game(1)
		return
	print("AUTOTEST marine_life sightings=%d/4 shells=%d" % [SaveGame.get_marine_sightings().size(), SaveGame.get_shells()])
	# 2b1g. Adopt Coralito the Beach Crab Pet & Ocean Breeze VIP Cabana theme, verify 3D trophies and pet vehicle perch!
	_swimmer._locomotion = _swimmer.Locomotion.WALKING
	_swimmer._set_land_collider(true)
	_swimmer.global_position = Vector3(-11.4, 1.50, 33.2)
	_swimmer._walk_yaw = 0.22
	_rig.yaw = 0.22
	_rig.pitch = -0.18
	if not shop.purchase_or_toggle(&"crab_pet") or not shop.purchase_or_toggle(&"cabana_ocean_breeze"):
		push_error("Expected purchasing Coralito Crab Pet and Ocean Breeze VIP Cabana theme to succeed.")
		_ambience.quit_game(1)
		return
	var vip_cabana: Node = resort.get_vip_cabana()
	var beach_pet: Node3D = resort.get_beach_pet()
	await _wait(0.35)
	if vip_cabana == null or vip_cabana.get_current_theme() != "ocean_breeze" or vip_cabana.get_visible_trophy_count() != 3:
		push_error("Expected VIP Cabana theme=ocean_breeze and 3 earned 3D trophies before 5/5 pool completion, got count=%s" % (vip_cabana.get_visible_trophy_count() if vip_cabana else -1))
		_ambience.quit_game(1)
		return
	if beach_pet == null or not beach_pet.visible or not SaveGame.has_memory(&"beach_companion"):
		push_error("Expected Coralito Beach Crab Pet to be visible beside player and unlock beach_companion.")
		_ambience.quit_game(1)
		return
	await _shot("05b15_vip_cabana_and_pet")
	var scooter_for_pet: Node3D = resort.get_scooter()
	scooter_for_pet.global_position = Vector3(-10.5, 0.31, 35.6)
	_swimmer.mount_scooter(scooter_for_pet)
	await _wait(0.12)
	if not beach_pet.is_riding_with_player():
		push_error("Expected Coralito Beach Crab Pet to perch on the Scooter while riding.")
		_ambience.quit_game(1)
		return
	_swimmer.dismount_scooter()
	scooter_for_pet.global_position = Vector3(2.0, 0.34, 23.2)
	# 2b1h. Test GTA-style circular coastal Minimap (M) and Tropical Rain & 7-band Ocean Rainbow!
	var minimap: Control = _main.get_node_or_null("HUD/MinimapHud")
	var weather_node: Node = resort.get_tropical_weather()
	if minimap == null or not minimap.visible or weather_node == null:
		push_error("Expected MinimapHud (visible by default) and TropicalWeather nodes to exist.")
		_ambience.quit_game(1)
		return
	await _tap_action("toggle_minimap")
	if minimap.visible or GameSettings.minimap_enabled:
		push_error("Expected M (toggle_minimap) to hide MinimapHud.")
		_ambience.quit_game(1)
		return
	await _tap_action("toggle_minimap")
	if not minimap.visible or not GameSettings.minimap_enabled:
		push_error("Expected second M (toggle_minimap) to restore MinimapHud.")
		_ambience.quit_game(1)
		return
	_swimmer._locomotion = _swimmer.Locomotion.WALKING
	_swimmer._set_land_collider(true)
	_swimmer.global_position = Vector3(-9.8, 1.38, 33.7)
	_swimmer._walk_yaw = PI * 0.94
	_rig.yaw = PI * 0.94
	_rig.pitch = 0.08
	await _wait(0.12)
	await _tap_action("interact")
	await _wait(0.30)
	if not weather_node.is_rain_active() or not weather_node.is_rainbow_visible() or not SaveGame.has_memory(&"rainbow_chaser"):
		push_error("Expected ringing Tropical Weather Bell to summon sun-shower rain and 7-band ocean rainbow.")
		_ambience.quit_game(1)
		return
	await _shot("05b16_rainbow_and_minimap")
	GameSettings.set_preference("weather", "sunny")
	await _wait(0.05)
	# 2b1i. Sculpt a 3-stage Grand Royal Sandcastle and roast a golden marshmallow at the Evening Beach Bonfire!
	var castles: Array[Node] = resort.get_sandcastle_spots()
	var bonfire: Node = resort.get_beach_bonfire()
	if castles.size() != 3 or bonfire == null or not bonfire.is_embers_emitting():
		push_error("Expected 3 shoreline SandcastleSpots and crackling BeachBonfire to exist.")
		_ambience.quit_game(1)
		return
	_swimmer.global_position = Vector3(5.8, 1.38, 45.4)
	await _wait(0.10)
	for expected_stage in [1, 2, 3]:
		await _tap_action("interact")
		await _wait(0.08)
		if SaveGame.get_sandcastle_stage(&"central") != expected_stage:
			push_error("Expected central sandcastle stage=%d, got %d" % [expected_stage, SaveGame.get_sandcastle_stage(&"central")])
			_ambience.quit_game(1)
			return
	if not SaveGame.has_memory(&"sandcastle_architect"):
		push_error("Expected completing Stage 3 sandcastle to unlock sandcastle_architect.")
		_ambience.quit_game(1)
		return
	GameSettings.set_preference("time_of_day", "sunset")
	_swimmer.global_position = Vector3(12.0, 1.38, 44.6)
	_swimmer._walk_yaw = -PI * 0.72
	_rig.yaw = -PI * 0.78
	_rig.pitch = -0.18
	await _wait(0.55)
	await _tap_action("interact")
	await _wait(0.20)
	if not _swimmer.is_holding_marshmallow() or not SaveGame.has_memory(&"bonfire_night"):
		push_error("Expected bonfire interaction to hold marshmallow skewer and unlock bonfire_night.")
		GameSettings.set_preference("time_of_day", "auto")
		_ambience.quit_game(1)
		return
	await _shot("05b17_bonfire_and_sandcastle")
	_swimmer.set_holding_marshmallow(false)
	GameSettings.set_preference("time_of_day", "auto")
	await _wait(0.30)
	# 2b1j. Ride the Giant Spiral Resort Waterslide down into the Turquoise Ocean!
	var slide: Node = resort.get_waterslide()
	if slide == null:
		push_error("Expected ResortWaterslide node to exist.")
		_ambience.quit_game(1)
		return
	var slide_entry: Vector3 = slide.get_entry_anchor()
	_swimmer.global_position = Vector3(slide_entry.x, 1.38, slide_entry.z)
	await _wait(0.10)
	await _tap_action("interact")
	if not _swimmer.is_riding_waterslide():
		push_error("Expected pressing interact at Waterslide ladder to launch spiral ride.")
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.22
	_rig.pitch = -0.18
	await _wait(1.85)
	await _shot("05b18_waterslide")
	var slide_wait := 0.0
	while _swimmer.is_riding_waterslide() and slide_wait < 5.0:
		await _wait(0.15)
		slide_wait += 0.15
	if _swimmer.is_riding_waterslide() or _swimmer.is_walking_on_deck() or not SaveGame.has_memory(&"waterslide_thrill"):
		push_error("Expected Waterslide to splash into Turquoise Ocean and unlock waterslide_thrill.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST waterslide=ok end_pos=%s shells=%d" % [_swimmer.global_position, SaveGame.get_shells()])
	# 2b1k. Launch the Tropical Hang Glider atop Lighthouse Island and soar back over the resort!
	var glider: Node = resort.get_hang_glider()
	if glider == null:
		push_error("Expected HangGlider node atop Lighthouse Island.")
		_ambience.quit_game(1)
		return
	_swimmer._locomotion = _swimmer.Locomotion.WALKING
	_swimmer._set_land_collider(true)
	var g_launch: Vector3 = glider.get_launch_anchor()
	_swimmer.global_position = Vector3(g_launch.x, 1.52 + 1.08, g_launch.z)
	await _wait(0.12)
	await _tap_action("interact")
	if not _swimmer.is_hang_gliding() or not glider.is_flying():
		push_error("Expected pressing interact at Lighthouse Glider Ramp to take off.")
		_ambience.quit_game(1)
		return
	_rig.yaw = 0.20
	_rig.pitch = -0.22
	await _wait(1.65)
	Input.action_press("move_left")
	await _wait(0.25)
	Input.action_release("move_left")
	await _shot("05b19_hang_glider")
	if _swimmer.global_position.y < 6.0 or not SaveGame.has_memory(&"sky_glider"):
		push_error("Expected Hang Glider thermal launch to soar above 6m and unlock sky_glider, got y=%.2f" % _swimmer.global_position.y)
		_ambience.quit_game(1)
		return
	await _tap_action("interact")
	await _wait(0.10)
	if _swimmer.is_hang_gliding() or glider.is_flying():
		push_error("Expected pressing interact while hang gliding to release glider cleanly.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST hang_glider=ok shells=%d" % SaveGame.get_shells())
	# 2b1l. Launch Beach Fireworks Show over the night ocean and dance on the illuminated Sunset Bar Dance Floor!
	var fw: Node = resort.get_fireworks()
	var df: Node = resort.get_dance_floor()
	if fw == null or df == null:
		push_error("Expected BeachFireworks and DanceFloor nodes to exist.")
		_ambience.quit_game(1)
		return
	GameSettings.set_preference("time_of_day", "night")
	_swimmer._locomotion = _swimmer.Locomotion.WALKING
	_swimmer._set_land_collider(true)
	_swimmer.global_position = Vector3(4.2, 1.38, 47.7)
	_swimmer._walk_yaw = PI
	_rig.yaw = PI
	_rig.pitch = 0.24
	await _wait(0.85)
	await _tap_action("interact")
	await _wait(1.35)
	if not fw.is_show_active() or not SaveGame.has_memory(&"fireworks_show"):
		push_error("Expected Beach Fireworks show to fire multicolored bursts and unlock fireworks_show.")
		GameSettings.set_preference("time_of_day", "auto")
		_ambience.quit_game(1)
		return
	await _shot("05b20_beach_fireworks")
	var df_pos: Vector3 = df.get_floor_center()
	_swimmer.global_position = Vector3(df_pos.x, 1.42, df_pos.z)
	_swimmer._walk_yaw = -PI * 0.25
	_rig.yaw = -PI * 0.75
	_rig.pitch = -0.18
	await _wait(0.15)
	await _tap_action("interact")
	await _wait(0.45)
	if not _swimmer.is_dancing() or not SaveGame.has_memory(&"sunset_dancer"):
		push_error("Expected Sunset Bar Dance Floor interaction to enter DANCING and unlock sunset_dancer.")
		GameSettings.set_preference("time_of_day", "auto")
		_ambience.quit_game(1)
		return
	await _shot("05b21_dance_floor")
	await _tap_action("interact")
	await _wait(0.08)
	GameSettings.set_preference("time_of_day", "auto")
	await _wait(0.45)
	print("AUTOTEST fireworks_and_dance=ok shells=%d" % SaveGame.get_shells())
	_swimmer._locomotion = _swimmer.Locomotion.WALKING
	_swimmer._set_land_collider(true)
	_swimmer.global_position = Vector3(-6.9, 1.38, 5.8)
	print("AUTOTEST bonfire_and_sandcastles=ok shells=%d" % SaveGame.get_shells())
	print("AUTOTEST minimap_and_weather=ok")
	print("AUTOTEST vip_cabana_and_pet=ok trophies=%d/4 theme=%s" % [vip_cabana.get_visible_trophy_count(), vip_cabana.get_current_theme()])
	print("AUTOTEST jetski_and_lighthouse=ok shells=%d" % SaveGame.get_shells())
	var duck := _main.get_node("PoolEnvironment/PoolsideProps/RubberDuck")
	var hoop := _main.get_node("PoolEnvironment/PoolsideProps/PoolHoop")
	duck.nudge(Vector2(1.2, 0.4))
	hoop.trigger_score()
	await _wait(0.12)
	if duck.get_squeak_count() < 1 or hoop.get_score() < 1:
		push_error("Expected RubberDuck squeak and PoolHoop goal scoring to trigger cleanly.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST toys duck_squeaks=%d hoop_goals=%d" % [duck.get_squeak_count(), hoop.get_score()])
	_swimmer.start_lounger_rest(Vector3(-7.95, 0.78, -6.2), PI * 0.5, Vector3(-6.85, 1.38, -6.2))
	_rig.yaw = -PI * 0.35
	await _wait(0.35)
	if not _swimmer.is_resting_on_lounger():
		push_error("Expected swimmer to rest on the deck lounger.")
		_ambience.quit_game(1)
		return
	await _shot("05b2_lounger_rest")
	_swimmer.stand_up_from_lounger()
	_swimmer.jump_into_pool(Vector2(1.0, 0.2))
	await _wait(1.45)
	if _swimmer.is_walking_on_deck() or _swimmer.is_busy_in_transition():
		push_error("Expected swimmer to return cleanly to swimming after leaping from deck.")
		_ambience.quit_game(1)
		return
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return

	# 2b2. Meet the southeast umbrella swimmer for the painted seashell, dive near the orange float, and return it.
	_rig.yaw = 0.0
	if not await _swim_to_xz(5.2, 9.6):
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.48
	await _wait(0.35)
	if not _shell_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "My painted seashell drifted off near the orange float—maybe the swimmer across the pool saw it sink.":
		push_error("Expected southeast swimmer hint at surface, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return

	_rig.yaw = 0.0
	if not await _swim_to_xz(-3.2, 8.2):
		_ambience.quit_game(1)
		return
	if not await _dive_to_y(-3.0):
		_ambience.quit_game(1)
		return
	await _wait(0.3)
	if not _shell_glint_audio.playing or not _shell_approached or _prompt_label.text == "":
		push_error("Expected painted shell recognition prompt and glint audio before pickup.")
		_ambience.quit_game(1)
		return
	await _shot("05d2_at_painted_shell")

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.2)
	if not _painted_shell.is_collected() or _painted_shell.visible or _shell_glint_audio.playing or _carrying_label.text != "Carrying: Painted seashell":
		push_error("Painted shell pickup did not update floor and HUD cleanly.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"painted_shell", "carrying"):
		_ambience.quit_game(1)
		return

	_rig.pitch = -0.3
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return
	if not await _swim_to_xz(5.2, 9.6):
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.48
	await _wait(0.35)
	if not _shell_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "Oh! Is that my painted seashell?" or _prompt_label.text == "":
		push_error("Expected shell carrying dialogue and prompt, got: '%s' / '%s'" % [_discovery_label.text, _prompt_label.text])
		_ambience.quit_game(1)
		return

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.35)
	await _shot("05d3_shell_returned")
	if not _shell_owner.has_item_returned() or _carrying_label.visible or _progress_label.text != "Returned: 3 / 5" or _encounter_complete.visible:
		push_error("Shell handover did not update owner/HUD cleanly or opened EncounterComplete early.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"painted_shell", "returned"):
		_ambience.quit_game(1)
		return

	# 2c. Open Pool Journal directly via Tab/Y shortcut, inspect 5 entries, and close.
	await _tap_action("journal")
	var journal := _main.get_node("PauseMenu/JournalOverlay")
	if not get_tree().paused or not journal.visible or journal.get_entry_count() != 5:
		push_error("Pool Journal did not open cleanly with 5 entries.")
		_ambience.quit_game(1)
		return
	await _shot("05e_journal")
	await _tap_action("journal")
	if get_tree().paused or journal.visible:
		push_error("Pool Journal did not close cleanly on second journal press.")
		_ambience.quit_game(1)
		return

	# 2d. Swim to the northeast deck swimmer for the silver starfish hint, dive, and return it.
	_rig.yaw = 0.0
	if not await _swim_to_xz(5.2, -4.6):
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.48
	await _wait(0.35)
	if not _starfish_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "My silver starfish slipped off my chain by the northeast ladder.":
		push_error("Expected northeast swimmer hint at surface, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return

	_rig.yaw = 0.0
	if not await _swim_to_xz(4.1, -6.5):
		_ambience.quit_game(1)
		return
	if not await _dive_to_y(-3.0):
		_ambience.quit_game(1)
		return
	await _wait(0.3)
	if not _starfish_glint_audio.playing or not _starfish_approached or _prompt_label.text == "":
		push_error("Expected starfish recognition prompt and glint audio before pickup.")
		_ambience.quit_game(1)
		return
	await _shot("05f_at_starfish")

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.2)
	if not _starfish.is_collected() or _starfish.visible or _starfish_glint_audio.playing or _carrying_label.text != "Carrying: Silver starfish":
		push_error("Starfish pickup did not update floor and HUD cleanly.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"starfish_charm", "carrying"):
		_ambience.quit_game(1)
		return

	_rig.pitch = -0.3
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return
	if not await _swim_to_xz(5.2, -4.6):
		_ambience.quit_game(1)
		return
	_rig.yaw = -PI * 0.48
	await _wait(0.35)
	if not _starfish_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "Wait—is that my silver starfish?" or _prompt_label.text == "":
		push_error("Expected starfish carrying dialogue and prompt, got: '%s' / '%s'" % [_discovery_label.text, _prompt_label.text])
		_ambience.quit_game(1)
		return

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.35)
	await _shot("05g_starfish_returned")
	if not _starfish_owner.has_item_returned() or _carrying_label.visible or _progress_label.text != "Returned: 4 / 5" or _encounter_complete.visible:
		push_error("Starfish handover did not update owner/HUD cleanly or opened EncounterComplete early.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"starfish_charm", "returned"):
		_ambience.quit_game(1)
		return

	# 3. Swim to the north poolside girl for her bracelet hint.
	_rig.yaw = 0.0
	if not await _swim_to_xz(-2.4, -11.4):
		_ambience.quit_game(1)
		return
	await _wait(0.3)
	await _shot("06_bracelet_owner_hint")
	if not _bracelet_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "My blue fish bracelet slipped off when I jumped in.":
		push_error("Expected bracelet owner hint at surface, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return

	# 3b. Exercise the playable diving board jump before diving for the bracelet.
	if not await _swim_to_xz(0.35, -11.4):
		_ambience.quit_game(1)
		return
	await _wait(0.2)
	if _prompt_label.text != "Press E / X to climb the diving board":
		push_error("Expected diving board climb prompt near north board, got: '%s'" % _prompt_label.text)
		_ambience.quit_game(1)
		return
	_rig.yaw = PI * 0.34
	await _tap_action("interact")
	if not _swimmer.is_diving_from_board():
		push_error("Expected swimmer to launch diving board jump on interact.")
		_ambience.quit_game(1)
		return
	await _wait(1.05)
	await _shot("06b_board_walk")
	var wait_air := 0.0
	while not _swimmer.is_airborne_from_board() and wait_air < 1.5:
		await get_tree().physics_frame
		wait_air += get_physics_process_delta_time()
	if not _swimmer.is_airborne_from_board() or not _swimmer.trigger_board_flip():
		push_error("Expected swimmer to become airborne off the diving board and trigger a mid-air flip.")
		_ambience.quit_game(1)
		return
	await _wait(0.24)
	await _shot("06c_diving_board_arc")
	if not _swimmer.has_board_flipped():
		push_error("Expected mid-air flip state to remain recorded during the diving board jump.")
		_ambience.quit_game(1)
		return
	var wait_board := 0.0
	while _swimmer.is_diving_from_board() and wait_board < 3.0:
		await get_tree().physics_frame
		wait_board += get_physics_process_delta_time()
	if _swimmer.is_diving_from_board() or _swimmer.global_position.y >= Water.LEVEL:
		push_error("Expected diving board jump to finish underwater in the pool.")
		_ambience.quit_game(1)
		return
	_rig.yaw = 0.0
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return

	# 4. Dive under the diving board to pick up the fish bracelet.
	if not await _swim_to_xz(0.3, -10.4):
		_ambience.quit_game(1)
		return
	if not await _dive_to_y(-3.0):
		_ambience.quit_game(1)
		return
	await _wait(0.3)
	if not _bracelet_glint_audio.playing or not _bracelet_approached or _prompt_label.text == "":
		push_error("Expected bracelet recognition prompt and glint audio before pickup.")
		_ambience.quit_game(1)
		return
	await _shot("07_at_bracelet")

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.2)
	if not _bracelet.is_collected() or _bracelet.visible or _bracelet_glint_audio.playing or _carrying_label.text != "Carrying: Fish bracelet":
		push_error("Bracelet pickup did not update floor and HUD cleanly.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"fish_bracelet", "carrying"):
		_ambience.quit_game(1)
		return

	# 5. Return the fish bracelet to complete both encounters.
	_rig.pitch = -0.3
	if not await _rise_to_surface():
		_ambience.quit_game(1)
		return
	if not await _swim_to_xz(-2.4, -11.4):
		_ambience.quit_game(1)
		return
	await _wait(0.3)
	if not _bracelet_owner.is_swimmer_engaged_at_surface() or _discovery_label.text != "Did you find my blue fish bracelet?" or _prompt_label.text == "":
		push_error("Expected bracelet carrying dialogue and handover prompt, got: '%s' / '%s'" % [_discovery_label.text, _prompt_label.text])
		_ambience.quit_game(1)
		return

	await _tap_action("interact")
	await _tap_action("interact")
	await _wait(0.35)
	await _shot("08_bracelet_returned")
	if not _bracelet_owner.has_bracelet_returned() or _carrying_label.visible or _progress_label.text != "Returned: 5 / 5":
		push_error("Bracelet handover did not update owner and progress HUD cleanly.")
		_ambience.quit_game(1)
		return
	if _encounter_cues.count(&"return") != 5 or _encounter_cues.count(&"complete") != 0:
		push_error("Expected five return chimes and no completion flourish yet.")
		_ambience.quit_game(1)
		return
	if not _check_saved_state(&"fish_bracelet", "returned"):
		_ambience.quit_game(1)
		return

	# Pause during the final 1.8 s beat and confirm EncounterComplete waits while paused.
	await _tap_action("pause")
	if not get_tree().paused:
		push_error("Pause failed during post-return reaction beat.")
		_ambience.quit_game(1)
		return
	await _wait(1.6)
	if _encounter_complete.visible or _encounter_cues.count(&"complete") != 0:
		push_error("EncounterComplete timer or flourish ran while paused.")
		_ambience.quit_game(1)
		return
	await _tap_action("pause")

	await _wait(1.7)
	await _shot("09_all_treasures_returned")
	var return_button: Button = _encounter_complete.get_node("%ReturnToTitleButton")
	var heading: Label = _encounter_complete.get_node("Card/Content/Heading")
	if not _encounter_complete.visible or not return_button.has_focus() or heading.text != "All treasures returned":
		push_error("EncounterComplete card did not open with 'All treasures returned' and ReturnToTitleButton focused.")
		_ambience.quit_game(1)
		return
	if _encounter_cues.count(&"complete") != 1:
		push_error("Expected completion flourish once when EncounterComplete opened, got %d" % _encounter_cues.count(&"complete"))
		_ambience.quit_game(1)
		return
	if not is_equal_approx(_atmosphere.get_target_progress(), 1.0) or _atmosphere.get_progress() < 0.7:
		push_error("Expected PoolAtmosphere to warm toward golden hour (1.0), got %.2f (target %.2f)." % [
			_atmosphere.get_progress(), _atmosphere.get_target_progress(),
		])
		_ambience.quit_game(1)
		return
	Locale.set_test_override("es")
	if Locale.t("Pool Journal") != "Diario de la piscina" or Locale.t("Did you find my blue fish bracelet?") != "¿Encontraste mi pulsera del pez azul?":
		push_error("Expected Spanish Locale translations to resolve cleanly.")
		_ambience.quit_game(1)
		return
	Locale.set_test_override("en")
	print("AUTOTEST locale es_ok=true text_scale=%.2f" % GameSettings.text_scale)
	var fairy_lights := _main.get_node("PoolEnvironment/PoolsideProps/FairyLights")
	if fairy_lights.get_evening_intensity() < 0.8:
		push_error("Expected sunset fairy lights to illuminate at golden hour, got %.2f" % fairy_lights.get_evening_intensity())
		_ambience.quit_game(1)
		return
	if _ambience.get_crickets_db() < -32.0:
		push_error("Expected evening crickets to fade in at golden hour, got %.1f dB" % _ambience.get_crickets_db())
		_ambience.quit_game(1)
		return
	if _swim_cues.count(&"board_spring") < 1:
		push_error("Expected diving board launch to play board_spring audio cue.")
		_ambience.quit_game(1)
		return
	print("AUTOTEST atmosphere progress=%.2f target=%.2f fairy_lights=%.2f crickets_db=%.1f float_pos=%s" % [
		_atmosphere.get_progress(), _atmosphere.get_target_progress(), fairy_lights.get_evening_intensity(), _ambience.get_crickets_db(), _pool_float.position,
	])
	# Verify Photo Mode hides HUD and restores it cleanly when exiting.
	await _tap_action("pause")
	var pause_menu := _main.get_node("PauseMenu")
	pause_menu.enter_photo_mode()
	await _wait(0.15)
	if not pause_menu.is_in_photo_mode() or _main.get_node("HUD").visible:
		push_error("Photo Mode did not hide HUD cleanly.")
		_ambience.quit_game(1)
		return
	await _shot("09b_photo_mode")
	pause_menu.exit_photo_mode()
	await _tap_action("pause")
	if pause_menu.is_in_photo_mode() or not _main.get_node("HUD").visible or get_tree().paused:
		push_error("Photo Mode did not restore HUD and resume cleanly.")
		_ambience.quit_game(1)
		return

	# Open Credits from EncounterComplete, capture screenshot, and close cleanly.
	_encounter_complete.get_node("%CreditsButton").pressed.emit()
	await _wait(0.1)
	var credits := _encounter_complete.get_node("%CreditsOverlay")
	if not credits.visible:
		push_error("CreditsOverlay did not open from EncounterComplete.")
		_ambience.quit_game(1)
		return
	await _shot("09c_credits")
	credits.get_node("%CreditsBackButton").pressed.emit()
	await _wait(0.1)
	if credits.visible:
		push_error("CreditsOverlay did not close cleanly.")
		_ambience.quit_game(1)
		return

	# Verify Night Swim mode (underwater lamps, stars, fireflies) and swimmer style customization.
	var prev_tod := GameSettings.time_of_day
	var prev_style := GameSettings.swimmer_style
	GameSettings.set_preference("time_of_day", "night")
	GameSettings.set_preference("swimmer_style", "ocean")
	_encounter_complete.close()
	_rig.yaw = PI * 0.22
	_rig.pitch = -0.22
	await _wait(1.05)
	var night_details := _main.get_node("PoolEnvironment/PoolsideProps/NightDetails")
	if _atmosphere.get_night_mix() < 0.85 or night_details.get_night_intensity() < 0.85:
		push_error("Expected Night Swim mode to activate underwater lamps and night atmosphere.")
		GameSettings.set_preference("time_of_day", prev_tod)
		GameSettings.set_preference("swimmer_style", prev_style)
		_ambience.quit_game(1)
		return
	var expected_ocean: Color = GameSettings.SWIMMER_STYLES["ocean"]["suit"]
	if not _swimmer.get_suit_color().is_equal_approx(expected_ocean):
		push_error("Expected swimmer suit color to update immediately to Ocean preset.")
		GameSettings.set_preference("time_of_day", prev_tod)
		GameSettings.set_preference("swimmer_style", prev_style)
		_ambience.quit_game(1)
		return
	await _shot("09d_night_swim")
	print("AUTOTEST night_swim mix=%.2f lamps=%.2f style=%s" % [
		_atmosphere.get_night_mix(), night_details.get_night_intensity(), GameSettings.swimmer_style,
	])
	# Verify Live Continuous Day/Night Cycle ("cycle") advances smoothly through night & dawn.
	GameSettings.set_preference("time_of_day", "cycle")
	_atmosphere.advance_cycle_for_test(82.0)
	if _atmosphere.get_cycle_phase() <= 0.4 or _atmosphere.get_night_mix() < 0.8:
		push_error("Expected Live Cycle mode to advance smoothly into starry night phase.")
		GameSettings.set_preference("time_of_day", prev_tod)
		GameSettings.set_preference("swimmer_style", prev_style)
		_ambience.quit_game(1)
		return
	_atmosphere.advance_cycle_for_test(68.0)
	print("AUTOTEST live_cycle phase=%.2f night_mix=%.2f" % [_atmosphere.get_cycle_phase(), _atmosphere.get_night_mix()])
	GameSettings.set_preference("time_of_day", prev_tod)
	GameSettings.set_preference("swimmer_style", prev_style)

	# Verify sunset epilogue dialogue and Summer Memories tab in Pool Journal.
	_main._refresh_active_hud()
	if _discovery_label.text != "Look at the fairy lights coming on—everyone's staying until the stars come out!":
		push_error("Expected golden-hour epilogue dialogue for BraceletOwner, got: '%s'" % _discovery_label.text)
		_ambience.quit_game(1)
		return
	var unlocked_mems := SaveGame.get_unlocked_memories()
	if unlocked_mems.size() < 9:
		push_error("Expected at least 9 Summer Memories unlocked during full playthrough, got %d (%s)" % [unlocked_mems.size(), ", ".join(unlocked_mems)])
		_ambience.quit_game(1)
		return
	await _tap_action("journal")
	var journal_end := _main.get_node("PauseMenu/JournalOverlay")
	journal_end.show_resort_tab()
	await _wait(0.1)
	if not journal_end.is_showing_resort() or journal_end.get_entry_count() < 3:
		push_error("Expected Pool Journal Resort tab to display resort quests cleanly.")
		_ambience.quit_game(1)
		return
	await _shot("09e1_journal_resort")
	journal_end.show_memories_tab()
	await _wait(0.1)
	if not journal_end.is_showing_memories() or journal_end.get_entry_count() != _main.MEMORIES.size():
		push_error("Expected Pool Journal Memories tab to display all %d memories cleanly." % _main.MEMORIES.size())
		_ambience.quit_game(1)
		return
	await _shot("09e_journal_memories")
	await _tap_action("journal")
	print("AUTOTEST memories unlocked=%d/%d epilogue_ok=true" % [unlocked_mems.size(), _main.MEMORIES.size()])
	_encounter_complete.open()

	print("AUTOTEST audio 09_all_treasures_returned pickup=%d return=%d complete=%d" % [
		_encounter_cues.count(&"pickup"),
		_encounter_cues.count(&"return"),
		_encounter_cues.count(&"complete"),
	])
	print("AUTOTEST swimmer_audio strokes=%d dive=%d bubbles=%d resurface=%d board_spring=%d" % [
		_swim_cues.count(&"stroke"), _swim_cues.count(&"dive"),
		_swim_cues.count(&"bubbles"), _swim_cues.count(&"resurface"),
		_swim_cues.count(&"board_spring"),
	])
	print("AUTOTEST goggles=%s key=%s shell=%s starfish=%s bracelet=%s progress='%s' encounter_complete=%s fps=%d" % [
		_goggles_owner.has_item_returned(),
		_key_owner.has_item_returned(),
		_shell_owner.has_item_returned(),
		_starfish_owner.has_item_returned(),
		_bracelet_owner.has_bracelet_returned(),
		_progress_label.text,
		_encounter_complete.visible,
		Engine.get_frames_per_second(),
	])
	if vip_cabana.get_visible_trophy_count() != 4:
		push_error("Expected all 4 physical 3D trophies in VIP Cabana after returning all 5 pool items, got %d" % vip_cabana.get_visible_trophy_count())
		_ambience.quit_game(1)
		return
	_ambience.quit_game()


func _swim_to_xz(target_x: float, target_z: float, tolerance: float = 0.4, max_seconds: float = 14.0) -> bool:
	var elapsed := 0.0
	while elapsed < max_seconds:
		var pos := _swimmer.global_position
		var dx := target_x - pos.x
		var dz := target_z - pos.z
		if absf(dx) <= tolerance and absf(dz) <= tolerance:
			_release_move_actions()
			return true
		_set_action("move_right", dx > 0.2)
		_set_action("move_left", dx < -0.2)
		_set_action("move_back", dz > 0.2)
		_set_action("move_forward", dz < -0.2)
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
	_release_move_actions()
	push_error("Timed out swimming to (%.2f, %.2f); ended at %s." % [target_x, target_z, _swimmer.global_position])
	return false


func _dive_to_y(target_y: float, max_seconds: float = 6.0) -> bool:
	Input.action_press("dive")
	var elapsed := 0.0
	while elapsed < max_seconds and _swimmer.global_position.y > target_y:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
	Input.action_release("dive")
	if _swimmer.global_position.y > target_y + 0.25:
		push_error("Timed out diving to y=%.2f; ended at %s." % [target_y, _swimmer.global_position])
		return false
	return true


func _rise_to_surface(max_seconds: float = 6.0) -> bool:
	Input.action_press("rise")
	var elapsed := 0.0
	while elapsed < max_seconds and not _swimmer.is_at_surface():
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
	Input.action_release("rise")
	if not _swimmer.is_at_surface():
		push_error("Timed out rising to surface; ended at %s." % _swimmer.global_position)
		return false
	return true


func _set_action(action: StringName, pressed: bool) -> void:
	if pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not pressed and Input.is_action_pressed(action):
		Input.action_release(action)


func _release_move_actions() -> void:
	for action in [&"move_forward", &"move_back", &"move_left", &"move_right"]:
		Input.action_release(action)


## Check that SaveGame persisted the expected encounter state on its isolated save path.
func _check_saved_state(encounter_id: StringName, expected: String) -> bool:
	if not SaveGame.has_save() or SaveGame.get_encounter_state(encounter_id) != expected:
		push_error("Expected SaveGame state '%s' for '%s', got '%s'." % [
			expected, encounter_id, SaveGame.get_encounter_state(encounter_id),
		])
		return false
	var cfg := ConfigFile.new()
	var save_path := SaveGame.get_save_path()
	if cfg.load(save_path) != OK or cfg.get_value("save", "version", -1) != SaveGame.SAVE_VERSION or cfg.get_value("encounters", String(encounter_id), "") != expected:
		push_error("Unexpected save file contents at %s for '%s'='%s'." % [save_path, encounter_id, expected])
		return false
	print("AUTOTEST save %s=%s path=%s" % [encounter_id, expected, save_path])
	return true


## Check the loaded settings without writing to the player's preferences.
func _check_audio_settings() -> bool:
	var sends := {&"World": &"Master", &"Ambience": &"World", &"Effects": &"World", &"UI": &"Master", &"Music": &"Master"}
	for bus_name: StringName in sends:
		var bus := AudioServer.get_bus_index(bus_name)
		if bus < 0 or AudioServer.get_bus_send(bus) != sends[bus_name]:
			push_error("Unexpected routing for the %s audio bus." % bus_name)
			return false

	var world := AudioServer.get_bus_index(&"World")
	if AudioServer.get_bus_effect_count(world) != 1 or AudioServer.get_bus_effect(world, 0) is not AudioEffectLowPassFilter:
		push_error("Expected an underwater low-pass filter on the World bus.")
		return false
	if AudioServer.is_bus_effect_enabled(world, 0):
		push_error("Expected an open sound at the start of the swim.")
		return false

	var music := AudioServer.get_bus_index(&"Music")
	if AudioServer.get_bus_effect_count(music) != 1 or AudioServer.get_bus_effect(music, 0) is not AudioEffectLowPassFilter:
		push_error("Expected an underwater low-pass filter on the Music bus.")
		return false
	if AudioServer.is_bus_effect_enabled(music, 0):
		push_error("Expected an open music tone at the start of the swim.")
		return false
	if not PoolMusic.is_playing():
		push_error("Expected PoolMusic to be playing at startup.")
		return false

	var volumes := {
		&"Master": GameSettings.master_volume,
		&"Music": GameSettings.music_volume,
		&"Ambience": GameSettings.ambience_volume,
		&"Effects": GameSettings.effects_volume,
	}
	for bus_name: StringName in volumes:
		var bus := AudioServer.get_bus_index(bus_name)
		var volume: float = volumes[bus_name]
		if bus < 0 or AudioServer.is_bus_mute(bus) != (volume == 0.0):
			push_error("Unexpected mute state for the %s audio bus." % bus_name)
			return false
		if volume > 0.0 and not is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(volume)):
			push_error("Unexpected volume for the %s audio bus." % bus_name)
			return false
	print("AUTOTEST audio settings master=%.2f music=%.2f ambience=%.2f effects=%.2f routing=ok" % [
		GameSettings.master_volume, GameSettings.music_volume, GameSettings.ambience_volume, GameSettings.effects_volume,
	])
	return true


func _check_ambience(step: String, underwater: bool, paused: bool = false) -> bool:
	var world := AudioServer.get_bus_index(&"World")
	if AudioServer.is_bus_effect_enabled(world, 0) != underwater:
		push_error("Unexpected underwater filter state at %s." % step)
		return false

	var music := AudioServer.get_bus_index(&"Music")
	if AudioServer.is_bus_effect_enabled(music, 0) != underwater:
		push_error("Unexpected music underwater filter state at %s." % step)
		return false
	if not PoolMusic.is_playing():
		push_error("Expected PoolMusic to stay playing at %s." % step)
		return false
	var expected_music_db: float = PoolMusic.BASE_VOLUME_DB \
		- (PoolMusic.UNDERWATER_ATTENUATION_DB if underwater else 0.0) \
		- (PoolMusic.PAUSE_ATTENUATION_DB if paused else 0.0)
	if absf(PoolMusic.get_track_volume_db() - expected_music_db) > 0.2:
		push_error("Unexpected music attenuation at %s: got %.2f dB, expected %.2f dB." % [
			step, PoolMusic.get_track_volume_db(), expected_music_db,
		])
		return false

	var dominant := _ambience_underwater if underwater else _ambience_surface
	var quiet := _ambience_surface if underwater else _ambience_underwater
	if not dominant.playing or not quiet.playing or dominant.stream_paused or quiet.stream_paused:
		push_error("Expected both ambience loops to keep playing at %s." % step)
		return false
	var expected_gain := -8.0 if paused else 0.0
	if absf(dominant.volume_db - expected_gain) > 0.1 or quiet.volume_db > -60.0:
		push_error("Unexpected ambience mix or pause attenuation at %s." % step)
		return false

	print("AUTOTEST audio %s underwater=%s ambience_db=%.1f music_db=%.1f" % [
		step, underwater, dominant.volume_db, PoolMusic.get_track_volume_db(),
	])
	return true


## Exercise the pause action through the same input path as the player.
func _check_pause() -> bool:
	await _tap_action("pause")
	if not get_tree().paused:
		push_error("The pause action did not freeze the encounter.")
		return false
	var position_before := _swimmer.global_position
	var cues_before := _swim_cues.size()
	await _wait(0.25)
	if not _check_ambience("03b_paused", true, true):
		return false
	await _shot("03b_paused")
	if _swim_cues.size() != cues_before:
		push_error("A swimmer cue played while paused.")
		return false
	if not _swimmer.global_position.is_equal_approx(position_before):
		push_error("The swimmer moved while paused.")
		return false
	await _tap_action("pause")
	if get_tree().paused:
		push_error("The pause action did not resume the encounter.")
		return false
	return true


func _tap_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event, true)
	await get_tree().process_frame
	event.pressed = false
	get_viewport().push_input(event, true)
	await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := _shots_dir.path_join(name + ".png")
	get_viewport().get_texture().get_image().save_png(path)
	var camera_y: float = _rig.camera.global_position.y
	print("AUTOTEST %s swimmer=%s camera_y=%.2f" % [name, _swimmer.global_position, camera_y])
