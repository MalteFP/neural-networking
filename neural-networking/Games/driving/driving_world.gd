class_name Driving_World extends World

const DRIVING_PLAYER_SCENE = preload("res://Games/driving/driving_player.tscn")
const MAP := Rect2(-100, -100, 200, 200)

var goals: Array[Vector3] = []
var marker: MeshInstance3D

func generate_next_goal() -> void:
	goals.append(Vector3(
		rng.randf_range(MAP.position.x, MAP.position.x + MAP.size.x),
		0,
		rng.randf_range(MAP.position.y, MAP.position.y + MAP.size.y),
	))

func reset_world_variables() -> void:
	goals.clear()
	generate_next_goal()

func set_start_brain() -> void:
	use_start_brain = false

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player] = []
	for i in range(amount):
		ps.append(DRIVING_PLAYER_SCENE.instantiate())
		ps.back().get_node("VehicleBody3D").position.y = 0.3
		add_child(ps.back())
	return ps

func set_variables() -> void:
	SAVE_PATH = "res://Games/Driving/walking_brain.save"
	AMOUNT_OF_PLAYERS = 500
	MAX_ROUND_LENGHT = 60
	LAYER_SIZE = [25, 25, 10, 3]
	RATE = 0.1
	STRENGTH = 0.05
	
	var mesh := CylinderMesh.new()
	mesh.top_radius = 10
	mesh.bottom_radius = 10
	mesh.height = 6
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(Color.YELLOW, 0.3)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat

	marker = MeshInstance3D.new()
	marker.mesh = mesh
	add_child(marker)




func _world_physics(delta: float) -> void:
	marker.position = goals.back()

func prepare_players() -> void:
	for p in players:
		remove_child(p)
		p.queue_free()
	players = spawn_players(AMOUNT_OF_PLAYERS)
