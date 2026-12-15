extends Node3D
## Plays nearby water sounds from the swimmer's speed and depth.

signal cue_played(cue: StringName)

const STROKE_INTERVAL := 0.55
const WALK_STEP_INTERVAL := 0.40
const JOG_STEP_INTERVAL := 0.27
const SPLASH_COOLDOWN := 0.4
const MOVEMENT_THRESHOLD_SQUARED := 0.6 * 0.6
const BUBBLE_DELAY_MIN := 1.6
const BUBBLE_DELAY_MAX := 2.6

@export var dive_splash: AudioStream
@export var surface_splash: AudioStream

var _bubble_rng := RandomNumberGenerator.new()
var _submerged := false
var _stroke_remaining := 0.0
var _step_remaining := 0.0
var _bubble_remaining := 0.0
var _dive_cooldown := 0.0
var _surface_cooldown := 0.0

@onready var _swimmer: CharacterBody3D = get_parent()
@onready var _stroke: AudioStreamPlayer3D = $Stroke
@onready var _splash: AudioStreamPlayer3D = $Splash
@onready var _bubbles: AudioStreamPlayer3D = $Bubbles
var _board_spring: AudioStreamPlayer3D
var _deck_step: AudioStreamPlayer3D


func _ready() -> void:
	_submerged = _swimmer.is_underwater()
	_bubble_rng.seed = 14
	if _submerged:
		_schedule_bubbles()
	_board_spring = AudioStreamPlayer3D.new()
	_board_spring.name = "BoardSpring"
	_board_spring.stream = load("res://assets/audio/board_spring.wav")
	_board_spring.unit_size = 4.5
	_board_spring.max_distance = 16.0
	_board_spring.bus = &"Effects"
	add_child(_board_spring)
	_deck_step = AudioStreamPlayer3D.new()
	_deck_step.name = "DeckStep"
	_deck_step.stream = load("res://assets/audio/deck_step.wav")
	_deck_step.unit_size = 3.5
	_deck_step.max_distance = 12.0
	_deck_step.bus = &"Effects"
	add_child(_deck_step)
	if _swimmer.has_signal("diving_board_launched"):
		_swimmer.diving_board_launched.connect(_on_board_launched)
	for player in [_stroke, _splash, _bubbles, _board_spring, _deck_step]:
		player.tree_exiting.connect(player.stop)


func _physics_process(delta: float) -> void:
	var at_surface: bool = _swimmer.is_at_surface()
	var underwater: bool = _swimmer.is_underwater()
	_update_splash(at_surface, underwater, delta)

	_stroke_remaining = maxf(0.0, _stroke_remaining - delta)
	_step_remaining = maxf(0.0, _step_remaining - delta)
	var velocity := _swimmer.get_real_velocity()
	var walk_vel := _swimmer.velocity
	if _swimmer.has_method("is_walking_on_deck") and bool(_swimmer.is_walking_on_deck()) and Vector2(walk_vel.x, walk_vel.z).length_squared() > MOVEMENT_THRESHOLD_SQUARED:
		if _step_remaining == 0.0 and _deck_step:
			_step_remaining = JOG_STEP_INTERVAL if (_swimmer.has_method("is_sprinting") and bool(_swimmer.is_sprinting())) else WALK_STEP_INTERVAL
			_deck_step.pitch_scale = _bubble_rng.randf_range(0.92, 1.08)
			_play(_deck_step, &"deck_step")
	var paddling := _swimmer.has_method("is_riding_paddleboard") and bool(_swimmer.is_riding_paddleboard())
	if (at_surface or paddling) and Vector2(velocity.x, velocity.z).length_squared() > MOVEMENT_THRESHOLD_SQUARED:
		if _stroke_remaining == 0.0:
			_stroke_remaining = 0.72 if paddling else STROKE_INTERVAL
			_play(_stroke, &"stroke")

	if underwater and velocity.length_squared() > MOVEMENT_THRESHOLD_SQUARED:
		_bubble_remaining -= delta
		if _bubble_remaining <= 0.0:
			_schedule_bubbles()
			_play(_bubbles, &"bubbles")


func _update_splash(at_surface: bool, underwater: bool, delta: float) -> void:
	_dive_cooldown = maxf(0.0, _dive_cooldown - delta)
	_surface_cooldown = maxf(0.0, _surface_cooldown - delta)
	# Keep the last state between the two depths so small bobs are quiet.
	if _submerged and at_surface:
		_submerged = false
		if _surface_cooldown == 0.0:
			_surface_cooldown = SPLASH_COOLDOWN
			_splash.stream = surface_splash
			_play(_splash, &"resurface")
	elif not _submerged and underwater:
		_submerged = true
		_schedule_bubbles()
		if _dive_cooldown == 0.0:
			_dive_cooldown = SPLASH_COOLDOWN
			_splash.stream = dive_splash
			_play(_splash, &"dive")


func _schedule_bubbles() -> void:
	_bubble_remaining = _bubble_rng.randf_range(BUBBLE_DELAY_MIN, BUBBLE_DELAY_MAX)


func _play(player: AudioStreamPlayer3D, cue: StringName) -> void:
	player.play()
	cue_played.emit(cue)


func _on_board_launched() -> void:
	if _board_spring:
		_play(_board_spring, &"board_spring")


## Stops ongoing cues before the audio mixer shuts down.
func stop_cues() -> void:
	set_physics_process(false)
	_stroke.stop()
	_splash.stop()
	_bubbles.stop()
	if _board_spring:
		_board_spring.stop()
	if _deck_step:
		_deck_step.stop()
