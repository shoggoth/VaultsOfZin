class_name Transition extends CanvasLayer

@export var min_value := 0.0
@export var max_value := 1.0
@export var fade_time := 0.25

var _fade_tween: Tween

func _ready() -> void:
	$Mesh2D.material.set_shader_parameter("progress", max_value)

func fade_in() -> Signal:
	do_tween_fade(max_value, fade_time)
	return _fade_tween.finished

func fade_out() -> Signal:
	do_tween_fade(min_value, fade_time)
	return _fade_tween.finished

func do_tween_fade(target_value: float, duration: float) -> void:
	if _fade_tween: _fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property($Mesh2D.material, "shader_parameter/progress", target_value, duration)
