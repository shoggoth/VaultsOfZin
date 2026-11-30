class_name CharacterDef extends Resource

@export var foo_val: int

var direction: float:
	get: return Input.get_axis("left", "right")
var jump := false:
	get: return Input.is_action_just_pressed("jump")
var jump_held := false:
	get: return Input.is_action_pressed("jump")
var crouch := false:
	get: return Input.is_action_pressed("down")
var dash_button_held := false:
	get: return Input.is_action_pressed("dash")

func setup_move(move: PlatformMovement) -> void:
	prints("CharacterDef.setup_move value =", foo_val, move)
