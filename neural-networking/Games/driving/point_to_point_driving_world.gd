class_name Point_Driving_World extends World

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
	rng.seed = 90 + generations
	goals.clear()
	generate_next_goal()

func set_start_brain() -> void:
	use_start_brain = true

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player] = []
	for i in range(amount):
		ps.append(DRIVING_PLAYER_SCENE.instantiate())
		ps.back().get_node("VehicleBody3D").position.y = 0.3
		add_child(ps.back())
	return ps

func set_variables() -> void:
	SAVE_PATH = "res://Games/driving/point_to_point_driving_brain.save"
	AMOUNT_OF_PLAYERS = 100
	MAX_ROUND_LENGHT = 60
	LAYER_SIZE = [25, 25, 10, 3]
	RATE = 0.1
	STRENGTH = 0.1
	Engine.time_scale = 4.0
	Engine.physics_ticks_per_second = 240
	Engine.max_physics_steps_per_frame = 32
	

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

	create_map_border()


func _world_physics(_delta: float) -> void:
	marker.position = goals.back()
	var alive = false
	for p in players:
		if not p.dead:
			alive = true
			break
	if not alive:
		end_round()
		return

func prepare_players() -> void:
	for p in players:
		remove_child(p)
		p.queue_free()
	players = spawn_players(AMOUNT_OF_PLAYERS)
	
	
func create_map_border() -> void:
	var border_thickness := 5
	var border_height := 10
	var border_color := Color.DIM_GRAY

	var border_material := StandardMaterial3D.new()
	border_material.albedo_color = border_color
	border_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var center := MAP.position + MAP.size / 2.0
	var half_size := MAP.size / 2.0

	for z_side in [-1.0, 1.0]:
		var edge_size := Vector3(MAP.size.x + border_thickness, border_height, border_thickness)
		var edge_position := Vector3(center.x, border_height / 2.0, center.y + z_side * half_size.y)
		_create_border_segment(edge_size, edge_position, border_material)

	for x_side in [-1.0, 1.0]:
		var edge_size := Vector3(border_thickness, border_height, MAP.size.y)
		var edge_position := Vector3(center.x + x_side * half_size.x, border_height / 2.0, center.y)
		_create_border_segment(edge_size, edge_position, border_material)


func _create_border_segment(size: Vector3, segment_position: Vector3, material: StandardMaterial3D) -> void:
	var body := StaticBody3D.new()
	body.position = segment_position
	body.collision_layer = 1
	body.collision_mask = 1

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	mesh_instance.mesh = mesh
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	add_child(body)
