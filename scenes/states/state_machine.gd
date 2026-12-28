extends Node
class_name StateMachine

var states := {}
var current_state : State

@export var initial_state: State

func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.transitioned.connect(on_child_transition)
			
	if initial_state:
		current_state = initial_state
		current_state._enter(null)


func _process(delta: float) -> void:
	if current_state:
		current_state._update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state._physics_update(delta)
		
func change_state(new_state_name: String, params):
	on_child_transition(current_state, new_state_name, params)
	
func get_current_state() -> String:
	return current_state.name.to_lower()

func on_child_transition(state: State, new_state_name : String, params):
	if state != current_state:
		return
	var new_state : State = states.get(new_state_name.to_lower())
	if !new_state:
		return
		
	if current_state:
		current_state._exit()
		
	new_state._enter(params)
	
	current_state = new_state
