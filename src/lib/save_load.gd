class_name SaveGame extends Resource

const SAVE_PATH_FORMAT = "user://SaveGame-%d.tres"

var db: Dictionary:
	get: return Game.UTILS.db(self)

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
