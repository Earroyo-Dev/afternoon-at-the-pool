extends Node3D
## Builds lightweight sunlit backyard pool scenery using shared primitive meshes
## and materials so Intel Iris 540 stays smoothly at 60 FPS.

const DECK_Y := 0.3
const LAWN_Y := 0.28

var _mat_chrome: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_fence: StandardMaterial3D
var _mat_trunk: StandardMaterial3D
var _mat_foliage_a: StandardMaterial3D
var _mat_foliage_b: StandardMaterial3D
var _mat_hedge: StandardMaterial3D
var _mat_pole: StandardMaterial3D
var _mat_white: StandardMaterial3D

var _mesh_post: BoxMesh
var _mesh_rail_h: BoxMesh
var _mesh_trunk: CylinderMesh
var _mesh_canopy: SphereMesh
var _mesh_hedge: SphereMesh
var _mesh_ladder_rail: CylinderMesh
var _mesh_ladder_rung: BoxMesh


func _ready() -> void:
	_init_shared_resources()
	_build_ladders()
	_build_loungers_and_umbrellas()
	_build_pool_float()
	_build_beach_ball()
	_build_rubber_duck()
	_build_pool_hoop()
	_build_courtyard_fence()
	_build_fairy_lights()
	_build_sky_clouds()
	_build_night_details()
	_build_resort_world()
	_build_hedges_and_trees()
	_build_garden_life()


func _init_shared_resources() -> void:
	_mat_chrome = _make_mat(Color(0.84, 0.88, 0.92), 0.18, 0.85)
	_mat_wood = _make_mat(Color(0.78, 0.6, 0.42), 0.72)
	_mat_fence = _make_mat(Color(0.95, 0.94, 0.9), 0.75)
	_mat_trunk = _make_mat(Color(0.45, 0.3, 0.2), 0.85)
	_mat_foliage_a = _make_mat(Color(0.24, 0.56, 0.26), 0.82)
	_mat_foliage_b = _make_mat(Color(0.32, 0.64, 0.3), 0.82)
	_mat_hedge = _make_mat(Color(0.2, 0.48, 0.24), 0.86)
	_mat_pole = _make_mat(Color(0.92, 0.91, 0.88), 0.45)
	_mat_white = _make_mat(Color(0.97, 0.97, 0.96), 0.55)

	_mesh_post = BoxMesh.new()
	_mesh_post.size = Vector3(0.14, 1.35, 0.14)
	_mesh_post.material = _mat_fence

	_mesh_rail_h = BoxMesh.new()
	_mesh_rail_h.size = Vector3(1.0, 0.12, 0.06)
	_mesh_rail_h.material = _mat_fence

	_mesh_trunk = CylinderMesh.new()
	_mesh_trunk.top_radius = 0.22
	_mesh_trunk.bottom_radius = 0.34
	_mesh_trunk.height = 2.8
	_mesh_trunk.radial_segments = 10
	_mesh_trunk.material = _mat_trunk

	_mesh_canopy = SphereMesh.new()
	_mesh_canopy.radius = 1.6
	_mesh_canopy.height = 2.8
	_mesh_canopy.radial_segments = 14
	_mesh_canopy.rings = 8
	_mesh_canopy.material = _mat_foliage_a

	_mesh_hedge = SphereMesh.new()
	_mesh_hedge.radius = 0.78
	_mesh_hedge.height = 1.2
	_mesh_hedge.radial_segments = 12
	_mesh_hedge.rings = 6
	_mesh_hedge.material = _mat_hedge

	_mesh_ladder_rail = CylinderMesh.new()
	_mesh_ladder_rail.top_radius = 0.028
	_mesh_ladder_rail.bottom_radius = 0.028
	_mesh_ladder_rail.height = 2.5
	_mesh_ladder_rail.radial_segments = 10
	_mesh_ladder_rail.material = _mat_chrome

	_mesh_ladder_rung = BoxMesh.new()
	_mesh_ladder_rung.size = Vector3(0.08, 0.03, 0.54)
	_mesh_ladder_rung.material = _mat_white


func _build_ladders() -> void:
	# Southwest wall (facing +X into the pool) and northeast wall (facing -X).
	_add_ladder(Vector3(-5.92, DECK_Y, 5.8), 0.0)
	_add_ladder(Vector3(5.92, DECK_Y, -6.5), PI)


func _add_ladder(pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)

	var handle_top := CylinderMesh.new()
	handle_top.top_radius = 0.028
	handle_top.bottom_radius = 0.028
	handle_top.height = 0.52
	handle_top.radial_segments = 10
	handle_top.material = _mat_chrome

	var deck_post := CylinderMesh.new()
	deck_post.top_radius = 0.028
	deck_post.bottom_radius = 0.028
	deck_post.height = 0.72
	deck_post.radial_segments = 10
	deck_post.material = _mat_chrome

	for side in [-0.27, 0.27]:
		var rail := _add_mesh(root, _mesh_ladder_rail, Vector3(0.08, -0.52, side))
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var top_bar := _add_mesh(root, handle_top, Vector3(-0.18, 0.72, side))
		top_bar.rotation_degrees.z = 90.0
		_add_mesh(root, deck_post, Vector3(-0.42, 0.36, side))

	for step_y in [-0.45, -0.82, -1.19, -1.56]:
		_add_mesh(root, _mesh_ladder_rung, Vector3(0.08, step_y, 0.0))


func _build_loungers_and_umbrellas() -> void:
	# West deck north pair + sunny yellow umbrella (leaves west center clear for KeyOwner).
	_add_lounger(Vector3(-8.05, DECK_Y, -8.8), PI * 0.5, Color(0.94, 0.42, 0.34))
	_add_lounger(Vector3(-8.05, DECK_Y, -6.2), PI * 0.5, Color(0.18, 0.72, 0.74))
	_add_umbrella(Vector3(-8.45, DECK_Y, -7.5), Color(0.98, 0.78, 0.2), -8.0)

	# East deck south pair + sky-blue umbrella (leaves east center clear for GogglesOwner).
	_add_lounger(Vector3(8.05, DECK_Y, 8.4), -PI * 0.5, Color(0.32, 0.78, 0.56))
	_add_lounger(Vector3(8.05, DECK_Y, 11.0), -PI * 0.5, Color(0.68, 0.48, 0.84))
	_add_umbrella(Vector3(8.45, DECK_Y, 9.7), Color(0.24, 0.66, 0.92), 8.0)

	# East deck north lounger + coral umbrella.
	_add_lounger(Vector3(8.05, DECK_Y, -9.2), -PI * 0.5, Color(0.96, 0.62, 0.32))
	_add_umbrella(Vector3(8.45, DECK_Y, -7.8), Color(0.92, 0.34, 0.28), 7.0)


func _add_lounger(pos: Vector3, yaw: float, towel_color: Color) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)

	var frame := BoxMesh.new()
	frame.size = Vector3(0.82, 0.08, 1.95)
	frame.material = _mat_wood
	_add_mesh(root, frame, Vector3(0.0, 0.28, 0.0))

	var leg := BoxMesh.new()
	leg.size = Vector3(0.08, 0.26, 0.08)
	leg.material = _mat_wood
	for lx in [-0.34, 0.34]:
		for lz in [-0.82, 0.82]:
			_add_mesh(root, leg, Vector3(lx, 0.13, lz))

	var back := BoxMesh.new()
	back.size = Vector3(0.78, 0.06, 0.72)
	back.material = _mat_wood
	var back_mesh := _add_mesh(root, back, Vector3(0.0, 0.52, -0.66))
	back_mesh.rotation_degrees.x = 34.0

	var mat_towel := _make_mat(towel_color, 0.92)
	var cushion := BoxMesh.new()
	cushion.size = Vector3(0.72, 0.045, 1.32)
	cushion.material = mat_towel
	_add_mesh(root, cushion, Vector3(0.0, 0.34, 0.24))

	var cushion_back := BoxMesh.new()
	cushion_back.size = Vector3(0.7, 0.045, 0.62)
	cushion_back.material = mat_towel
	var cb := _add_mesh(root, cushion_back, Vector3(0.0, 0.54, -0.63))
	cb.rotation_degrees.x = 34.0


func _add_umbrella(pos: Vector3, canopy_color: Color, tilt_z: float) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)

	var base := CylinderMesh.new()
	base.top_radius = 0.24
	base.bottom_radius = 0.28
	base.height = 0.12
	base.radial_segments = 12
	base.material = _make_mat(Color(0.32, 0.36, 0.4), 0.7)
	_add_mesh(root, base, Vector3(0.0, 0.06, 0.0))

	var pole_pivot := Node3D.new()
	pole_pivot.rotation_degrees.z = tilt_z
	root.add_child(pole_pivot)

	var pole := CylinderMesh.new()
	pole.top_radius = 0.036
	pole.bottom_radius = 0.036
	pole.height = 2.45
	pole.radial_segments = 10
	pole.material = _mat_pole
	_add_mesh(pole_pivot, pole, Vector3(0.0, 1.25, 0.0))

	var canopy := CylinderMesh.new()
	canopy.top_radius = 0.1
	canopy.bottom_radius = 1.65
	canopy.height = 0.52
	canopy.radial_segments = 8
	canopy.material = _make_mat(canopy_color, 0.78)
	_add_mesh(pole_pivot, canopy, Vector3(0.0, 2.38, 0.0))

	var finial := SphereMesh.new()
	finial.radius = 0.08
	finial.height = 0.16
	finial.material = _mat_white
	_add_mesh(pole_pivot, finial, Vector3(0.0, 2.66, 0.0))


func _build_pool_float() -> void:
	var float_node := Node3D.new()
	float_node.name = "PoolFloat"
	float_node.set_script(load("res://scripts/pool_float.gd"))
	float_node.position = Vector3(-4.2, Water.LEVEL + 0.04, 8.8)
	add_child(float_node)

	var ring := TorusMesh.new()
	ring.inner_radius = 0.42
	ring.outer_radius = 0.78
	ring.rings = 20
	ring.ring_segments = 14
	ring.material = _make_mat(Color(0.98, 0.46, 0.24), 0.25)
	_add_mesh(float_node, ring, Vector3.ZERO)

	var stripe := TorusMesh.new()
	stripe.inner_radius = 0.178
	stripe.outer_radius = 0.218
	stripe.rings = 12
	stripe.ring_segments = 10
	stripe.material = _mat_white
	for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
		var s := _add_mesh(float_node, stripe, Vector3(cos(angle) * 0.6, 0.0, sin(angle) * 0.6))
		s.rotation.y = -angle
		s.rotation_degrees.z = 90.0


func _build_beach_ball() -> void:
	var ball_root := Node3D.new()
	ball_root.name = "BeachBall"
	ball_root.set_script(load("res://scripts/beach_ball.gd"))
	ball_root.position = Vector3(2.4, Water.LEVEL + 0.24, 7.6)
	add_child(ball_root)

	var ball_mesh := Node3D.new()
	ball_mesh.name = "BallMesh"
	ball_root.add_child(ball_mesh)

	var core := SphereMesh.new()
	core.radius = 0.34
	core.height = 0.68
	core.radial_segments = 18
	core.rings = 10
	core.material = _mat_white
	_add_mesh(ball_mesh, core, Vector3.ZERO)

	var stripe_colors := [
		Color(0.95, 0.26, 0.22),
		Color(0.2, 0.62, 0.96),
		Color(0.98, 0.8, 0.18),
	]
	for i in range(stripe_colors.size()):
		var band := TorusMesh.new()
		band.inner_radius = 0.265
		band.outer_radius = 0.352
		band.rings = 18
		band.ring_segments = 10
		band.material = _make_mat(stripe_colors[i], 0.24)
		var b := _add_mesh(ball_mesh, band, Vector3.ZERO)
		b.rotation_degrees = Vector3(90.0, float(i) * 60.0, 0.0)

	var cap := CylinderMesh.new()
	cap.top_radius = 0.09
	cap.bottom_radius = 0.09
	cap.height = 0.695
	cap.radial_segments = 12
	cap.material = _mat_white
	_add_mesh(ball_mesh, cap, Vector3.ZERO)


func _build_garden_life() -> void:
	var garden := Node3D.new()
	garden.name = "GardenLife"
	garden.set_script(load("res://scripts/garden_life.gd"))
	add_child(garden)


func _build_rubber_duck() -> void:
	var duck := Node3D.new()
	duck.name = "RubberDuck"
	duck.set_script(load("res://scripts/rubber_duck.gd"))
	duck.position = Vector3(-1.5, Water.LEVEL + 0.06, 3.6)
	add_child(duck)


func _build_pool_hoop() -> void:
	var hoop := Node3D.new()
	hoop.name = "PoolHoop"
	hoop.set_script(load("res://scripts/pool_hoop.gd"))
	hoop.position = Vector3(2.2, Water.LEVEL + 0.03, 10.2)
	add_child(hoop)


func _build_fairy_lights() -> void:
	var lights := Node3D.new()
	lights.name = "FairyLights"
	lights.set_script(load("res://scripts/fairy_lights.gd"))
	add_child(lights)


func _build_sky_clouds() -> void:
	var clouds := Node3D.new()
	clouds.name = "SkyClouds"
	clouds.set_script(load("res://scripts/sky_clouds.gd"))
	add_child(clouds)


func _build_night_details() -> void:
	var night := Node3D.new()
	night.name = "NightDetails"
	night.set_script(load("res://scripts/night_details.gd"))
	add_child(night)


func _build_resort_world() -> void:
	var resort := Node3D.new()
	resort.name = "ResortWorld"
	resort.set_script(load("res://scripts/resort_world.gd"))
	add_child(resort)


func _build_courtyard_fence() -> void:
	var half_x := 15.5
	var half_z := 21.5
	# North fence (continuous).
	_add_fence_run(Vector3(-half_x, LAWN_Y, -half_z), Vector3(half_x, LAWN_Y, -half_z), 12)
	# South fence split around the South Beach Gate (x in [-3.2, +3.2]).
	_add_fence_run(Vector3(-half_x, LAWN_Y, half_z), Vector3(-3.2, LAWN_Y, half_z), 5)
	_add_fence_run(Vector3(3.2, LAWN_Y, half_z), Vector3(half_x, LAWN_Y, half_z), 5)
	# West fence split around the West Bar Gate (z in [-6.3, +1.3]).
	_add_fence_run(Vector3(-half_x, LAWN_Y, -half_z), Vector3(-half_x, LAWN_Y, -6.3), 6)
	_add_fence_run(Vector3(-half_x, LAWN_Y, 1.3), Vector3(-half_x, LAWN_Y, half_z), 8)
	# East fence split around the East Cabana Gate (z in [-1.8, +5.8]).
	_add_fence_run(Vector3(half_x, LAWN_Y, -half_z), Vector3(half_x, LAWN_Y, -1.8), 7)
	_add_fence_run(Vector3(half_x, LAWN_Y, 5.8), Vector3(half_x, LAWN_Y, half_z), 6)


func _add_fence_run(start: Vector3, finish: Vector3, segments: int) -> void:
	var delta := finish - start
	var length := delta.length()
	var yaw := atan2(-delta.z, delta.x)
	var mid := (start + finish) * 0.5

	for i in range(segments + 1):
		var t := float(i) / float(segments)
		var p := start.lerp(finish, t)
		_add_mesh(self, _mesh_post, Vector3(p.x, LAWN_Y + 0.675, p.z))

	for rail_y in [LAWN_Y + 0.48, LAWN_Y + 1.06]:
		var rail := _add_mesh(self, _mesh_rail_h, Vector3(mid.x, rail_y, mid.z))
		rail.rotation.y = yaw
		rail.scale.x = length

	# Solid physics layer-1 fence barrier so players and camera respect fence boundaries.
	var body := StaticBody3D.new()
	body.position = Vector3(mid.x, LAWN_Y + 0.72, mid.z)
	body.rotation.y = yaw
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(length, 1.44, 0.24)
	col.shape = shape
	body.add_child(col)
	add_child(body)


func _build_hedges_and_trees() -> void:
	var hedge_positions := [
		Vector3(-14.2, LAWN_Y + 0.45, -19.8),
		Vector3(-12.8, LAWN_Y + 0.42, -20.1),
		Vector3(12.8, LAWN_Y + 0.45, -20.1),
		Vector3(14.2, LAWN_Y + 0.42, -19.6),
		Vector3(-14.3, LAWN_Y + 0.42, -11.5),
		Vector3(-14.3, LAWN_Y + 0.46, -10.1),
		Vector3(14.3, LAWN_Y + 0.44, -3.5),
		Vector3(14.3, LAWN_Y + 0.48, -2.0),
		Vector3(14.3, LAWN_Y + 0.44, 14.2),
		Vector3(-14.3, LAWN_Y + 0.44, 13.5),
		Vector3(-12.5, LAWN_Y + 0.42, 20.1),
		Vector3(12.5, LAWN_Y + 0.42, 20.1),
	]
	for p: Vector3 in hedge_positions:
		var h := _add_mesh(self, _mesh_hedge, p)
		h.scale = Vector3(1.15, 0.9, 1.15)

	# Stylized trees outside the courtyard fence (kept clear of open resort zones & boardwalks).
	var trees := [
		[Vector3(-19.5, LAWN_Y, -24.5), 1.15, false],
		[Vector3(-9.0, LAWN_Y, -25.5), 1.0, true],
		[Vector3(3.5, LAWN_Y, -26.0), 1.25, false],
		[Vector3(15.5, LAWN_Y, -25.0), 1.05, true],
		[Vector3(23.0, LAWN_Y, -18.5), 1.15, false],
		[Vector3(-23.0, LAWN_Y, -16.5), 1.1, true],
		[Vector3(-37.0, LAWN_Y, -4.0), 1.15, false],
		[Vector3(36.0, LAWN_Y, 2.0), 1.1, true],
		[Vector3(-39.0, LAWN_Y, 22.0), 1.2, false],
		[Vector3(35.0, LAWN_Y, 22.0), 1.15, true],
	]
	for spec in trees:
		_add_tree(spec[0], spec[1], spec[2])


func _add_tree(pos: Vector3, tree_scale: float, light_leaf: bool) -> void:
	var root := Node3D.new()
	root.position = pos
	root.scale = Vector3.ONE * tree_scale
	add_child(root)

	_add_mesh(root, _mesh_trunk, Vector3(0.0, 1.4, 0.0))

	var leaf_mat := _mat_foliage_b if light_leaf else _mat_foliage_a
	var puffs := [
		[Vector3(0.0, 3.4, 0.0), 1.05],
		[Vector3(-0.95, 2.95, 0.5), 0.78],
		[Vector3(0.9, 3.0, -0.45), 0.82],
		[Vector3(0.15, 4.15, 0.25), 0.72],
	]
	for puff in puffs:
		var m := _add_mesh(root, _mesh_canopy, puff[0])
		m.scale = Vector3.ONE * float(puff[1])
		m.material_override = leaf_mat


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	parent.add_child(inst)
	return inst


func _make_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat
