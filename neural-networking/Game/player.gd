@abstract
class_name Player extends Node2D

var brain: Neural_Network
var world: World
var score: float = 0.0

func _ready() -> void:
	world = get_parent()
	_setup()

@abstract func _setup() -> void

func reset(best_brain) -> void:
	if not best_brain is Neural_Network:
		brain = Neural_Network.new(world.LAYER_SIZE)
	else:
		brain = best_brain
	score = 0.0
	_variable_reset()

@abstract func _variable_reset() -> void
