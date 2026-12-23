@abstract
class_name World extends Node2D

var MAX_ROUND_LENGHT: float = 60
var LAYER_SIZE: Array[int] = []
var STRENGTH = 0.5
var RATE = 0.2
var AMOUNT_OF_PLAYERS = 100
var START_BRAIN: Array
var use_start_brain: bool = false

var round_over = true
var time_ran := 0.0

var rng: RandomNumberGenerator
var players: Array[Player] = []


@abstract func reset_world_variables() -> void

@abstract func set_start_brain() -> void

@abstract func spawn_players(amount: int) -> Array[Player]

@abstract func set_variables() -> void

@abstract func _world_physics(delta: float) -> void
func _ready() -> void:
	set_variables()
	var reset_button = Button.new()
	reset_button.text = "start"
	
	rng = RandomNumberGenerator.new()
	players = spawn_players(AMOUNT_OF_PLAYERS)
	
	var start_brain
	set_start_brain()
	if use_start_brain:
		start_brain = Neural_Network.new([0])
		start_brain.clone_brain_by_print(START_BRAIN)
		
		
	reset_button.pressed.connect(reset.bind(start_brain))
	add_child(reset_button)

func end_round():
	if round_over:
		return
	round_over = true
	print("Round Over")
	var best_score = 0
	var best_brain: Neural_Network
	for p in players:
		p.stop()
		if p.score >= best_score:
			best_score = p.score
			best_brain = p.brain
	print(best_score, ": Scored by: ")
	best_brain.print_brain()
	reset(best_brain)
	
	
func reset(best_brain = null) -> void:
	reset_world_variables()
	prepare_players()
	round_over = false
	if not best_brain is Neural_Network:
		for p in players:
			p.reset(best_brain)
	else:
		for p in players:
			var player_brain = best_brain.copy()
			player_brain.mutate(RATE, STRENGTH)
			p.reset(player_brain)
		players[0].brain = best_brain.copy()

func _physics_process(delta: float) -> void:
	if round_over or not players:
		return
	time_ran += delta
	if time_ran >= MAX_ROUND_LENGHT:
		end_round()
		return
	_world_physics(delta)

func prepare_players() -> void:
	pass
