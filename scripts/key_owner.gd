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

var _ripples: Array[MeshInstance3D] = []
var _ripple_mats: Array[StandardMaterial3D] = []


func _init() -> void:
	encounter_id = &"brass_key"


func _ready() -> void:
	super._ready()
	_build_foot_ripples()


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
	_update_foot_ripples(1.0)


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
	_update_foot_ripples(1.45)


func _build_foot_ripples() -> void:
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.24
	ring_mesh.outer_radius = 0.275
	ring_mesh.rings = 18
	ring_mesh.ring_segments = 6

	for i in range(2):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.92, 0.98, 1.0, 0.42)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED

		var inst := MeshInstance3D.new()
		inst.name = "FootRipple%d" % i
		inst.mesh = ring_mesh
		inst.material_override = mat
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.position = Vector3(0.0, Water.LEVEL - position.y + 0.018, 0.56)
		add_child(inst)
		_ripples.append(inst)
		_ripple_mats.append(mat)


func _update_foot_ripples(speed_mult: float) -> void:
	for i in range(_ripples.size()):
		var phase := fmod(_anim_time * 0.65 * speed_mult + float(i) * 0.5, 1.0)
		var r_scale := lerpf(0.45, 2.1, phase)
		_ripples[i].scale = Vector3(r_scale, 0.15, r_scale)
		var alpha := sin(phase * PI) * 0.42
		_ripple_mats[i].albedo_color.a = alpha
