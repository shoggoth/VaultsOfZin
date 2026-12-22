extends Node

@export var tag: String = "Untagged"

func _ready() -> void:
	prints("Ready: ", tag, name)

func _enter_tree() -> void:
	prints("Enter tree: ", tag, name)
