extends Node3D
## Lightweight sunlit garden dragonflies/butterflies gliding in gentle figure-8
## loops over the poolside hedges and lawn.

var _flies: Array[Dictionary] = []
var _time := 0.0


func _ready() -> void:
	var specs := [
		[Vector3(-13.4, 1.65, -18.5), 1.6, 0.9, 0.55, Color(0.98, 0.84, 0.28)],
		[Vector3(13.6, 1.75, -2.5), 1.4, 1.1, 0.62, Color(0.42, 0.88, 0.98)],
		[Vector3(-13.8, 1.55, 12.6), 1.5, 0.85, 0.50, Color(0.98, 0.58, 0.42)],
		[Vector3(13.4, 1.80, 14.0), 1.3, 1.0, 0.58, Color(0.95, 0.94, 0.64)],
	]

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.016
	body_mesh.height = 0.14
	body_mesh.radial_segments = 6
	body_mesh.rings = 2
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.18, 0.26, 0.3)
	body_mat.roughness = 0.4
	body_mesh.material = body_mat

	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(0.14, 0.008, 0.055)

	for i in range(specs.size()):
		var spec: Array = specs[i]
		var wing_mat := StandardMaterial3D.new()
		wing_mat.albedo_color = spec[4]
		wing_mat.roughness = 0.35
		wing_mat.emission_enabled = true
		wing_mat.emission = spec[4]
		wing_mat.emission_energy_multiplier = 0.2

		var root := Node3D.new()
		root.position = spec[0]
		add_child(root)

		var body := MeshInstance3D.new()
		body.mesh = body_mesh
		body.rotation_degrees.x = 90.0
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(body)

		var left_wing := Node3D.new()
		left_wing.position = Vector3(-0.012, 0.01, 0.0)
		root.add_child(left_wing)
		var lw := MeshInstance3D.new()
		lw.mesh = wing_mesh
		lw.material_override = wing_mat
		lw.position = Vector3(-0.07, 0.0, 0.0)
		lw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		left_wing.add_child(lw)

		var right_wing := Node3D.new()
		right_wing.position = Vector3(0.012, 0.01, 0.0)
		root.add_child(right_wing)
		var rw := MeshInstance3D.new()
		rw.mesh = wing_mesh
		rw.material_override = wing_mat
		rw.position = Vector3(0.07, 0.0, 0.0)
		rw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		right_wing.add_child(rw)

		_flies.append({
			"root": root,
			"left": left_wing,
			"right": right_wing,
			"center": spec[0],
			"rx": float(spec[1]),
			"rz": float(spec[2]),
			"speed": float(spec[3]),
			"phase": float(i) * 1.7,
		})


func _process(delta: float) -> void:
	_time += delta
	for fly in _flies:
		var t: float = _time * float(fly["speed"]) + float(fly["phase"])
		var c: Vector3 = fly["center"]
		var x: float = c.x + sin(t) * float(fly["rx"])
		var z: float = c.z + sin(t * 2.0) * 0.5 * float(fly["rz"])
		var y: float = c.y + sin(t * 3.1) * 0.22
		var next_pos := Vector3(x, y, z)
		var root: Node3D = fly["root"]
		var dir := next_pos - root.position
		if dir.length_squared() > 0.00001:
			root.rotation.y = atan2(-dir.x, -dir.z)
		root.position = next_pos

		var flap: float = sin(_time * 22.0 + float(fly["phase"])) * 38.0
		(fly["left"] as Node3D).rotation_degrees.z = -flap
		(fly["right"] as Node3D).rotation_degrees.z = flap
