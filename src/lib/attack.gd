@abstract class_name Attack extends Resource

signal attack_started(attack: Attack, direction: Vector2)
signal attack_ended(attack: Attack)

enum MovementType { STILL, MOVE, DASH, FALL }

@export_group("Attack")
@export var id: String										## The identifier of this attack
@export var enabled := true
@export var grounded := false								## Only allow the attack if the attacker's body is grounded
@export var movement_type: MovementType						## How to move during the attack
@export var vector := Vector2.ZERO							## Movement vector
@export_range(0.0, 9.0) var attack_time := 0.0				## Duration of the attack
@export_range(0.0, 9.0) var cooldown_time := 0.0			## Cooldown time for the attack, or no cooldown if zero
@export_subgroup("Options")
@export var animation_name: String				## The animation to play when this attack triggers, none if the string is empty
@export var scene: PackedScene					## The scene to be used for local effects or bullets
@export var sfx: AudioStream					## Attack sound for audio player

var can_attack: bool = true:
	get:
		return can_attack && enabled
	set(value):
		if value == can_attack || !enabled: return
		can_attack = value

func start(parent: Node2D, direction: Vector2 = Vector2.ZERO) -> bool:
	# TODO: Revisit this and the subclasses when more attacks are in place
	if !can_attack: return false
	attack_started.emit(self, direction)
	if attack_time > 0.0:
		var attack_root = scene.instantiate()
		attack_root.name = id
		parent.add_child(attack_root)
		parent.get_tree().create_timer(attack_time).timeout.connect(func():
			attack_root.queue_free()
			attack_ended.emit(self)
			)
	if cooldown_time > 0.0:
		can_attack = false
		parent.get_tree().create_timer(cooldown_time).timeout.connect(func(): can_attack = true)
	return true
