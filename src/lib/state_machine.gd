class_name StateMachine extends Node

signal state_changed(from: State, to: State)

@export var current_state: State = null
@export var connect_child_entry := true
@export var debug := false

var parent: Node

func _ready() -> void:
	parent = get_parent()
	if connect_child_entry: connect("child_entered_tree", _on_child_entered_tree)
	for child in get_children(): _on_child_entered_tree(child)

func get_state(named: String) -> State:
	return get_node(named) as State

func enter_state(state: State, params := {}) -> bool:
	if !can_enter_state(state as State): return false
	if current_state:
		current_state.process_mode = Node.PROCESS_MODE_DISABLED
		if !current_state.exit_to(state): return false
	if state && state.enter_from(current_state, params):
		state_changed.emit(current_state, state)
		if debug: print_debug(current_state.name, " -> ", state.name)
		(func() -> void: state.process_mode = Node.PROCESS_MODE_INHERIT).call_deferred()
		current_state = state
		return true
	return false

func enter_state_named(state_name: String, params := {}) -> bool:
	var state := get_state(state_name)
	return false if !state else enter_state(state, params)

func can_enter_state(state: State) -> bool:
	return state.is_enabled() && (!current_state || current_state.valid_transitions.has("*") || current_state.valid_transitions.has(state.name))

func _on_child_entered_tree(child: Node) -> void:
	if child is State:
		child.sm = self
		if child == current_state:
			child.process_mode = Node.PROCESS_MODE_INHERIT
			child.enter_from(null, {})
			state_changed.emit.call_deferred(null, current_state)	# Deferring this in case one of the effected nodes is not ready yet (eg: animation)
		else:
			child.process_mode = Node.PROCESS_MODE_DISABLED
