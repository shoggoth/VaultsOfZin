class_name CharacterGraphics2D extends Node2D
# NOTE: All animation names are converted to lower case

@export var check_anim_exists := true

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var flip_h := false:
	get:
		return $Sprite2D.flip_h
	set(value):
		$Sprite2D.flip_h = value
var animation : String:
	get:
		return animation_player.current_animation
	set(value):
		var an := value.to_lower()
		if check_anim_exists && !animation_player.has_animation(an): return
		animation_player.play(an)
		match an:
			"jump", "fall":
				animation_player.pause()

func _ready() -> void:
	print("Animation ready")

func _on_flip(value: bool) -> void:
	flip_h = value

func _on_jump_fall_frame(value: float) -> void:
	var is_paused := animation_player.is_animation_active() && !animation_player.is_playing()
	if is_paused: animation_player.seek(value, true)
	# TODO: fix this (try putting in a pause after the seek?)

func _on_move_state_changed(_from: State, to: State) -> void:
	animation = to.get_meta("animation", to.name)
