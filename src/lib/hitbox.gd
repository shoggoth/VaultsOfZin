class_name HitBox extends Area2D
# NOTE: Set the collision Mask

@export var damage_dealt := 1.0
@export var free_after_hit := false
@export var one_shot := false

func _ready() -> void:
	monitoring = true
	monitorable = !monitoring
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HurtBox: hit(area)

func hit(hurt_box: HurtBox) -> void:
	hurt_box.take_damage(self)
	if free_after_hit: queue_free()
	elif one_shot: self.area_entered.disconnect(_on_area_entered)
