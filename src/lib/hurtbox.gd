class_name HurtBox extends Area2D
# NOTE: Set the collision layer

signal damage_taken(from: HitBox)

@export var hittable := true
@export var rehit_time := 0.0

func _ready() -> void:
	monitoring = false
	monitorable = !monitoring

func make_invulnerable(time: float) -> void:
	set_deferred("monitorable", false)
	await get_tree().create_timer(time).timeout
	monitorable = true

func take_damage(from: HitBox) -> void:
	if !hittable: return
	damage_taken.emit(from)
	if rehit_time > 0: make_invulnerable(rehit_time)
