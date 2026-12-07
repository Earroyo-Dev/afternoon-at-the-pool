extends Node3D
## The girl at the edge of the pool who lost her fish bracelet.
## Rubs her bare wrist while waiting and only engages the swimmer at the surface.

signal swimmer_engaged_at_surface
signal swimmer_disengaged

@export var dialogue: EncounterDialogue

var _swimmer_in_range: CharacterBody3D = null
var _engaged_at_surface := false
var _bracelet_returned := false
var _anim_time := 0.0
var _celebrate_time := 0.0

@onready var _model: Node3D = $Model
@onready var _torso: MeshInstance3D = $Model/Torso
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder
@onready var _returned_bracelet: Node3D = $Model/LeftShoulder/ReturnedBracelet
@onready var _talk_area: Area3D = $TalkArea


func _ready() -> void:
	_returned_bracelet.visible = false
	_talk_area.body_entered.connect(_on_body_entered)
	_talk_area.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_anim_time += delta
	if _bracelet_returned:
		_celebrate_time += delta
		var wave := sin(_anim_time * 3.2)
		var hop := absf(sin(minf(_celebrate_time, 1.5) * PI * 2.0)) * (0.07 if _celebrate_time < 1.5 else 0.0)
		_model.position.y = hop
		_torso.rotation_degrees.x = -4.0
		_left_shoulder.rotation_degrees = Vector3(-135.0 + 6.0 * wave, 14.0, -22.0)
		_right_shoulder.rotation_degrees = Vector3(-130.0 - 6.0 * wave, -14.0, 22.0)
		return
	var rub := sin(_anim_time * 3.4)
	_model.position.y = 0.0
	_left_shoulder.rotation_degrees = Vector3(-52.0, -24.0, -18.0)
	_right_shoulder.rotation_degrees = Vector3(-56.0 + 7.0 * rub, 32.0 + 9.0 * rub, 22.0)
	_torso.rotation_degrees.x = 6.0 + 1.5 * sin(_anim_time * 1.7)


func _physics_process(_delta: float) -> void:
	var engaged: bool = _swimmer_in_range != null and _swimmer_in_range.has_method("is_at_surface") and bool(_swimmer_in_range.is_at_surface())
	if engaged == _engaged_at_surface:
		return
	_engaged_at_surface = engaged
	if _engaged_at_surface:
		swimmer_engaged_at_surface.emit()
	else:
		swimmer_disengaged.emit()


func is_swimmer_engaged_at_surface() -> bool:
	return _engaged_at_surface


func has_bracelet_returned() -> bool:
	return _bracelet_returned


## Stops wrist-rubbing, reveals the bracelet on her wrist, and plays her happy reaction.
func show_bracelet_returned() -> void:
	if _bracelet_returned:
		return
	_bracelet_returned = true
	_celebrate_time = 0.0
	_returned_bracelet.visible = true
	_torso.rotation_degrees.x = -4.0
	_left_shoulder.rotation_degrees = Vector3(-135.0, 14.0, -22.0)
	_right_shoulder.rotation_degrees = Vector3(-130.0, -14.0, 22.0)


## Silently restores her steady relieved pose with the bracelet already on her wrist.
func restore_returned() -> void:
	if _bracelet_returned:
		return
	_bracelet_returned = true
	_celebrate_time = 1.5
	_returned_bracelet.visible = true
	_model.position.y = 0.0
	_torso.rotation_degrees.x = -4.0
	_left_shoulder.rotation_degrees = Vector3(-135.0, 14.0, -22.0)
	_right_shoulder.rotation_degrees = Vector3(-130.0, -14.0, 22.0)


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		_swimmer_in_range = body


func _on_body_exited(body: Node3D) -> void:
	if body == _swimmer_in_range:
		_swimmer_in_range = null
