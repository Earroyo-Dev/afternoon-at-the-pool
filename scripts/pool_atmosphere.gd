extends Node
## Gradually shifts the afternoon pool lighting from bright mid-afternoon (0.0)
## to warm golden hour (1.0), and supports explicit Midday, Sunset, or moonlit
## Night Swim lighting via GameSettings.time_of_day.

const TRANSITION_SPEED := 0.38
const NIGHT_TRANSITION_SPEED := 1.15
const CYCLE_DURATION_SECONDS := 150.0

const SUN_COLOR_START := Color(1.0, 0.93, 0.80, 1.0)
const SUN_COLOR_GOLDEN := Color(1.0, 0.72, 0.44, 1.0)
const SUN_COLOR_NIGHT := Color(0.56, 0.72, 1.0, 1.0)
const SUN_ENERGY_START := 1.2
const SUN_ENERGY_GOLDEN := 1.32
const SUN_ENERGY_NIGHT := 0.34

const SKY_TOP_START := Color(0.32, 0.55, 0.85, 1.0)
const SKY_TOP_GOLDEN := Color(0.24, 0.34, 0.66, 1.0)
const SKY_TOP_NIGHT := Color(0.03, 0.06, 0.16, 1.0)
const SKY_HORIZON_START := Color(0.88, 0.84, 0.76, 1.0)
const SKY_HORIZON_GOLDEN := Color(0.99, 0.64, 0.40, 1.0)
const SKY_HORIZON_NIGHT := Color(0.10, 0.17, 0.34, 1.0)
const GROUND_HORIZON_START := Color(0.88, 0.84, 0.76, 1.0)
const GROUND_HORIZON_GOLDEN := Color(0.94, 0.60, 0.40, 1.0)
const GROUND_HORIZON_NIGHT := Color(0.06, 0.11, 0.22, 1.0)

const CAUSTIC_START := Color(0.76, 0.96, 1.0, 1.0)
const CAUSTIC_GOLDEN := Color(1.0, 0.88, 0.66, 1.0)
const CAUSTIC_NIGHT := Color(0.32, 0.94, 1.0, 1.0)

var _story_progress := 0.0
var _current := 0.0
var _target := 0.0
var _night_current := 0.0
var _night_target := 0.0
var _cycle_phase := 0.0
var _sky_accum := 0.0
var _base_sun_rot := Vector3.ZERO
var _golden_sun_rot := Vector3.ZERO
var _night_sun_rot := Vector3.ZERO
var _sky_material: ProceduralSkyMaterial
var _tiles_material: ShaderMaterial
var _fairy_lights: Node
var _sky_clouds: Node
var _night_details: Node
var _garden_life: Node
var _resort_world: Node

@onready var _sun: DirectionalLight3D = $"../Sun"
@onready var _world_env: WorldEnvironment = $"../WorldEnvironment"
@onready var _deck: CSGBox3D = $"../Pool/Deck"


func _ready() -> void:
	_base_sun_rot = _sun.rotation_degrees
	_golden_sun_rot = Vector3(
		_base_sun_rot.x + 19.0,
		_base_sun_rot.y + 12.0,
		_base_sun_rot.z
	)
	_night_sun_rot = Vector3(
		_base_sun_rot.x - 6.0,
		_base_sun_rot.y - 32.0,
		_base_sun_rot.z
	)
	if _world_env.environment and _world_env.environment.sky:
		_world_env.environment.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		_sky_material = _world_env.environment.sky.sky_material as ProceduralSkyMaterial
	if _deck:
		_tiles_material = _deck.material as ShaderMaterial
	_cache_props()
	GameSettings.changed.connect(_on_settings_changed)
	_resolve_targets(true)


func _process(delta: float) -> void:
	if GameSettings.time_of_day == "cycle":
		_step_live_cycle(delta)
		return
	if is_equal_approx(_current, _target) and is_equal_approx(_night_current, _night_target):
		return
	var prog_speed := TRANSITION_SPEED if GameSettings.time_of_day == "auto" else NIGHT_TRANSITION_SPEED
	_current = move_toward(_current, _target, delta * prog_speed)
	_night_current = move_toward(_night_current, _night_target, delta * NIGHT_TRANSITION_SPEED)
	_sky_accum += delta
	var done := is_equal_approx(_current, _target) and is_equal_approx(_night_current, _night_target)
	var update_sky := _sky_accum >= 0.15 or done
	if update_sky:
		_sky_accum = 0.0
	_apply(_current, _night_current, update_sky)


func advance_cycle_for_test(seconds: float) -> void:
	_step_live_cycle(seconds, true)


func get_cycle_phase() -> float:
	return _cycle_phase


func _step_live_cycle(delta: float, force_sky: bool = false) -> void:
	_cycle_phase = fmod(_cycle_phase + delta / CYCLE_DURATION_SECONDS, 1.0)
	if _cycle_phase < 0.0:
		_cycle_phase += 1.0
	var p := _cycle_phase
	var golden := 0.0
	var night := 0.0
	if p < 0.30:
		golden = smoothstep(0.08, 0.30, p)
		night = 0.0
	elif p < 0.50:
		golden = 1.0
		night = smoothstep(0.34, 0.50, p)
	elif p < 0.74:
		golden = 1.0
		night = 1.0
	else:
		night = 1.0 - smoothstep(0.74, 0.86, p)
		golden = 1.0 - smoothstep(0.80, 0.96, p)
	_target = golden
	_night_target = night
	_current = golden
	_night_current = night
	_sky_accum += delta
	var update_sky := force_sky or _sky_accum >= 0.12
	if update_sky:
		_sky_accum = 0.0
	_apply(_current, _night_current, update_sky)


func set_progress(ratio: float, immediate: bool = false) -> void:
	_story_progress = clampf(ratio, 0.0, 1.0)
	_resolve_targets(immediate)


func get_progress() -> float:
	return _current


func get_target_progress() -> float:
	return _target


func get_night_mix() -> float:
	return _night_current


func get_evening_factor() -> float:
	return maxf(smoothstep(0.55, 1.0, _current), _night_current)


func _on_settings_changed() -> void:
	_resolve_targets(false)


func _resolve_targets(immediate: bool) -> void:
	match GameSettings.time_of_day:
		"midday":
			_target = 0.0
			_night_target = 0.0
		"sunset":
			_target = 1.0
			_night_target = 0.0
		"night":
			_target = 1.0
			_night_target = 1.0
		"cycle":
			_step_live_cycle(0.0, true)
			return
		_:
			_target = _story_progress
			_night_target = 0.0
	if immediate:
		_current = _target
		_night_current = _night_target
		_sky_accum = 0.0
		_apply(_current, _night_current, true)


func _cache_props() -> void:
	var props := get_parent().get_node_or_null("PoolsideProps")
	if props == null:
		return
	_fairy_lights = props.get_node_or_null("FairyLights")
	_sky_clouds = props.get_node_or_null("SkyClouds")
	_night_details = props.get_node_or_null("NightDetails")
	_garden_life = props.get_node_or_null("GardenLife")
	_resort_world = props.get_node_or_null("ResortWorld")


func _apply(t: float, n: float, update_sky: bool) -> void:
	var s := smoothstep(0.0, 1.0, t)
	var ns := smoothstep(0.0, 1.0, n)
	var day_gold_rot := _base_sun_rot.lerp(_golden_sun_rot, s)
	var day_gold_col := SUN_COLOR_START.lerp(SUN_COLOR_GOLDEN, s)
	var day_gold_energy := lerpf(SUN_ENERGY_START, SUN_ENERGY_GOLDEN, s)
	_sun.rotation_degrees = day_gold_rot.lerp(_night_sun_rot, ns)
	_sun.light_color = day_gold_col.lerp(SUN_COLOR_NIGHT, ns)
	_sun.light_energy = lerpf(day_gold_energy, SUN_ENERGY_NIGHT, ns)

	if update_sky and _sky_material:
		_sky_material.sky_top_color = SKY_TOP_START.lerp(SKY_TOP_GOLDEN, s).lerp(SKY_TOP_NIGHT, ns)
		_sky_material.sky_horizon_color = SKY_HORIZON_START.lerp(SKY_HORIZON_GOLDEN, s).lerp(SKY_HORIZON_NIGHT, ns)
		_sky_material.ground_horizon_color = GROUND_HORIZON_START.lerp(GROUND_HORIZON_GOLDEN, s).lerp(GROUND_HORIZON_NIGHT, ns)
	if _tiles_material:
		_tiles_material.set_shader_parameter("caustic_color", CAUSTIC_START.lerp(CAUSTIC_GOLDEN, s).lerp(CAUSTIC_NIGHT, ns))

	if _fairy_lights == null or _sky_clouds == null or _night_details == null or _garden_life == null or _resort_world == null:
		_cache_props()
	var evening := maxf(smoothstep(0.55, 1.0, t), ns)
	if _fairy_lights and _fairy_lights.has_method("set_evening_intensity"):
		_fairy_lights.set_evening_intensity(evening)
	if _resort_world and _resort_world.has_method("set_evening_intensity"):
		_resort_world.set_evening_intensity(evening)
	if _sky_clouds and _sky_clouds.has_method("set_golden_progress"):
		_sky_clouds.set_golden_progress(s, ns)
	if _night_details and _night_details.has_method("set_night_intensity"):
		_night_details.set_night_intensity(ns)
	if _garden_life and _garden_life.has_method("set_night_intensity"):
		_garden_life.set_night_intensity(maxf(smoothstep(0.82, 1.0, t) * 0.45, ns))
