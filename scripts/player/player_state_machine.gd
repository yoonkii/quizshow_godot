extends Node
class_name PlayerStateMachine
## Manages player state transitions with validation.

enum State {
	IDLE,
	WALKING,
	SEATED,
	ANSWERING,
	LAUNCHED,
	RAGDOLL,
	ELIMINATED,
}

var current_state: State = State.IDLE
var previous_state: State = State.IDLE
var owner_player: CharacterBody3D = null

signal state_changed(old_state: State, new_state: State)

# Valid transitions map
var _valid_transitions: Dictionary = {
	State.IDLE: [State.WALKING, State.SEATED, State.ELIMINATED],
	State.WALKING: [State.IDLE, State.SEATED, State.LAUNCHED, State.ELIMINATED],
	State.SEATED: [State.ANSWERING, State.LAUNCHED, State.IDLE, State.ELIMINATED],
	State.ANSWERING: [State.SEATED, State.LAUNCHED, State.IDLE, State.ELIMINATED],
	State.LAUNCHED: [State.RAGDOLL, State.ELIMINATED],
	State.RAGDOLL: [State.IDLE, State.ELIMINATED],
	State.ELIMINATED: [],  # Terminal state
}


func transition_to(new_state: State) -> bool:
	if new_state == current_state:
		return false

	var valid: Array = _valid_transitions.get(current_state, [])
	if new_state not in valid:
		push_warning("Invalid state transition: %s -> %s" % [
			State.keys()[current_state], State.keys()[new_state]
		])
		return false

	previous_state = current_state
	current_state = new_state
	state_changed.emit(previous_state, current_state)
	return true


func is_state(state: State) -> bool:
	return current_state == state


func can_move() -> bool:
	return current_state in [State.IDLE, State.WALKING]


func can_interact() -> bool:
	return current_state in [State.IDLE, State.WALKING]


func is_alive() -> bool:
	return current_state != State.ELIMINATED
