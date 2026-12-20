class_name CharacterDef extends Resource

@export var foo_val: int

func setup(sender: Variant) -> void:
	prints("CharacterDef.setup value =", foo_val, sender)
