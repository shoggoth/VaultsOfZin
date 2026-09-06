class_name Transition extends CanvasLayer

@export var fade_time := 0.25

var fade: float: set = _set_fade

var _fade_tween: Tween

func fade_out() -> void:
	if !visible: return
	do_tween_fade(1.0, fade_time)

func fade_in() -> void:
	if !visible: return
	do_tween_fade(0.0, fade_time * fade)

func do_tween_fade(target_value: float, duration: float) -> void:
	if _fade_tween: _fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "fade", target_value, duration)

func _set_fade(value: float) -> void:
	if fade == value: return
	fade = value
	print(fade)
	#$Sprite2D.modulate = Color(Color.WHITE, fade)
