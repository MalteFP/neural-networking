class_name Track_Driving_World extends World

const DRIVING_PLAYER_SCENE = preload("res://Games/driving/driving_player.tscn")

const CAMERA_DISTANCE := 35.0
const CAMERA_HEIGHT := 25.0
var camera_yaw := 0.0
const CAMERA_SMOOTHING := 2.0
const LEADER_MARGIN := 10.0
const MAX_SCORE_GAP := 500.0

var goals: Array[Vector3] = []
var marker: MeshInstance3D
var track: Track_Generator

var best_score := 0.0

func reset_world_variables() -> void:
	rng.seed = 90 + generations / 10
	track.build(rng, 30)
	goals = track.goals
	best_score = 0

func set_start_brain() -> void:
	use_start_brain = true

func spawn_players(amount: int) -> Array[Player]:
	var ps: Array[Player] = []
	for i in range(amount):
		ps.append(DRIVING_PLAYER_SCENE.instantiate())
		ps.back().get_node("VehicleBody3D").position = Vector3(0, Track_Generator.START_HEIGHT + 0.3, 5)
		add_child(ps.back())
	return ps

func set_variables() -> void:
	SAVE_PATH = "res://Games/driving/driving_brain.save"
	AMOUNT_OF_PLAYERS = 100
	MAX_ROUND_LENGHT = 600
	LAYER_SIZE = [25, 25, 10, 3]
	RATE = 0.1
	STRENGTH = 0.05
	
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

	track = Track_Generator.new()
	add_child(track)


func _world_physics(delta: float) -> void:
	follow_leader(delta)

func prepare_players() -> void:
	for p in players:
		remove_child(p)
		p.queue_free()
	players = spawn_players(AMOUNT_OF_PLAYERS)

var camera_focus := Vector3(0, Track_Generator.START_HEIGHT, 0)
var leader: Player = null

func follow_leader(delta: float) -> void:
	if not is_instance_valid(leader) or leader.dead:
		leader = null
	
	for p in players:
		if not p.dead and (leader == null or p.score > best_score + LEADER_MARGIN):
			leader = p
			best_score = p.score
	if leader == null:
		end_round()
		return
	for p in players:
		if not p.dead and best_score - p.score > MAX_SCORE_GAP:
			p.stop()
	marker.position = leader.goal
	var seconds := delta / Engine.time_scale
	var car_pos: Vector3 = leader.car.global_position

	var ahead: int = mini(leader.goal_index + 2, goals.size() - 1)
	var to_ahead: Vector3 = goals[ahead] - car_pos
	camera_yaw = lerp_angle(camera_yaw, atan2(to_ahead.x, to_ahead.z), 1.0 - exp(-1.5 * seconds))
	camera_focus = camera_focus.lerp(car_pos, 1.0 - exp(-4.0 * seconds))

	var forward := Vector3(sin(camera_yaw), 0, cos(camera_yaw))
	var camera := get_viewport().get_camera_3d()
	camera.global_position = camera_focus - forward * CAMERA_DISTANCE + Vector3.UP * CAMERA_HEIGHT
	camera.look_at(camera_focus + forward * 15.0)
