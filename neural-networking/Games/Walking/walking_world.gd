class_name Walking_World extends World

const WALKING_PLAYER_SCENE = preload("res://Games/Walking/walking_player.tscn")
var cam: Camera2D

func reset_world_variables() -> void:
	pass

func set_start_brain() -> void:
	use_start_brain = true

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player]
	for i in range(amount):
		ps.append(WALKING_PLAYER_SCENE.instantiate())
		ps.back().global_position.y = -60
		add_child(ps.back())
	return ps

func set_variables() -> void:
	SAVE_PATH = "res://Games/Walking/walking_brain.save"
	AMOUNT_OF_PLAYERS = 100
	MAX_ROUND_LENGHT = 60
	LAYER_SIZE = [23, 25, 10, 7]
	RATE = 0.1
	STRENGTH = 0.05
	cam = Camera2D.new()
	cam.position_smoothing_enabled = true
	add_child(cam)
	cam.zoom = Vector2(2, 2)
	add_ground()

func _world_physics(_delta: float) -> void:
	var leader: Player = null
	var leader_x := -INF
	for p in players:
		var x: float = p.get_node("Body/Torso").position.x
		if not p.dead and x > leader_x:
			leader = p
			leader_x = x
	if leader == null:
		end_round()
		return

	for p in players:
		var body: Node2D = p.get_node("Body")
		body.modulate.a = 1.0 if p == leader else (0.1 if p.dead else 0.35)
		body.z_index = 10 if p == leader else 0
	cam.position.x = leader_x

func prepare_players() -> void:
	for p in players:
		remove_child(p)
		p.queue_free()
	players = spawn_players(AMOUNT_OF_PLAYERS)

func add_ground() -> void:
	var ground := Polygon2D.new()
	ground.polygon = PackedVector2Array([Vector2(-2000, 0), Vector2(20000, 0), Vector2(20000, 600), Vector2(-2000, 600)])
	ground.color = Color(0.25, 0.45, 0.25)
	ground.z_index = -10
	add_child(ground)

	for i in range(-5, 101):
		var label := Label.new()
		label.text = str(i)
		label.position = Vector2(i * 100 + 3, 5)
		label.z_index = -9
		add_child(label)

		var mark := ColorRect.new()
		mark.position = Vector2(i * 100, 0)
		mark.size = Vector2(2, 20)
		mark.z_index = -9
		add_child(mark)
