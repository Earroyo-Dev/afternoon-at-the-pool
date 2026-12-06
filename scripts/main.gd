extends Node3D
## Sets up controls, switches between above-water and underwater views, and
## shows the player what they have found.

const BRACELET_DESCRIPTION := "A bracelet with a tiny blue fish bead."

@onready var _swimmer: CharacterBody3D = $Swimmer
@onready var _camera_rig: Node3D = $CameraRig
@onready var _environment: Environment = $PoolEnvironment/WorldEnvironment.environment
@onready var _underwater_tint: ColorRect = $HUD/UnderwaterTint
@onready var _discovery_label: Label = $HUD/DiscoveryLabel


func _ready() -> void:
	_discovery_label.text = ""
	$Bracelet.swimmer_approached.connect(_on_bracelet_approached)
	$Bracelet.swimmer_left.connect(_on_bracelet_left)
	if "--autotest" in OS.get_cmdline_user_args():
		add_child(load("res://tools/autotest.gd").new())
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	var underwater: bool = _camera_rig.camera.global_position.y < Water.LEVEL
	_environment.fog_enabled = underwater
	_underwater_tint.visible = underwater


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_bracelet_approached() -> void:
	_discovery_label.text = BRACELET_DESCRIPTION


func _on_bracelet_left() -> void:
	_discovery_label.text = ""
