class_name Driving_Player extends Player

const MAX_ENGINE := 1500.0
const MAX_BRAKE := 30.0
const MAX_STEER := 0.5
const STALL_TIME := 3.0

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

var still_time := 0.0


func _setup() -> void:
	pass

func _variable_reset() -> void:
	goal_index = 0
	goal = world.goals[goal_index]

func stop() -> void:
	dead = true
	car.hide()

func _player_physics(delta: float) -> void:
	if brain == null or world.round_over:
		return
	still_time += delta
	if car.linear_velocity.length() > 0.1:
		still_time = 0.0
	
	if still_time > STALL_TIME:
		stop()
	
	var to_goal := goal - car.global_position
	to_goal.y = 0
	
	if to_goal.length() < 10:
		score += 100
		goal_index += 1
		if goal_index == world.goals.size():
			world.generate_next_goal()
		goal = world.goals[goal_index]
	else:
		score += car.linear_velocity.dot(to_goal.normalized()) * delta
	score += car.linear_velocity.length() * delta * 0.5
	actions(brain.forward(data_collector()), delta)

func actions(data: Array[float], delta) -> void:
	var throttle := clampf(data[0], -0.5, 1.0)
	var steer := clampf(data[1], -1.0, 1.0) * MAX_STEER
	var braking := data[2] > 0.5
	
	for wheel in wheels["front"]:
		wheel.engine_force = 0.0 if braking else throttle * MAX_ENGINE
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
	data.append(local_velocity.z / 20.0)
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


func _on_vehicle_body_3d_body_entered(body: Node) -> void:
	score -= 100
