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
	# NOTE: Button press and release in the same frame will result in 0 delta
	var jp := Input.is_action_just_pressed(name)
	var jr := Input.is_action_just_released(name)
	return 0 if jp == jr else 1 if jp else -1
