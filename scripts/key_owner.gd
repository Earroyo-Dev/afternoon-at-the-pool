extends PoolsideOwner
## Seated swimmer dangling feet over the west pool edge who lost a brass
## locker key on a green wrist coil near the southwest ladder.

@onready var _model: Node3D = $Model
@onready var _torso: MeshInstance3D = $Model/Torso
@onready var _head: Node3D = $Model/Head
@onready var _left_knee: Node3D = $Model/LeftKnee
@onready var _right_knee: Node3D = $Model/RightKnee
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder
@onready var _returned_key: Node3D = $Model/RightShoulder/ReturnedKey


func _init() -> void:
	encounter_id = &"brass_key"


func _set_returned_prop_visible(shown: bool) -> void:
	_returned_key.visible = shown


func _apply_waiting_pose() -> void:
	var kick := sin(_anim_time * 2.5)
	_model.position.y = 0.0
	_torso.rotation_degrees.x = -8.0 + 1.5 * sin(_anim_time * 1.4)
	_head.rotation_degrees = Vector3(4.0, -18.0 + 8.0 * sin(_anim_time * 1.0), 0.0)
	_left_knee.rotation_degrees.x = 12.0 + 14.0 * kick
	_right_knee.rotation_degrees.x = 12.0 - 14.0 * kick
	_left_shoulder.rotation_degrees = Vector3(24.0, 0.0, -24.0)
	_right_shoulder.rotation_degrees = Vector3(24.0, 0.0, 24.0)


func _apply_returned_pose() -> void:
	var wave := sin(_anim_time * 3.6)
	var bounce := absf(sin(minf(_celebrate_time, 1.5) * PI * 2.0)) * (0.045 if _celebrate_time < 1.5 else 0.0)
	_model.position.y = bounce
	_torso.rotation_degrees.x = -2.0
	_head.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
	_left_knee.rotation_degrees.x = 18.0 + 18.0 * sin(_anim_time * 4.2)
	_right_knee.rotation_degrees.x = 18.0 - 18.0 * sin(_anim_time * 4.2)
	_right_shoulder.rotation_degrees = Vector3(-138.0 + 9.0 * wave, -10.0, 20.0)
	_left_shoulder.rotation_degrees = Vector3(16.0, 0.0, -22.0)
