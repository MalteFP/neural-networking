class_name Walking_World extends World

const WALKING_PLAYER_SCENE = preload("res://Games/Walking/walking_player.tscn")
var cam: Camera2D

func reset_world_variables() -> void:
	pass

func set_start_brain() -> void:
	use_start_brain = false

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player]
	for i in range(amount):
		ps.append(WALKING_PLAYER_SCENE.instantiate())
		ps.back().global_position.y = -60
		add_child(ps.back())
	return ps

func set_variables() -> void:
	SAVE_PATH = "user://walking_brain.save"
	AMOUNT_OF_PLAYERS = 100
	MAX_ROUND_LENGHT = 15
	LAYER_SIZE = [17, 25, 10, 7]
	RATE = 0.1
	STRENGTH = 0.05
	cam = Camera2D.new()
	cam.position_smoothing_enabled = true
	add_child(cam)

func _world_physics(delta: float) -> void:
	var alive = false
	for p in players:
		if not p.dead:
			if players.find(p) == 0:
				continue
			alive = true
			break
	if not alive:
		end_round()
		return
	var best_player: Player = players[0]
	for p in players:
		if p.score > best_player.score:
			best_player = p
	cam.position.x = best_player.get_node("Body/Torso").position.x

func prepare_players() -> void:
	for p in players:
		remove_child(p)
		p.queue_free()
	players = spawn_players(AMOUNT_OF_PLAYERS)
