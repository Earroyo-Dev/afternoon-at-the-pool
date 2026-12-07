extends Node3D
## The lost bracelet. It glints so it can be spotted from the surface and
## reports when the swimmer is close enough to recognize it.

signal swimmer_approached
signal swimmer_left

var _collected := false

@onready var _light: OmniLight3D = $GlintLight
@onready var _glint_audio: AudioStreamPlayer3D = $GlintAudio
@onready var _inspect_area: Area3D = $InspectArea


func _ready() -> void:
	_glint_audio.tree_exiting.connect(_glint_audio.stop)
	_inspect_area.body_entered.connect(func(_body: Node3D) -> void:
		if not _collected:
			swimmer_approached.emit()
	)
	_inspect_area.body_exited.connect(func(_body: Node3D) -> void:
		if not _collected:
			swimmer_left.emit()
	)


func is_collected() -> bool:
	return _collected


## Stops the positional twinkle before the audio mixer shuts down.
func stop_cues() -> void:
	_glint_audio.stop()


## Removes the bracelet and its glint from the pool floor once picked up.
func collect() -> void:
	if _collected:
		return
	_collected = true
	set_process(false)
	_light.light_energy = 0.0
	_glint_audio.stop()
	_inspect_area.set_deferred("monitoring", false)
	hide()


## Silently restores the bracelet as already collected when continuing a saved swim.
func restore_collected() -> void:
	collect()


func _process(_delta: float) -> void:
	# Matches the twinkle in glint.gdshader.
	var t := Time.get_ticks_msec() / 1000.0
	var twinkle := 0.25 + 0.75 * pow(0.5 + 0.5 * sin(t * 2.7), 3.0)
	_light.light_energy = 0.4 + 1.6 * twinkle
