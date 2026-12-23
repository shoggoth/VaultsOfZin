class_name SaveGame extends Resource

enum PlayerAbilities { DASH, DOUBLE_JUMP, BALL, SLAM }

const SAVE_PATH_FORMAT = "user://SaveGame-%d.tres"
const START_SCENE = "res://scene/playground.tscn"

@export_file("*.tscn") var scene_path := START_SCENE
@export var discovered_areas := [START_SCENE]
@export var database := {}								# TODO: use func get_or_add for this dict's values
@export var player_abilities: Array[PlayerAbilities] 	# TODO: Move this to the database

static func exists(slot: int = 0) -> bool:
	return ResourceLoader.exists(SAVE_PATH_FORMAT % slot)

static func load(slot: int = 0) -> SaveGame:
	if exists(slot):
		return ResourceLoader.load(SAVE_PATH_FORMAT % slot, "", ResourceLoader.CACHE_MODE_IGNORE)
	else:
		return SaveGame.new()

func save(slot: int = 0) -> void:
	var err := ResourceSaver.save(self, SAVE_PATH_FORMAT % slot)
	if err != OK: push_error("Error saving ", SAVE_PATH_FORMAT % slot, " for writing : ", error_string(err))
