extends Node3D
## Sets up controls, switches between above-water and underwater views, and
## shows the player what they have found.

const BRACELET_DESCRIPTION := "A bracelet with a tiny blue fish bead."

const KEY_BINDINGS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"rise": [KEY_SPACE],
	"dive": [KEY_CTRL, KEY_C],
}

const JOY_AXIS_BINDINGS := {
	"move_forward": [JOY_AXIS_LEFT_Y, -1.0],
	"move_back": [JOY_AXIS_LEFT_Y, 1.0],
	"move_left": [JOY_AXIS_LEFT_X, -1.0],
	"move_right": [JOY_AXIS_LEFT_X, 1.0],
	"camera_up": [JOY_AXIS_RIGHT_Y, -1.0],
	"camera_down": [JOY_AXIS_RIGHT_Y, 1.0],
	"camera_left": [JOY_AXIS_RIGHT_X, -1.0],
	"camera_right": [JOY_AXIS_RIGHT_X, 1.0],
	"dive": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
}

const JOY_BUTTON_BINDINGS := {
	"rise": JOY_BUTTON_A,
	"dive": JOY_BUTTON_B,
}

@onready var _swimmer: CharacterBody3D = $Swimmer
@onready var _camera_rig: Node3D = $CameraRig
@onready var _environment: Environment = $PoolEnvironment/WorldEnvironment.environment
@onready var _underwater_tint: ColorRect = $HUD/UnderwaterTint
@onready var _discovery_label: Label = $HUD/DiscoveryLabel


func _enter_tree() -> void:
	_register_input_actions()


func _ready() -> void:
	_discovery_label.text = ""
	$Bracelet.swimmer_approached.connect(_on_bracelet_approached)
	$Bracelet.swimmer_left.connect(_on_bracelet_left)
	if "--autotest" in OS.get_cmdline_user_args():
		add_child(load("res://tools/autotest.gd").new())
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	var underwater: bool = _camera_rig.camera.global_position.y < Water.LEVEL
	_environment.fog_enabled = underwater
	_underwater_tint.visible = underwater


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_bracelet_approached() -> void:
	_discovery_label.text = BRACELET_DESCRIPTION


func _on_bracelet_left() -> void:
	_discovery_label.text = ""


func _register_input_actions() -> void:
	for action in ["camera_up", "camera_down", "camera_left", "camera_right"]:
		_ensure_action(action)
	for action in KEY_BINDINGS:
		_ensure_action(action)
		for key in KEY_BINDINGS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
	for action in JOY_AXIS_BINDINGS:
		_ensure_action(action)
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_BINDINGS[action][0]
		event.axis_value = JOY_AXIS_BINDINGS[action][1]
		InputMap.action_add_event(action, event)
	for action in JOY_BUTTON_BINDINGS:
		var event := InputEventJoypadButton.new()
		event.button_index = JOY_BUTTON_BINDINGS[action]
		InputMap.action_add_event(action, event)


func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)
