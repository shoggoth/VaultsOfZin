class_name BackgroundLoader extends Node

var _loads := {}

func _process(delta: float) -> void:
	for path in _loads.keys() as Array[String]:
		var progress: float
		match ResourceLoader.load_threaded_get_status(path, [progress]):
			ResourceLoader.ThreadLoadStatus.THREAD_LOAD_INVALID_RESOURCE:
				push_error("Resource ", path, " is invalid.")
				_loads.erase(path)
			ResourceLoader.ThreadLoadStatus.THREAD_LOAD_IN_PROGRESS:
				_loads[path].progress = progress
				_loads[path].time += delta
				# TODO Hook into loading screen
				# print("Resource ", path, " is loading. ", progress, "% complete")
			ResourceLoader.ThreadLoadStatus.THREAD_LOAD_FAILED:
				push_error("Resource ", path, " load error.")
				_loads.erase(path)
			ResourceLoader.ThreadLoadStatus.THREAD_LOAD_LOADED:
				var res := ResourceLoader.load_threaded_get(path) as PackedScene
				var cmp := _loads[path].completion as Callable
				if cmp.is_valid(): cmp.call(res)
				_loads.erase(path)

func load(path: String, completion: Callable = Callable(), res_type := "PackedScene") -> bool:
	if _loads.has(path):
		push_warning(path, " already loading with progress ", _loads[path].progress, ". (dupe discarded)")
		return false
	if ResourceLoader.load_threaded_request(path, res_type):
		push_error("Resource ", path, " not found.")
		return false
	_loads[path] = {
		completion = completion,
		res_type = res_type,
		progress = 0.0,
		time = 0.0
	}
	return true
