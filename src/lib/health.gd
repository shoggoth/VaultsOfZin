class_name Health extends Node
# TODO: Check the new timer works

signal destroyed
signal lives_changed(lives: int)
signal health_changed(health: float, max_health: float)
signal invincibility_changed(state: bool)

const MAX_HEALTH = 32.0

@export_group("Lives")
@export var lives: int = 1:
	set(value):
		if value < 0 || value == lives: return
		lives = value
		lives_changed.emit(lives)
@export_group("Health")
@export_range(0, MAX_HEALTH, 1.0, "suffix:hp") var max_health: float = 1.0:
	set(value):
		if value != max_health:
			max_health = value
			health = clampf(health, health, max_health)
			health_changed.emit(health, max_health)
@export_range(0, MAX_HEALTH, 0.5, "suffix:hp") var health: float = 1.0:
	set(value):
		if value == health || value > max_health: return
		health = value
		health_changed.emit(health, max_health)
@export var damage_factor: float = 1.0
@export_group("Invincibility")
@export var invincibility_time: float = 0

var data : Dictionary:
	get:
		return { lives = lives, max_health = max_health, health = health }
	set(value):
		lives = value.lives
		max_health = value.max_health
		health = value.health
var invincible := false: set = _set_invincible

func _ready() -> void:
	lives_changed.emit(lives)
	health_changed.emit(health, max_health)

func damage(dmg: float) -> float:
	if !invincible:
		dmg *= damage_factor
		health -= dmg
		if health > 0: invincible = invincibility_time > 0
		else:
			lives -= 1
			if lives > 0:
				health = max_health
			else:
				destroyed.emit()
	return health

func heal(amount: float = max_health) -> float:
	health = clamp(health + amount, health, max_health)
	return health

func _set_invincible(value: bool) -> void:
	if value == invincible || (value && invincibility_time <= 0): return
	invincible = value
	invincibility_changed.emit(invincible)
	get_tree().create_timer(invincibility_time).timeout.connect(func() -> void: invincible = false)

func _on_damage_taken(from: HitBox) -> void:
	damage(from.damage_dealt)

static func find(from: Node, node_name: String = "Health") -> Health: return from.find_child(node_name) as Health
