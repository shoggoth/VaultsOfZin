extends Node

@export var pool_group := "return_to_pool"				## Nodes in this group will be returned to the pool during the next sweep
@export var pool_fill_count: int = 1					## The number of nodes to be created when there is nothing in the pool
@export_range(-1, 0) var child_index: int = -1			## Index of the spawned node in the pool to be reparented to the live node (-1 last node)

@onready var pool: Node = %Pool
@onready var live: Node = %Live
@onready var _reset_interp: bool = ProjectSettings.get_setting("physics/common/physics_interpolation", false)

func _ready() -> void:
	if !pool || !live: push_error("No pool and/or live node set")

func _process(_delta: float) -> void:
	# Sweep the live children for those that have been marked as needing recycle
	for o in live.get_children():
		if o.is_in_group(pool_group):
			o.remove_from_group(pool_group)
			o.reparent(pool)

func spawn(create: Callable, setup: Callable) -> void:
	if !pool.get_child_count():
		for i in pool_fill_count:
			pool.add_child(create.call(i))
	var spawned := pool.get_child(child_index)
	setup.call(spawned).reparent(live)
	if _reset_interp: spawned.reset_physics_interpolation()

func spawn_scene(scene: PackedScene, setup: Callable) -> void:
	spawn(func(_i: int) -> Node: return scene.instantiate(), setup)

func recycle_all() -> void:
	live.get_children().any(func(n: Node) -> void: n.add_to_group(pool_group))
