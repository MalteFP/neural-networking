@abstract
class_name World extends Node

const PARENT_COUNT = 10
const RANDOM_COUNT = 5

var MAX_ROUND_LENGHT: float = 60
var LAYER_SIZE: Array[int] = []
var STRENGTH = 0.5
var RATE = 0.2
var AMOUNT_OF_PLAYERS = 100
var SAVE_PATH: String
var START_BRAIN: Array
var use_start_brain: bool = false

var record_score: float = -INF
var best_found_brain: Neural_Network
var best_found_score: float

var round_over = true
var time_ran := 0.0

var rng: RandomNumberGenerator
var players: Array[Player] = []

var generations := 0
var generation_label: Label

@abstract func reset_world_variables() -> void

@abstract func set_start_brain() -> void

@abstract func spawn_players(amount: int) -> Array[Player]

@abstract func set_variables() -> void

@abstract func _world_physics(delta: float) -> void
func _ready() -> void:
	var canvas = CanvasLayer.new()
	var containor = VFlowContainer.new()
	add_child(canvas)
	canvas.add_child(containor)
	
	generation_label = Label.new()
	generation_label.text = "Generation: 0"
	containor.add_child(generation_label)
	
	var save_button = Button.new()
	save_button.text = "Save Current Best"
	save_button.pressed.connect(override_best)
	containor.add_child(save_button)
	
	set_variables()
	var reset_button = Button.new()
	reset_button.text = "Start"
	
	rng = RandomNumberGenerator.new()
	players = spawn_players(AMOUNT_OF_PLAYERS)
	
	var start_brain
	set_start_brain()
	if SAVE_PATH:
		var data = Neural_Network.load_brain(SAVE_PATH)
		if data:
			record_score = data["score"]
			if use_start_brain:
				start_brain = Neural_Network.new([0])
				start_brain.write_brain(data)
	var start_parents: Array = []
	if start_brain:
		start_parents.append(start_brain)
	reset_button.pressed.connect(reset.bind(start_parents))
	
	containor.add_child(reset_button)


func override_best():
	best_found_brain.save_brain(SAVE_PATH, best_found_score)

func end_round():
	if round_over:
		return
	round_over = true
	print("Round Over")
	
	var total := 0.0
	for p in players:
		if not p.dead:
			p.stop()
		total += p.score
	
	players.sort_custom(func(a, b): return a.score > b.score)
	
	var parents: Array = []
	for i in mini(PARENT_COUNT, players.size()):
		parents.append(players[i].brain)
	
	var best_score: float = players[0].score
	if SAVE_PATH and best_score > record_score:
		record_score = best_score
		parents[0].save_brain("res://Games/backups/" + str(players[0].get_script().get_global_name()) + ".save", best_score)
	best_found_score = best_score
	print("Best: ", best_score, "  Average: ", total / players.size(), "  Record: ", record_score)
	reset(parents)
	
	
func reset(parents: Array = []) -> void:
	generations += 1
	generation_label.text = "Generations: " + str(generations)
	
	time_ran = 0.0
	rng.seed = 90
	reset_world_variables()
	prepare_players()
	round_over = false
	if not parents.is_empty():
		best_found_brain = parents[0]
	else:
		best_found_brain = null
	for i in players.size():
		var new_brain: Neural_Network = null
		
		if not parents.is_empty():
			if i < parents.size():
				new_brain = parents[i].copy()
			elif i < players.size() - RANDOM_COUNT:
				new_brain = parents.pick_random().copy()
				new_brain.mutate(RATE,STRENGTH)
		players[i].reset(new_brain)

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
