class_name Interval_World extends World

const INTERVAL_SIZE := 20
var interval_position := 0.0
var direction: float
var scoring_poly: Polygon2D

var interval_node: Node2D

@onready var viewport_size: Vector2 = get_viewport().size

func set_variables() -> void:
	LAYER_SIZE = [4, 4, 1]
	STRENGTH = 0.5
	RATE = 0.2
	MAX_ROUND_LENGHT = 15
	AMOUNT_OF_PLAYERS = 50
	SAVE_PATH = "res://Games/Interval/interval_brain.save"
	
	interval_node = Node2D.new()
	interval_node.draw.connect(_draw_interval)
	add_child(interval_node)


func set_start_brain() -> void:
	use_start_brain = true
	START_BRAIN = [[4, 4, 1], [[-0.17286541063561, 0.7818011727862, -0.98690922675333, 1.12772158751056], [0.42311863902649]], [[[0.72232356935667, -1.22913900874105, -1.94421713319629, -0.4043490021311], [0.48289322986107, -0.2505661651342, 0.7657263911644, -1.43564766889369], [0.03508784714495, 0.70811764143804, -1.18146613111882, -0.17859926833727], [0.30236885724467, 1.45998254607068, -1.24040012621456, 0.20081321155597]], [[0.82987493377363, -0.32380042488067, 1.25552575234376, 0.19424221681768]]]]

func _draw_interval() -> void:
	interval_node.draw_rect(Rect2(0, interval_position, viewport_size.x, INTERVAL_SIZE), Color.LIGHT_GREEN)
	pass

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player] = []
	for p in range(amount):
		var player = Interval_Player.new()
		add_child(player)
		ps.append(player)
	return ps


func _world_physics(delta: float) -> void:
	var alive = false
	for p in players:
		if not p.dead:
			alive = true
			break
	if not alive:
		end_round()
		return
	_move_interval(delta)
	interval_node.queue_redraw()

func _move_interval(delta: float) -> void:
	direction += rng.randf_range(-1.0, 1.0)
	direction = clamp(direction, -1, 1)
	var movement = sign(direction) * rng.randf() * 200 * delta
	interval_position += movement
	interval_position = clamp(interval_position, INTERVAL_SIZE, viewport_size.y)


func reset_world_variables() -> void:
	interval_position = viewport_size.y / 2.0
	time_ran = 0
	direction = rng.randf_range(-1, 1)
