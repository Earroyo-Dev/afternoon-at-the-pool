class_name PoolsideOwner
extends Node3D
## Base class for a swimmer at the pool edge who lost a treasure and only
## engages the player when the player is at the water surface.

signal swimmer_engaged_at_surface
signal swimmer_disengaged

@export var encounter_id: StringName = &""
@export var dialogue: EncounterDialogue

var _swimmer_in_range: CharacterBody3D = null
var _engaged_at_surface := false
var _item_returned := false
var _anim_time := 0.0
var _celebrate_time := 0.0
var _look_blend := 0.0
var _base_head_rot := Vector3.ZERO
var _model_node: Node3D = null
var _look_head: Node3D = null
var _player_ref: Node3D = null

@onready var _talk_area: Area3D = $TalkArea


func _ready() -> void:
	_model_node = get_node_or_null("Model") as Node3D
	_look_head = get_node_or_null("Model/Head") as Node3D
	if _look_head:
		_base_head_rot = _look_head.rotation_degrees
	_set_returned_prop_visible(false)
	_talk_area.body_entered.connect(_on_body_entered)
	_talk_area.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_anim_time += delta
	if _look_head:
		_look_head.rotation_degrees = _base_head_rot
	if _item_returned:
		_celebrate_time += delta
		_apply_returned_pose()
	else:
		_apply_waiting_pose()
	_apply_head_look_at(delta)


func _physics_process(_delta: float) -> void:
	var engaged := false
	if _swimmer_in_range != null:
		var at_surface: bool = _swimmer_in_range.has_method("is_at_surface") and bool(_swimmer_in_range.is_at_surface())
		var on_deck: bool = _swimmer_in_range.has_method("is_walking_on_deck") and bool(_swimmer_in_range.is_walking_on_deck())
		engaged = at_surface or on_deck
	if engaged == _engaged_at_surface:
		return
	_engaged_at_surface = engaged
	if _engaged_at_surface:
		swimmer_engaged_at_surface.emit()
	else:
		swimmer_disengaged.emit()


func is_swimmer_engaged_at_surface() -> bool:
	return _engaged_at_surface


func has_item_returned() -> bool:
	return _item_returned


## Reveals the returned treasure on the owner and starts their happy reaction.
func show_item_returned() -> void:
	if _item_returned:
		return
	_item_returned = true
	_celebrate_time = 0.0
	_set_returned_prop_visible(true)
	_apply_returned_pose()


## Silently restores their steady relieved pose with the treasure already returned.
func restore_returned() -> void:
	if _item_returned:
		return
	_item_returned = true
	_celebrate_time = 1.5
	_set_returned_prop_visible(true)
	_apply_returned_pose()


func _set_returned_prop_visible(_shown: bool) -> void:
	pass


func _apply_waiting_pose() -> void:
	pass


func _apply_returned_pose() -> void:
	pass


func _apply_head_look_at(delta: float) -> void:
	if _look_head == null or _model_node == null:
		return
	if _player_ref == null or not is_instance_valid(_player_ref):
		var scene := get_tree().current_scene
		if scene:
			_player_ref = scene.get_node_or_null("Swimmer") as Node3D
	var target_weight := 0.0
	if _player_ref != null and is_instance_valid(_player_ref):
		var dist := global_position.distance_to(_player_ref.global_position)
		if dist <= 6.2 and _player_ref.global_position.y > -1.0:
			target_weight = 1.0
	_look_blend = move_toward(_look_blend, target_weight, delta * 3.5)
	if _look_blend <= 0.001 or _player_ref == null or not is_instance_valid(_player_ref):
		return
	var local_target := _model_node.to_local(_player_ref.global_position)
	var delta_local := local_target - _look_head.position
	var look_yaw := clampf(rad_to_deg(atan2(delta_local.x, maxf(delta_local.z, 0.25))), -48.0, 48.0)
	var horiz := maxf(Vector2(delta_local.x, delta_local.z).length(), 0.25)
	var look_pitch := clampf(-rad_to_deg(atan2(delta_local.y, horiz)), -14.0, 22.0)
	_look_head.rotation_degrees.y = lerpf(_look_head.rotation_degrees.y, look_yaw, _look_blend * 0.85)
	_look_head.rotation_degrees.x = lerpf(_look_head.rotation_degrees.x, look_pitch, _look_blend * 0.7)


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		_swimmer_in_range = body


func _on_body_exited(body: Node3D) -> void:
	if body == _swimmer_in_range:
		_swimmer_in_range = null
