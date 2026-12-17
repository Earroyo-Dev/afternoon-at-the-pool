extends Node
## Registers gameplay controls before the first scene enters the tree.

const KEY_BINDINGS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"rise": [KEY_SPACE],
	"dive": [KEY_CTRL, KEY_C],
	"sprint": [KEY_SHIFT],
	"interact": [KEY_E],
	"journal": [KEY_TAB],
	"toggle_minimap": [KEY_M],
	"pause": [KEY_ESCAPE],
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
	"sprint": [JOY_AXIS_TRIGGER_LEFT, 1.0],
}

const JOY_BUTTON_BINDINGS := {
	"rise": JOY_BUTTON_A,
	"dive": JOY_BUTTON_B,
	"interact": JOY_BUTTON_X,
	"journal": JOY_BUTTON_Y,
	"pause": JOY_BUTTON_START,
}

func _enter_tree() -> void:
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

	_ensure_menu_button("ui_accept", JOY_BUTTON_A)
	_ensure_menu_button("ui_cancel", JOY_BUTTON_B)


## Some desktop input maps supply keyboard-only accept/cancel bindings.
func _ensure_menu_button(action: StringName, button: JoyButton) -> void:
	for existing in InputMap.action_get_events(action):
		if existing is InputEventJoypadButton:
			return
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.device = -1
	InputMap.action_add_event(action, event)


func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)
