@tool class_name LevelBounds extends Node2D

@export_range(480, 2048, 16, "suffix:px") var width := 640:
	set(w):
		width = w
		queue_redraw()
@export_range(270, 2048, 9, "suffix:px") var height := 360:
	set(h):
		height = h
		queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint():
		z_index = 256 # Is this the maximum Z?
		return
	var cam: Camera2D = get_viewport().get_camera_2d()
	while (!cam):
		await get_tree().process_frame
		cam = get_viewport().get_camera_2d()
	# Set the camera limits
	var pos: Vector2i = global_position
	cam.limit_left = pos.x
	cam.limit_right = pos.x + width
	cam.limit_top = pos.y
	cam.limit_bottom = pos.y + height
	cam.reset_smoothing()
	queue_free()

func _draw() -> void:
	if Engine.is_editor_hint():
		var r := Rect2(Vector2.ZERO, Vector2(width, height))
		draw_rect(r, Color(0.0, 0.45, 1.0, 0.25), false, 1)
		draw_rect(r, Color(0.0, 0.45, 1.0, 1.0), false)
