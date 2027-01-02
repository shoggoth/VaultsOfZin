extends RefCounted

#region Database
const DEFAULT_DB_NAME = "db"

static func db(obj: Object, default: Dictionary = {}, db_name: String = DEFAULT_DB_NAME) -> Dictionary:
	if !obj.has_meta(db_name): obj.set_meta(db_name, default)
	return obj.get_meta(db_name) as Dictionary
#endregion

#region Logging
static func error(...msg: Array) -> void:
	push_error("> ", " ".join(msg.map(str)))

static func warning(...msg: Array) -> void:
	push_warning("> ", " ".join(msg.map(str)))
#endregion

func foo() -> void:
	print("Foo")
