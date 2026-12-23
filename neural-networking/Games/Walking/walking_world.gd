class_name Walking_World extends World

const WALKING_PLAYER_SCENE = preload("res://Games/Walking/walking_player.tscn")

func reset_world_variables() -> void:
	pass

func set_start_brain() -> void:
	use_start_brain = false

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player]
	for i in range(amount):
		ps.append(WALKING_PLAYER_SCENE.instantiate())
		add_child(ps.back())
	return ps

func set_variables() -> void:
	AMOUNT_OF_PLAYERS = 1
	LAYER_SIZE = [15, 10, 4]

func _world_physics(delta: float) -> void:
	pass


func prepare_players() -> void:
	for p in players:
		p.queue_free()
	players = spawn_players(AMOUNT_OF_PLAYERS)
