extends Node3D
## Runs the pool encounter, switches between above-water and underwater views,
## and updates the HUD as the player finds and carries the bracelet.

enum State {
	LOOKING,
	CARRYING,
	RETURNED,
}

const BRACELET_DESCRIPTION := "A bracelet with a tiny blue fish bead."
const PICKUP_PROMPT := "Press E / X to pick up"
const CARRYING_TEXT := "Carrying: Fish bracelet"

var _state: State = State.LOOKING
var _near_bracelet := false

@onready var _bracelet: Node3D = $Bracelet
@onready var _owner: Node3D = $PoolEnvironment/BraceletOwner
@onready var _swimmer: CharacterBody3D = $Swimmer
@onready var _camera_rig: Node3D = $CameraRig
@onready var _environment: Environment = $PoolEnvironment/WorldEnvironment.environment
@onready var _underwater_tint: ColorRect = $HUD/UnderwaterTint
@onready var _discovery_label: Label = $HUD/DiscoveryLabel
@onready var _prompt_label: Label = $HUD/PromptLabel
@onready var _carrying_label: Label = $HUD/CarryingLabel


func _ready() -> void:
	_discovery_label.text = ""
	_prompt_label.text = ""
	_carrying_label.text = CARRYING_TEXT
	_carrying_label.visible = false
	DialogueReader.validate(_owner.dialogue, _owner.name)
	_bracelet.swimmer_approached.connect(_on_bracelet_approached)
	_bracelet.swimmer_left.connect(_on_bracelet_left)
	_owner.swimmer_engaged_at_surface.connect(_on_owner_engaged_at_surface)
	_owner.swimmer_disengaged.connect(_on_owner_disengaged)
	if "--autotest" in OS.get_cmdline_user_args():
		add_child(load("res://tools/autotest.gd").new())
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	var underwater: bool = _camera_rig.camera.global_position.y < Water.LEVEL
	_environment.fog_enabled = underwater
	_underwater_tint.visible = underwater


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact", false):
		if _state == State.LOOKING and _near_bracelet and not _bracelet.is_collected():
			_pick_up_bracelet()
			get_viewport().set_input_as_handled()


func is_carrying_bracelet() -> bool:
	return _state == State.CARRYING


func _pick_up_bracelet() -> void:
	_state = State.CARRYING
	_near_bracelet = false
	_bracelet.collect()
	_discovery_label.text = ""
	_prompt_label.text = ""
	_carrying_label.visible = true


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
	_prompt_label.text = ""


func _on_owner_disengaged() -> void:
	if _near_bracelet and _state == State.LOOKING and not _bracelet.is_collected():
		_discovery_label.text = BRACELET_DESCRIPTION
		_prompt_label.text = PICKUP_PROMPT
	else:
		_discovery_label.text = ""
		_prompt_label.text = ""
