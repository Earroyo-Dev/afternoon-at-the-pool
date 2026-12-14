extends PoolsideOwner
## The girl at the edge of the pool who lost her fish bracelet.
## Rubs her bare wrist while waiting and raises her wrist happily once returned.

@onready var _model: Node3D = $Model
@onready var _torso: MeshInstance3D = $Model/Torso
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder
@onready var _returned_bracelet: Node3D = $Model/LeftShoulder/ReturnedBracelet


func _init() -> void:
	encounter_id = &"fish_bracelet"


func has_bracelet_returned() -> bool:
	return has_item_returned()


func show_bracelet_returned() -> void:
	show_item_returned()


func _set_returned_prop_visible(shown: bool) -> void:
	_returned_bracelet.visible = shown


func _apply_waiting_pose() -> void:
	var rub := sin(_anim_time * 3.4)
	_model.position.y = 0.0
	_left_shoulder.rotation_degrees = Vector3(-52.0, -24.0, -18.0)
	_right_shoulder.rotation_degrees = Vector3(-56.0 + 7.0 * rub, 32.0 + 9.0 * rub, 22.0)
	_torso.rotation_degrees.x = 6.0 + 1.5 * sin(_anim_time * 1.7)


func _apply_returned_pose() -> void:
	var wave := sin(_anim_time * 3.2)
	var hop := absf(sin(minf(_celebrate_time, 1.5) * PI * 2.0)) * (0.07 if _celebrate_time < 1.5 else 0.0)
	_model.position.y = hop
	_torso.rotation_degrees.x = -4.0
	_left_shoulder.rotation_degrees = Vector3(-135.0 + 6.0 * wave, 14.0, -22.0)
	_right_shoulder.rotation_degrees = Vector3(-130.0 - 6.0 * wave, -14.0, 22.0)
