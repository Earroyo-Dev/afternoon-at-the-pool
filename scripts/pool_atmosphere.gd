extends Node
## Gradually shifts the afternoon pool lighting from bright mid-afternoon (0.0)
## to warm golden hour (1.0) as the player returns lost treasures.

const TRANSITION_SPEED := 0.38

const SUN_COLOR_START := Color(1.0, 0.93, 0.80, 1.0)
const SUN_COLOR_GOLDEN := Color(1.0, 0.72, 0.44, 1.0)
const SUN_ENERGY_START := 1.2
const SUN_ENERGY_GOLDEN := 1.32

const SKY_TOP_START := Color(0.32, 0.55, 0.85, 1.0)
const SKY_TOP_GOLDEN := Color(0.24, 0.34, 0.66, 1.0)
const SKY_HORIZON_START := Color(0.88, 0.84, 0.76, 1.0)
const SKY_HORIZON_GOLDEN := Color(0.99, 0.64, 0.40, 1.0)
const GROUND_HORIZON_START := Color(0.88, 0.84, 0.76, 1.0)
const GROUND_HORIZON_GOLDEN := Color(0.94, 0.60, 0.40, 1.0)

const CAUSTIC_START := Color(0.76, 0.96, 1.0, 1.0)
const CAUSTIC_GOLDEN := Color(1.0, 0.88, 0.66, 1.0)

var _current := 0.0
var _target := 0.0
var _sky_accum := 0.0
var _base_sun_rot := Vector3.ZERO
var _golden_sun_rot := Vector3.ZERO
var _sky_material: ProceduralSkyMaterial
var _tiles_material: ShaderMaterial
var _fairy_lights: Node
var _sky_clouds: Node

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
	if _world_env.environment and _world_env.environment.sky:
		_world_env.environment.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		_sky_material = _world_env.environment.sky.sky_material as ProceduralSkyMaterial
	if _deck:
		_tiles_material = _deck.material as ShaderMaterial
	var props := get_parent().get_node_or_null("PoolsideProps")
	if props:
		_fairy_lights = props.get_node_or_null("FairyLights")
		_sky_clouds = props.get_node_or_null("SkyClouds")
	_apply(0.0, true)


func _process(delta: float) -> void:
	if is_equal_approx(_current, _target):
		return
	_current = move_toward(_current, _target, delta * TRANSITION_SPEED)
	_sky_accum += delta
	var update_sky := _sky_accum >= 0.15 or is_equal_approx(_current, _target)
	if update_sky:
		_sky_accum = 0.0
	_apply(_current, update_sky)


func set_progress(ratio: float, immediate: bool = false) -> void:
	_target = clampf(ratio, 0.0, 1.0)
	if immediate:
		_current = _target
		_sky_accum = 0.0
		_apply(_current, true)


func get_progress() -> float:
	return _current


func get_target_progress() -> float:
	return _target


func _apply(t: float, update_sky: bool) -> void:
	var s := smoothstep(0.0, 1.0, t)
	_sun.rotation_degrees = _base_sun_rot.lerp(_golden_sun_rot, s)
	_sun.light_color = SUN_COLOR_START.lerp(SUN_COLOR_GOLDEN, s)
	_sun.light_energy = lerpf(SUN_ENERGY_START, SUN_ENERGY_GOLDEN, s)
	if update_sky and _sky_material:
		_sky_material.sky_top_color = SKY_TOP_START.lerp(SKY_TOP_GOLDEN, s)
		_sky_material.sky_horizon_color = SKY_HORIZON_START.lerp(SKY_HORIZON_GOLDEN, s)
		_sky_material.ground_horizon_color = GROUND_HORIZON_START.lerp(GROUND_HORIZON_GOLDEN, s)
	if _tiles_material:
		_tiles_material.set_shader_parameter("caustic_color", CAUSTIC_START.lerp(CAUSTIC_GOLDEN, s))
	if _fairy_lights == null or _sky_clouds == null:
		var props := get_parent().get_node_or_null("PoolsideProps")
		if props:
			_fairy_lights = props.get_node_or_null("FairyLights")
			_sky_clouds = props.get_node_or_null("SkyClouds")
	if _fairy_lights and _fairy_lights.has_method("set_evening_intensity"):
		_fairy_lights.set_evening_intensity(smoothstep(0.55, 1.0, t))
	if _sky_clouds and _sky_clouds.has_method("set_golden_progress"):
		_sky_clouds.set_golden_progress(s)
