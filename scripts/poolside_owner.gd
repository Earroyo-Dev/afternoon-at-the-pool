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

@onready var _talk_area: Area3D = $TalkArea


func _ready() -> void:
	_set_returned_prop_visible(false)
	_talk_area.body_entered.connect(_on_body_entered)
	_talk_area.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_anim_time += delta
	if _item_returned:
		_celebrate_time += delta
		_apply_returned_pose()
	else:
		_apply_waiting_pose()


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


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		_swimmer_in_range = body


func _on_body_exited(body: Node3D) -> void:
	if body == _swimmer_in_range:
		_swimmer_in_range = null
