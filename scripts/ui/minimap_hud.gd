extends Control
## GTA / open-world sandbox circular coastal radar in the bottom-right HUD.
## Toggled anytime with M (persisted as GameSettings.minimap_enabled).

const MAP_SIZE := 164.0
const RADIUS := 72.0
const CENTER := Vector2(82.0, 82.0)
const SCALE := 1.45 # pixels per world meter (~50 m visible radius)

var _swimmer: Node3D
var _camera_rig: Node3D
var _resort_world: Node
var _disk: Control


class RadarDisk extends Control:
	var hud: Control

	func _draw() -> void:
		draw_circle(Vector2(82.0, 82.0), 72.0, Color(0.05, 0.30, 0.44, 0.88))


class RadarLayer extends Control:
	var hud: Control

	func _draw() -> void:
		if hud:
			hud._draw_map_contents(self)


func _ready() -> void:
	name = "MinimapHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchors_preset = Control.PRESET_BOTTOM_RIGHT
	anchor_left = 1.0
	anchor_top = 1.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = -184.0
	offset_top = -184.0
	offset_right = -20.0
	offset_bottom = -20.0
	custom_minimum_size = Vector2(MAP_SIZE, MAP_SIZE)

	_disk = RadarDisk.new()
	(_disk as RadarDisk).hud = self
	_disk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_disk.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_disk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_disk)

	var layer := RadarLayer.new()
	layer.hud = self
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_disk.add_child(layer)

	GameSettings.changed.connect(_sync_visibility)
	_sync_visibility()


func configure(swimmer: Node3D, camera_rig: Node3D, resort_world: Node) -> void:
	_swimmer = swimmer
	_camera_rig = camera_rig
	_resort_world = resort_world


func _sync_visibility() -> void:
	visible = GameSettings.minimap_enabled


func _process(_delta: float) -> void:
	if not visible:
		return
	queue_redraw()
	if _disk and _disk.get_child_count() > 0:
		(_disk.get_child(0) as Control).queue_redraw()


func _draw() -> void:
	# Crisp circular GTA-style bezel, cardinal N badge, and M toggle hint.
	draw_arc(CENTER, RADIUS + 2.0, 0.0, TAU, 64, Color(0.02, 0.09, 0.13, 0.92), 5.0, true)
	draw_arc(CENTER, RADIUS + 1.0, 0.0, TAU, 64, Color(0.56, 0.90, 0.94, 0.85), 2.0, true)

	var font := ThemeDB.fallback_font
	if font:
		var n_pos := Vector2(CENTER.x, CENTER.y - RADIUS - 5.0)
		draw_circle(Vector2(CENTER.x, CENTER.y - RADIUS + 1.0), 9.5, Color(0.04, 0.14, 0.20, 0.94))
		draw_string(font, n_pos + Vector2(-4.5, 11.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.90, 0.48))
		draw_string(font, Vector2(CENTER.x + RADIUS - 18.0, CENTER.y + RADIUS + 4.0), "[M]", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.84, 0.94, 0.96, 0.85))


func _w2m(wx: float, wz: float, px: float, pz: float) -> Vector2:
	return CENTER + Vector2((wx - px) * SCALE, (wz - pz) * SCALE)


func _draw_world_rect(canvas: Control, x0: float, z0: float, x1: float, z1: float, px: float, pz: float, col: Color) -> void:
	var p0 := _w2m(x0, z0, px, pz)
	var p1 := _w2m(x1, z1, px, pz)
	canvas.draw_rect(Rect2(p0, p1 - p0), col, true)


func _draw_blip(canvas: Control, wx: float, wz: float, px: float, pz: float, radius_px: float, col: Color, clamp_edge: bool = true) -> void:
	var pt := _w2m(wx, wz, px, pz)
	var delta := pt - CENTER
	var max_r := RADIUS - 6.0
	if delta.length() > max_r:
		if not clamp_edge:
			return
		pt = CENTER + delta.normalized() * max_r
		radius_px *= 0.85
	canvas.draw_circle(pt, radius_px + 1.2, Color(0.02, 0.08, 0.12, 0.85))
	canvas.draw_circle(pt, radius_px, col)


func _draw_map_contents(canvas: Control) -> void:
	if _swimmer == null:
		return
	var px := _swimmer.global_position.x
	var pz := _swimmer.global_position.z

	# 1. Geography: Resort lawn, Golden Beach sand, Foam shoreline, Pool courtyard & basin, Boardwalk, Pier, Lighthouse Island.
	_draw_world_rect(canvas, -65.0, -38.0, 65.0, 27.4, px, pz, Color(0.22, 0.54, 0.32, 0.92))
	_draw_world_rect(canvas, -65.0, 27.4, 65.0, 51.5, px, pz, Color(0.93, 0.82, 0.56, 0.95))
	_draw_world_rect(canvas, -65.0, 51.2, 65.0, 52.3, px, pz, Color(0.88, 0.98, 1.0, 0.65))
	# Courtyard deck & pool water.
	_draw_world_rect(canvas, -9.8, -15.6, 9.8, 15.6, px, pz, Color(0.86, 0.85, 0.80, 0.96))
	_draw_world_rect(canvas, -5.8, -12.3, 5.8, 12.3, px, pz, Color(0.24, 0.84, 0.94, 0.98))
	# Boardwalk & Wooden Sunset Pier.
	_draw_world_rect(canvas, -2.6, 15.6, 2.6, 48.0, px, pz, Color(0.76, 0.57, 0.37, 0.95))
	_draw_world_rect(canvas, -2.7, 48.0, 2.7, 69.5, px, pz, Color(0.66, 0.46, 0.28, 0.98))
	# Offshore Lighthouse Island & jetty.
	_draw_world_rect(canvas, 10.5, 97.0, 26.5, 114.5, px, pz, Color(0.94, 0.84, 0.60, 0.96))
	_draw_world_rect(canvas, 13.8, 93.6, 16.6, 100.8, px, pz, Color(0.68, 0.48, 0.30, 0.96))

	# 2. Resort landmarks & vehicles.
	_draw_blip(canvas, -25.0, -3.0, px, pz, 3.6, Color(1.0, 0.56, 0.24), false) # Sunset Bar
	_draw_blip(canvas, -19.2, 2.8, px, pz, 3.6, Color(0.84, 0.36, 1.0), false) # Sunset Dance Floor
	_draw_blip(canvas, 4.2, 27.5, px, pz, 3.8, Color(1.0, 0.88, 0.28), true) # Surf & Shell Kiosk
	_draw_blip(canvas, -12.5, 31.5, px, pz, 4.2, Color(0.98, 0.72, 0.96), true) # VIP Cabana
	_draw_blip(canvas, -14.5, 49.5, px, pz, 4.0, Color(0.24, 0.88, 1.0), true) # Spiral Waterslide
	_draw_blip(canvas, 4.2, 49.2, px, pz, 3.6, Color(1.0, 0.28, 0.38), true) # Beach Fireworks
	_draw_blip(canvas, 13.5, 45.5, px, pz, 3.8, Color(1.0, 0.52, 0.16), true) # Beach Bonfire
	_draw_blip(canvas, 21.2, 105.6, px, pz, 3.8, Color(1.0, 0.88, 0.24), false) # Lighthouse Hang Glider
	_draw_blip(canvas, 22.8, 110.2, px, pz, 4.2, Color(1.0, 0.34, 0.30), true) # Lighthouse

	if _resort_world:
		for getter in ["get_scooter", "get_paddleboard", "get_jet_ski", "get_flamingo_float"]:
			if _resort_world.has_method(getter):
				var v: Node3D = _resort_world.call(getter)
				if v and v.visible:
					_draw_blip(canvas, v.global_position.x, v.global_position.z, px, pz, 3.3, Color(0.24, 0.96, 0.92), true)
		if _resort_world.has_method("get_scooter_race"):
			var race: Node = _resort_world.get_scooter_race()
			if race and race.is_active():
				var gp: Vector3 = race.get_current_gate_position()
				_draw_blip(canvas, gp.x, gp.z, px, pz, 4.8, Color(0.45, 1.0, 0.45), true)
		if _resort_world.has_method("get_resort_quests"):
			for rq: Dictionary in _resort_world.get_resort_quests():
				var r_item: Node3D = rq["item"]
				if r_item and r_item.visible and not bool(r_item.is_collected()):
					_draw_blip(canvas, r_item.global_position.x, r_item.global_position.z, px, pz, 3.2, Color(1.0, 0.45, 0.68), false)

	# 3. Camera look cone + Player heading triangle at CENTER.
	var cam_yaw := float(_camera_rig.get("yaw")) if _camera_rig else 0.0
	var cam_fwd := Vector2(-sin(cam_yaw), -cos(cam_yaw))
	var cone_l := cam_fwd.rotated(-0.42) * 24.0
	var cone_r := cam_fwd.rotated(0.42) * 24.0
	canvas.draw_colored_polygon(PackedVector2Array([CENTER, CENTER + cone_l, CENTER + cone_r]), Color(1.0, 1.0, 1.0, 0.14))

	var p_yaw := float(_swimmer.get_heading_yaw()) if _swimmer.has_method("get_heading_yaw") else 0.0
	var fwd := Vector2(-sin(p_yaw), -cos(p_yaw))
	var right := Vector2(fwd.y, -fwd.x)
	var tri := PackedVector2Array([
		CENTER + fwd * 7.5,
		CENTER - fwd * 5.0 + right * 4.8,
		CENTER - fwd * 5.0 - right * 4.8,
	])
	var tri_border := PackedVector2Array([
		CENTER + fwd * 9.2,
		CENTER - fwd * 6.2 + right * 6.0,
		CENTER - fwd * 6.2 - right * 6.0,
	])
	canvas.draw_colored_polygon(tri_border, Color(0.02, 0.08, 0.12, 0.95))
	canvas.draw_colored_polygon(tri, Color(1.0, 0.98, 0.92, 1.0))
