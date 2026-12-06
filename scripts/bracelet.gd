extends Node3D
## The lost bracelet. It glints so it can be spotted from the surface and
## reports when the swimmer is close enough to recognize it.

signal swimmer_approached
signal swimmer_left

@onready var _light: OmniLight3D = $GlintLight


func _ready() -> void:
	var area: Area3D = $InspectArea
	area.body_entered.connect(func(_body: Node3D) -> void: swimmer_approached.emit())
	area.body_exited.connect(func(_body: Node3D) -> void: swimmer_left.emit())


func _process(_delta: float) -> void:
	# Matches the twinkle in glint.gdshader.
	var t := Time.get_ticks_msec() / 1000.0
	var twinkle := 0.25 + 0.75 * pow(0.5 + 0.5 * sin(t * 2.7), 3.0)
	_light.light_energy = 0.4 + 1.6 * twinkle
