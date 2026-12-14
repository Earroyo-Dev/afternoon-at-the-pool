extends PoolsideOwner
## Swimmer by the northeast deck edge who dropped her silver starfish charm
## near the northeast ladder.

@onready var _model: Node3D = $Model
@onready var _torso: MeshInstance3D = $Model/Torso
@onready var _head: Node3D = $Model/Head
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder
@onready var _returned_charm: Node3D = $Model/RightShoulder/ReturnedCharm


func _init() -> void:
	encounter_id = &"starfish_charm"


func _set_returned_prop_visible(shown: bool) -> void:
	_returned_charm.visible = shown


func _apply_waiting_pose() -> void:
	var sway := sin(_anim_time * 1.9)
	_model.position.y = 0.0
	_torso.rotation_degrees.x = 6.0 + 1.5 * sin(_anim_time * 1.4)
	_head.rotation_degrees = Vector3(14.0, 20.0 + 7.0 * sin(_anim_time * 0.9), 0.0)
	# Right hand gently touches her bare collarbone while looking toward the northeast ladder.
	_right_shoulder.rotation_degrees = Vector3(-92.0 + 5.0 * sway, 30.0, 38.0)
	_left_shoulder.rotation_degrees = Vector3(-10.0, -6.0, -14.0)


func _apply_returned_pose() -> void:
	var wave := sin(_anim_time * 3.8)
	var hop := absf(sin(minf(_celebrate_time, 1.5) * PI * 2.0)) * (0.06 if _celebrate_time < 1.5 else 0.0)
	_model.position.y = hop
	_torso.rotation_degrees.x = 2.0
	_head.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-144.0 + 9.0 * wave, -12.0, 18.0)
	_left_shoulder.rotation_degrees = Vector3(-18.0, -8.0, -22.0)
