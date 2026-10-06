class_name State extends Node

signal state_entered(state: State)
signal state_exited(state: State)

@export var valid_transitions: Array[String] = ["*"]			# ["*"] => any || [] => none || check array content

var sm: StateMachine = null

func change_state_deferred(state_name: String, params := {}) -> void:
	# In case state change is called from somewhere like the entry, defer it
	(func() -> void: sm.enter_state_named(state_name, params)).call_deferred()

func enter_from(_from: State, _params: Dictionary) -> bool:
	state_entered.emit(self)
	return true

func exit_to(_to: State) -> bool:
	state_exited.emit(self)
	return true

func is_enabled() -> bool: return true
