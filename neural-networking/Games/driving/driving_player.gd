class_name Driving_Player extends Player

const MAX_ENGINE := 1000.0
const MAX_SPEED := 20.0
const MAX_BRAKE := 30.0
const MAX_STEER := 0.5
const STALL_TIME := 3.0
const NO_PROGRESS_TIME := 6.0
const PROGRESS_STEP := 10.0
const GOAL_RADIUS := 8.0
const THINK_EVERY := 4

@onready var car: VehicleBody3D = $VehicleBody3D
@onready var rays: Array[RayCast3D] = [
	$"VehicleBody3D/front-ray", $"VehicleBody3D/back-ray",
	$"VehicleBody3D/left-ray", $"VehicleBody3D/right-ray",
	$"VehicleBody3D/front-left-ray", $"VehicleBody3D/front-right-ray",
	$"VehicleBody3D/back-left-ray", $"VehicleBody3D/back-right-ray",
	$"VehicleBody3D/up-ray", $"VehicleBody3D/down-ray"
]

@onready var wheels: Dictionary[String, Array] = {
	"all": [$"VehicleBody3D/front-right", $"VehicleBody3D/front-left", $"VehicleBody3D/back-right", $"VehicleBody3D/back-left"],
	"front": [$"VehicleBody3D/front-right", $"VehicleBody3D/front-left"],
	"back": [$"VehicleBody3D/back-right", $"VehicleBody3D/back-left"],
	"right": [$"VehicleBody3D/front-right", $"VehicleBody3D/back-right"],
	"left": [$"VehicleBody3D/front-left", $"VehicleBody3D/back-left"]
}

var goal: Vector3
var goal_index := 0
var last_goal_y := Track_Generator.START_HEIGHT

var still_time := 0.0
var no_progress_time := 0.0
var best_distance := INF
var progress_mark = INF
var tick := 0
var action: Array[float] = [0.0, 0.0, 0.0]


func _setup() -> void:
	car.can_sleep = false
	for wheel in wheels["all"]:
		wheel.suspension_stiffness = 40.0
	
	rays[0].target_position = Vector3(0, 0, 25)
	rays[4].target_position = Vector3(8, 0, 18)
	rays[5].target_position = Vector3(-8, 0, 18) 
	for i in [0, 4, 5]:
		rays[i].position.y = 0.8

func _variable_reset() -> void:
	dead = false
	still_time = 0.0
	no_progress_time = 0.0
	best_distance = INF
	tick = 0
	goal_index = 0
	goal = world.goals[goal_index]
	last_goal_y = Track_Generator.START_HEIGHT

func stop() -> void:
	dead = true
	car.hide()
	car.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)

func _player_physics(delta: float) -> void:
	if brain == null or world.round_over or dead:
		return
	
	if car.global_position.y < minf(last_goal_y, goal.y) - 4.0:
		stop()
		return
	
	still_time += delta
	if car.linear_velocity.length() > 0.5:
		still_time = 0.0
	
	
	
	var to_goal := goal - car.global_position
	to_goal.y = 0
	var distance := to_goal.length()
	
	if distance < GOAL_RADIUS and absf(goal.y - car.global_position.y) < 4.0:
		score += 100
		goal_index += 1
		if goal_index == world.goals.size():
			#world.generate_next_goal()
			score += (world.MAX_ROUND_LENGHT - world.time_ran) * 10
			stop()
			return
		last_goal_y = goal.y
		goal = world.goals[goal_index]
		best_distance = INF
		progress_mark = INF
		no_progress_time = 0.0
	else:
		if best_distance == INF:
			best_distance = distance
			progress_mark = distance
		if distance < best_distance:
			score += best_distance - distance
			best_distance = distance
		no_progress_time += delta
		if distance < progress_mark - PROGRESS_STEP:
			progress_mark = distance
			no_progress_time = 0.0
	
	if still_time > STALL_TIME or no_progress_time > NO_PROGRESS_TIME:
		stop()
		return
	
	if tick % THINK_EVERY == 0:
		action = brain.forward(data_collector())
	tick += 1
	actions(action, delta)
	

func actions(data: Array[float], delta) -> void:
	var throttle := clampf(data[0], -0.5, 1.0)
	var steer := clampf(data[1], -1.0, 1.0) * MAX_STEER
	var braking := data[2] > 0.5
	
	var forwad_speed := car.linear_velocity.dot(car.global_basis.z)
	var too_fast := absf(forwad_speed) > MAX_SPEED and signf(throttle) == signf(forwad_speed)
	
	for wheel in wheels["front"]:
		wheel.engine_force = 0.0 if braking or too_fast else throttle * MAX_ENGINE
		wheel.steering = move_toward(wheel.steering, steer, 2.0 * delta)
	
	for wheel in wheels["all"]:
		wheel.brake = MAX_BRAKE if braking else 0.0

func data_collector() -> Array[float]:
	var data: Array[float] = []
	for ray in rays:
		var closeness := 0.0
		if ray.is_colliding():
			var distance := ray.global_position.distance_to(ray.get_collision_point())
			closeness = 1.0 - (distance / ray.target_position.length())
		data.append(closeness)
	
	for wheel in wheels["all"]:
		data.append(float(wheel.is_in_contact()))
	
	var local_velocity := car.global_basis.inverse() * car.linear_velocity
	data.append(local_velocity.z / MAX_SPEED)
	data.append(local_velocity.x / 10.0)
	data.append(car.angular_velocity.y / 3.0)
	data.append($"VehicleBody3D/front-left".steering / MAX_STEER)
	data.append(car.global_basis.y.y)
	data.append(car.global_basis.z.y)
	data.append(car.global_basis.x.y)
	data.append(local_velocity.y / 10.0)
	
	var local_goal := car.global_basis.inverse() * (goal - car.global_position)
	var goal_direction := Vector2(local_goal.x, local_goal.z).normalized()
	data.append(goal_direction.x)
	data.append(goal_direction.y)
	data.append(local_goal.length() / 100.0)
	
	for i in data.size():
		data[i] = clampf(data[i], -1.0, 1.0)
	return data


func _on_vehicle_body_3d_body_entered(_body: Node) -> void:
	score -= 25
