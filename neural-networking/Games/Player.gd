@abstract
class_name Player extends Node2D

var brain: Neural_Network
var world: World
var score: float = 0.0
var dead: float = true


@abstract func _setup() -> void

@abstract func _variable_reset() -> void

@abstract func stop() -> void

@abstract func _player_physics(delta: float) -> void

func _ready() -> void:
	world = get_parent()
	_setup()

func reset(best_brain) -> void:
	if not best_brain is Neural_Network:
		brain = Neural_Network.new(world.LAYER_SIZE)
	else:
		brain = best_brain
	score = 0.0
	_variable_reset()

func _physics_process(delta: float) -> void:
	if world.round_over:
		stop()
	_player_physics(delta)
