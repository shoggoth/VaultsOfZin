class_name CharacterDef extends Resource

@export var foo_val: int

var direction: float:
	get: return Input.get_axis("left", "right")
var jump_delta := 0:
	get: return _button_delta("jump")
var crouch_delta := 0:
	get: return _button_delta("down")
var dash_delta := 0:
	get: return _button_delta("dash")

func setup_move(move: PlatformMovement) -> void:
	prints("CharacterDef.setup_move value =", foo_val, move)

func _button_delta(name: String) -> int:
	return 1 if Input.is_action_just_pressed(name) else -1 if Input.is_action_just_released(name) else 0
