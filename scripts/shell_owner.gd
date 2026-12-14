extends PoolsideOwner
## Swimmer by the southeast umbrella who lost her hand-painted turquoise
## seashell near the floating coral pool ring.

@onready var _model: Node3D = $Model
@onready var _torso: MeshInstance3D = $Model/Torso
@onready var _head: Node3D = $Model/Head
@onready var _left_shoulder: Node3D = $Model/LeftShoulder
@onready var _right_shoulder: Node3D = $Model/RightShoulder
@onready var _returned_shell: Node3D = $Model/RightShoulder/ReturnedShell


func _init() -> void:
	encounter_id = &"painted_shell"


func _set_returned_prop_visible(shown: bool) -> void:
	_returned_shell.visible = shown


func _apply_waiting_pose() -> void:
	var sway := sin(_anim_time * 1.6)
	_model.position.y = 0.0
	_torso.rotation_degrees.x = 5.0 + 1.4 * sin(_anim_time * 1.2)
	# Gently scans across the water toward the orange float on the southwest side.
	_head.rotation_degrees = Vector3(10.0, -14.0 + 10.0 * sway, 0.0)
	_left_shoulder.rotation_degrees = Vector3(-22.0, -12.0, -24.0)
	_right_shoulder.rotation_degrees = Vector3(-34.0 + 6.0 * sway, 14.0, 20.0)


func _apply_returned_pose() -> void:
	var wave := sin(_anim_time * 3.6)
	var hop := absf(sin(minf(_celebrate_time, 1.5) * PI * 2.0)) * (0.055 if _celebrate_time < 1.5 else 0.0)
	_model.position.y = hop
	_torso.rotation_degrees.x = 1.0
	_head.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
	_right_shoulder.rotation_degrees = Vector3(-136.0 + 8.0 * wave, -10.0, 18.0)
	_left_shoulder.rotation_degrees = Vector3(-22.0, -8.0, -20.0)
