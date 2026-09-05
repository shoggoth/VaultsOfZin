class_name RangedAttack extends Attack

@export_group("Ranged")
@export var energy := 1.0					## The amount of energy in this system. For use in fuse time, explode force etc.
@export var timeout := 1.0					## Time for the projectile to live
@export var bullet: PackedScene				## The scene to be used for the projectile
@export var global_position := true			## Use global positioning and parent to owner

func start(parent: Node2D, direction: Vector2 = Vector2.ZERO) -> bool:
	if !super.start(parent, direction): return false
	var b = scene.instantiate()
	if "direction" in b: b.direction = direction
	if "duration" in b: b.duration = timeout
	if global_position:
		b.position = parent.global_position
		b.reset_physics_interpolation()
		#parent.get_tree().root.add_child(b)
	else:
		b.position = Vector2.ZERO
		#parent.add_child(b)
	return true
