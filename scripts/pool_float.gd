extends Node3D
## Gently bobs and tilts a decorative inflatable pool ring on the water surface.

@export var bob_amplitude := 0.035
@export var bob_speed := 1.45
@export var tilt_degrees := 4.0

var _time := 0.0
var _base_y := 0.0


func _ready() -> void:
	_base_y = Water.LEVEL + 0.04


func _process(delta: float) -> void:
	_time += delta
	position.y = _base_y + sin(_time * bob_speed) * bob_amplitude
	rotation_degrees.x = sin(_time * bob_speed * 0.8 + 0.7) * tilt_degrees
	rotation_degrees.z = cos(_time * bob_speed * 0.65) * tilt_degrees
	rotation_degrees.y = fmod(_time * 4.5, 360.0)
