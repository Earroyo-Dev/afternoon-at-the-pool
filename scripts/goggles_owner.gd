extends PoolsideOwner
## The swimmer at the east edge of the pool who lost his red goggles.
## Shades his eyes against the glare while searching, and wears them on his
## forehead with a cheerful wave once they are returned.

@onready var _model: Node3D = $Model
@onready var _torso: Node3D = $Model/Torso
@onready var _head: Node3D = $Model/Head
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder
@onready var _returned_goggles: Node3D = $Model/Head/ReturnedGoggles


func _init() -> void:
	encounter_id = &"red_goggles"


func _set_returned_prop_visible(shown: bool) -> void:
	_returned_goggles.visible = shown


func _apply_waiting_pose() -> void:
	var scan := sin(_anim_time * 1.15)
	_model.position.y = 0.0
	_torso.rotation_degrees.x = 7.0 + 1.2 * sin(_anim_time * 1.5)
	_head.rotation_degrees = Vector3(4.0, 14.0 * scan, 0.0)
	# Right arm raised toward brow to shade his eyes; left arm resting at his side.
	_right_shoulder.rotation_degrees = Vector3(-124.0 + 3.0 * scan, 28.0, 34.0)
	_left_shoulder.rotation_degrees = Vector3(-14.0, -8.0, -18.0)


func _apply_returned_pose() -> void:
	var wave := sin(_anim_time * 3.4)
	var hop := absf(sin(minf(_celebrate_time, 1.5) * PI * 2.0)) * (0.07 if _celebrate_time < 1.5 else 0.0)
	_model.position.y = hop
	_torso.rotation_degrees.x = -3.0
	_head.rotation_degrees = Vector3(-4.0 + 2.0 * sin(_anim_time * 2.2), 0.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-142.0 + 8.0 * wave, -10.0, 26.0)
	_left_shoulder.rotation_degrees = Vector3(-18.0, 0.0, -14.0)
