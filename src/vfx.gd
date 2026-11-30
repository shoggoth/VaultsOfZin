class_name VFX extends Node2D
# TODO: Make this more general and put the code in the ParticleCongig maybe and a placeholder for the scenes

#const DUST = preload("uid://dfbuarttortgt")
#const HIT_PS = preload("uid://cosvq6bwacmaj")

func create_sprite_effect(animation_name: String, pos: Vector2) -> Node2D:
	#var dust: Sprite2D = DUST.instantiate()
	var dust := Sprite2D.new()
	dust.position = pos
	add_child(dust)
	dust.get_node("AnimationPlayer").play(animation_name)
	return dust

func create_particle_effect(pos: Vector2, direction: Vector2, config: ParticleConfig = null) -> GPUParticles2D:
	#var hit_ps: GPUParticles2D = HIT_PS.instantiate()
	var hit_ps := GPUParticles2D.new() # TODO: Placeholder for compilation
	hit_ps.position = pos
	hit_ps.process_material.direction = Vector3(direction.x, direction.y, 0.0)
	if config:
		hit_ps.amount = config.amount
		hit_ps.self_modulate = config.colour
		hit_ps.texture = config.texture
	hit_ps.finished.connect(hit_ps.queue_free)
	add_child(hit_ps)
	hit_ps.restart()
	return hit_ps

func clear() -> void:
	for c in get_children(): c.queue_free()
