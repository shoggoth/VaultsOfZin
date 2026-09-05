class_name FSM extends RefCounted

# A lightweight finite state machine for general use where nodes are not required.
# Don't forget to call the update as and when required.
# TODO: Consider expanding the use of StringName in here.

signal state_entered(fsm: FSM)
signal state_exited(fsm: FSM)

static var nop_state = {
	enter = func(_from: String, _params: Dictionary) -> bool: return true,
	tick = Callable(),
	exit = func(_to: String) -> bool: return true
}

var states: Dictionary[String, Dictionary]
var state_name: String
var state: Dictionary:
	get: return states[state_name] if state_name else {}

func _init(s: Dictionary[String, Dictionary] = {}) -> void: set_states(s)

func set_states(s: Dictionary[String, Dictionary] = {}) -> void:
	states = s
	if states.size(): enter_state(states.keys()[0])

func enter_state(name: String, params: Dictionary = {}) -> bool:
	if state && &"exit" in state:
		if !state.exit.call(name): return false
		else: state_exited.emit(self)
	var new_state: Dictionary = states.get(name, {}) as Dictionary
	if !new_state: return false
	if &"enter" in new_state: if !new_state.enter.call(state_name, params): return false
	state_name = name
	state_entered.emit(self)
	return true

func update(delta: float) -> void:
	var s = state
	if s && &"tick" in s && s.tick: s.tick.call(delta)
