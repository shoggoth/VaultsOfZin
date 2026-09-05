class_name MeleeAttack extends Attack

enum DamageType { CRUSH, CUT }

@export_group("Melee")
@export var stamina_cost: float
@export var two_handed := false
@export var damage_type: DamageType
