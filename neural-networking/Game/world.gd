extends Node2D
class_name World

const ROUND_LENGTH = 15
const layer_sizes: Array[int] = [4, 4, 1]

const strength = 0.5
const rate = 0.2

var time_ran = 0
const INTERVAL_SIZE := 20
var interval_position := 0.0
var direction: float
var scoring_poly: Polygon2D
@onready var viewport_size: Vector2 = get_viewport().size
var players: Array[Player] = []
var rng: RandomNumberGenerator
var round_over = true

func _ready() -> void:
	var reset_button = Button.new()
	reset_button.text = "reset"
	var start_brain = Neural_Network.new([0])
	start_brain.clone_brain_by_print(
		[4, 4, 1], [[-0.3066401148076, 0.04410770935228, -0.81896883621813, 0.90889478192757], [0.72358337994693]], [[[0.82931310008273, -0.97755864088295, -1.40315596774431, -0.09217080917478], [0.58968299719031, -0.63617803978658, 1.30666184230313, -0.57617500850297], [-0.03487271472899, 0.33208965183088, -0.96618023433382, -0.74549280137772], [0.76796462769664, -0.34807446481279, 0.03854827865706, 0.70773801852394]], [[0.7500109343056, -0.75505682089019, 0.66297294859085, -0.58651111311461]]]
)
	reset_button.pressed.connect(reset.bind(start_brain))
	add_child(reset_button)
	rng = RandomNumberGenerator.new()
	_spawn_players(100)

func _draw() -> void:
	draw_rect(Rect2(0, interval_position, viewport_size.x, INTERVAL_SIZE), Color.LIGHT_GREEN)

func _spawn_players(amount: int) -> void:
	for p in range(amount):
		var player = Player.new()
		add_child(player)
		players.append(player)

func _physics_process(delta: float) -> void:
	if not players:
		return
	if round_over:
		return
	time_ran += delta
	if time_ran >= ROUND_LENGTH:
		end_round()
	var alive = false
	for p in players:
		if not p.dead:
			alive = true
			break
	if not alive:
		end_round()
		return


	_move_interval(delta)
	queue_redraw()

func _move_interval(delta: float) -> void:
	direction += rng.randf_range(-1.0, 1.0)
	direction = clamp(direction, -1, 1)
	var movement = sign(direction) * rng.randf() * 200 * delta
	interval_position += movement
	interval_position = clamp(interval_position, INTERVAL_SIZE, viewport_size.y)


func end_round() -> void:
	if round_over:
		return
	round_over = true
	print("Round Over")
	var best_score = 0
	var best_brain: Neural_Network
	for p in players:
		p.fail()
		if p.score > best_score:
			best_score = p.score
			best_brain = p.brain
	print(best_score, ": Scored by: ")
	best_brain.print_brain()
	reset(best_brain)


func reset(best_brain = -1) -> void:
	rng.seed = 90
	interval_position = viewport_size.y / 2.0
	time_ran = 0
	direction = rng.randf_range(-1, 1)
	round_over = false
	if not best_brain is Neural_Network:
		for p in players:
			p.reset(best_brain)
	else:
		for p in players:
			var player_brain = best_brain.copy()
			player_brain.mutate(rate, strength)
			p.reset(player_brain)
		players[0].brain = best_brain.copy()
