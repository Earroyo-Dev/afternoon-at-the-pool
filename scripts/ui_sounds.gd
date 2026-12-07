extends Node
## Plays short cues for controls inside the game's menus, including while paused.

const MENU_GROUP := &"menu_audio"
const OPENED_FRAME := &"_menu_audio_opened_frame"
const SLIDER_INTERVAL_MS := 60

var _focus: AudioStreamPlayer
var _accept: AudioStreamPlayer
var _slider: AudioStreamPlayer
var _hovered_control_id := 0
var _last_slider_ms := -SLIDER_INTERVAL_MS


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_focus = _add_player("Focus", load("res://assets/audio/ui_focus.wav") as AudioStream, -21.0)
	_accept = _add_player("Accept", load("res://assets/audio/ui_accept.wav") as AudioStream, -18.0)
	_slider = _add_player("Slider", load("res://assets/audio/ui_slider.wav") as AudioStream, -26.0)
	get_tree().node_added.connect(_track_menu_node)


## Stop active menu cues before the application closes.
func stop_cues() -> void:
	_focus.stop()
	_accept.stop()
	_slider.stop()


func _add_player(player_name: String, stream: AudioStream, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	player.bus = &"UI"
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	return player


func _track_menu_node(node: Node) -> void:
	if node is Control and node.is_in_group(MENU_GROUP):
		node.visibility_changed.connect(_record_open_frame.bind(node))
		_record_open_frame(node)
	if not (node is BaseButton or node is Range):
		return

	var menu: Control = node.get_parent_control()
	while menu and not menu.is_in_group(MENU_GROUP):
		menu = menu.get_parent_control()
	if not menu:
		return

	node.focus_entered.connect(_focus_entered.bind(node, menu))
	node.mouse_entered.connect(_mouse_entered.bind(node, menu))
	node.mouse_exited.connect(_mouse_exited.bind(node))
	if node is BaseButton:
		node.pressed.connect(_play_accept.bind(menu))
	else:
		node.value_changed.connect(_play_slider.bind(menu))


func _record_open_frame(menu: Control) -> void:
	if menu.is_visible_in_tree():
		menu.set_meta(OPENED_FRAME, Engine.get_process_frames())


func _focus_entered(control: Control, menu: Control) -> void:
	# Hover already gave feedback when the mouse landed on this control.
	if _hovered_control_id != control.get_instance_id():
		_play_focus(menu)


func _mouse_entered(control: Control, menu: Control) -> void:
	_hovered_control_id = control.get_instance_id()
	if not control.has_focus():
		_play_focus(menu)


func _mouse_exited(control: Control) -> void:
	if _hovered_control_id == control.get_instance_id():
		_hovered_control_id = 0


func _play_focus(menu: Control) -> void:
	# Opening a menu sets its first focus in the same frame.
	if menu.is_visible_in_tree() and Engine.get_process_frames() > menu.get_meta(OPENED_FRAME, -1):
		_focus.play()


func _play_accept(menu: Control) -> void:
	if menu.is_visible_in_tree():
		_accept.play()


func _play_slider(_value: float, menu: Control) -> void:
	var now := Time.get_ticks_msec()
	if menu.is_visible_in_tree() and now - _last_slider_ms >= SLIDER_INTERVAL_MS:
		_last_slider_ms = now
		_slider.play()
