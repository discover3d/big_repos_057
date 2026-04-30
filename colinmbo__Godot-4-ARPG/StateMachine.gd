class_name StateMachine
extends Node


@export var initial_state : NodePath
@onready var current_state = get_node(initial_state) as State


# Called when the node enters the scene tree for the first time.
func _ready():
	#await owner._ready()
	current_state.enter()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	current_state.update(delta)


func _physics_process(delta):
	current_state.physics_update(delta)


func transition_to(target_state_name):
	current_state.exit()
	current_state = get_node(target_state_name)
	current_state.enter()
