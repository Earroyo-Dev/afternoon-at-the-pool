extends Node3D
## Runs the pool encounter, switches between above-water and underwater views,
## and updates the HUD as the player finds and carries the bracelet.

signal encounter_cue_played(cue: StringName)

enum State {
	LOOKING,
	CARRYING,
	RETURNED,
}

const ENCOUNTER_ID := &"fish_bracelet"
const BRACELET_DESCRIPTION := "A bracelet with a tiny blue fish bead."
const PICKUP_PROMPT := "Press E / X to pick up"
const HANDOVER_PROMPT := "Press E / X to give the bracelet"
const CARRYING_TEXT := "Carrying: Fish bracelet"
const COMPLETION_DELAY := 1.8
const TITLE_SCENE := "res://scenes/title_screen.tscn"

var _state: State = State.LOOKING
var _near_bracelet := false
var _completion_pending := false
var _completion_elapsed := 0.0

@onready var _bracelet: Node3D = $Bracelet
@onready var _owner: Node3D = $PoolEnvironment/BraceletOwner
@onready var _swimmer: CharacterBody3D = $Swimmer
@onready var _camera_rig: Node3D = $CameraRig
@onready var _environment: Environment = $PoolEnvironment/WorldEnvironment.environment
@onready var _underwater_tint: ColorRect = $HUD/UnderwaterTint
@onready var _controls_label: Label = $HUD/ControlsLabel
@onready var _discovery_label: Label = $HUD/DiscoveryLabel
@onready var _prompt_label: Label = $HUD/PromptLabel
@onready var _carrying_label: Label = $HUD/CarryingLabel
@onready var _encounter_complete: Control = $HUD/EncounterComplete
@onready var _pickup_audio: AudioStreamPlayer = $EncounterAudio/Pickup
@onready var _return_audio: AudioStreamPlayer = $EncounterAudio/Return
@onready var _complete_audio: AudioStreamPlayer = $EncounterAudio/Complete
@onready var _pause_menu: CanvasLayer = $PauseMenu


func _ready() -> void:
	_discovery_label.text = ""
	_prompt_label.text = ""
	_carrying_label.text = CARRYING_TEXT
	_carrying_label.visible = false
	_encounter_complete.visible = false
	DialogueReader.validate(_owner.dialogue, _owner.name)
	for player in [_pickup_audio, _return_audio, _complete_audio]:
		player.tree_exiting.connect(player.stop)
	_bracelet.swimmer_approached.connect(_on_bracelet_approached)
	_bracelet.swimmer_left.connect(_on_bracelet_left)
	_owner.swimmer_engaged_at_surface.connect(_on_owner_engaged_at_surface)
	_owner.swimmer_disengaged.connect(_on_owner_disengaged)
	_encounter_complete.return_to_title_requested.connect(_on_return_to_title_requested)
	_encounter_complete.keep_swimming_requested.connect(_on_keep_swimming_requested)
	_pause_menu.resumed.connect(_on_pause_resumed)
	_pause_menu.quit_requested.connect($PoolEnvironment/PoolAmbience.quit_game)
	$PoolEnvironment/PoolAmbience.preparing_to_quit.connect($Swimmer/SwimmerAudio.stop_cues)
	$PoolEnvironment/PoolAmbience.preparing_to_quit.connect(_stop_encounter_audio)
	encounter_cue_played.connect(PoolMusic.duck_for_cue)
	_restore_saved_state()
	if "--autotest" in OS.get_cmdline_user_args():
		add_child(load("res://tools/autotest.gd").new())
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var underwater: bool = _camera_rig.camera.global_position.y < Water.LEVEL
	_environment.fog_enabled = underwater
	_underwater_tint.visible = underwater
	if _completion_pending:
		_completion_elapsed += delta
		if _completion_elapsed >= COMPLETION_DELAY:
			_completion_pending = false
			_open_encounter_complete()


func _unhandled_input(event: InputEvent) -> void:
	if _encounter_complete.visible:
		return
	if event.is_action_pressed("interact", false):
		if _state == State.LOOKING and _near_bracelet and not _bracelet.is_collected():
			_pick_up_bracelet()
			get_viewport().set_input_as_handled()
		elif _state == State.CARRYING and _owner.is_swimmer_engaged_at_surface():
			_return_bracelet()
			get_viewport().set_input_as_handled()


func is_carrying_bracelet() -> bool:
	return _state == State.CARRYING


func is_bracelet_returned() -> bool:
	return _state == State.RETURNED


func _restore_saved_state() -> void:
	if SaveGame.consume_load_mode() != SaveGame.LoadMode.CONTINUE:
		return
	match SaveGame.get_encounter_state(ENCOUNTER_ID):
		"carrying":
			_state = State.CARRYING
			_bracelet.restore_collected()
			_carrying_label.visible = true
		"returned":
			_state = State.RETURNED
			_bracelet.restore_collected()
			_owner.restore_returned()


func _pick_up_bracelet() -> void:
	_state = State.CARRYING
	_near_bracelet = false
	_bracelet.collect()
	SaveGame.set_encounter_state(ENCOUNTER_ID, "carrying")
	_discovery_label.text = ""
	_prompt_label.text = ""
	_carrying_label.visible = true
	_play_encounter_cue(_pickup_audio, &"pickup")


func _return_bracelet() -> void:
	if _state != State.CARRYING:
		return
	_state = State.RETURNED
	SaveGame.set_encounter_state(ENCOUNTER_ID, "returned")
	_carrying_label.visible = false
	_prompt_label.text = ""
	_discovery_label.text = DialogueReader.line_for_handover(_owner.dialogue)
	_owner.show_bracelet_returned()
	_play_encounter_cue(_return_audio, &"return")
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
	_bracelet.stop_cues()
	_pickup_audio.stop()
	_return_audio.stop()
	_complete_audio.stop()


func _on_keep_swimming_requested() -> void:
	_encounter_complete.close()
	_controls_label.visible = true
	_swimmer.controls_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _owner.is_swimmer_engaged_at_surface():
		_discovery_label.text = DialogueReader.line_for_surface_approach(_owner.dialogue, int(_state))


func _on_return_to_title_requested() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


func _on_pause_resumed() -> void:
	if _encounter_complete.visible:
		_encounter_complete.restore_focus()


func _on_bracelet_approached() -> void:
	if _state != State.LOOKING or _bracelet.is_collected():
		return
	_near_bracelet = true
	_discovery_label.text = BRACELET_DESCRIPTION
	_prompt_label.text = PICKUP_PROMPT


func _on_bracelet_left() -> void:
	_near_bracelet = false
	if _state == State.LOOKING and not _owner.is_swimmer_engaged_at_surface():
		_discovery_label.text = ""
		_prompt_label.text = ""


func _on_owner_engaged_at_surface() -> void:
	_discovery_label.text = DialogueReader.line_for_surface_approach(_owner.dialogue, int(_state))
	_prompt_label.text = HANDOVER_PROMPT if _state == State.CARRYING else ""


func _on_owner_disengaged() -> void:
	if _near_bracelet and _state == State.LOOKING and not _bracelet.is_collected():
		_discovery_label.text = BRACELET_DESCRIPTION
		_prompt_label.text = PICKUP_PROMPT
	else:
		_discovery_label.text = ""
		_prompt_label.text = ""
