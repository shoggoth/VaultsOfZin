class_name Portal extends Area2D

@export_file("*.tscn") var target_level: String
@export var target_name := "PlayerSpawn"
@export var enabled := true
@export var enable_time := 0.0
@export var warp_mask := Vector2.ZERO

func _ready() -> void:
	monitorable = false
	if enable_time: await get_tree().create_timer(enable_time).timeout
	body_entered.connect(_on_body_entered)

func _on_body_entered(_body: Node2D) -> void:
	if enabled:
		if target_level:
			Game.transition_to_scene(target_level, post_transition.bind(target_name, warp_mask))
		else:
			Game.warp_player_to(owner.find_child(target_name).global_position, warp_mask)

static var post_transition := func(scn: Node, target_node_name: String, wm: Vector2) -> void:
	Game.warp_player_to(scn.find_child(target_node_name).global_position, wm, scn)
