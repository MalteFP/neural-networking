class_name Walking_Player extends Player

const MAX_TORQUE = 20000
const FLOOR_Y = 0.0

const STIFFNESS = 50000
const DAMPING = 1000

const STALL_LIMIT := 3.0
var best_x := 0.0
var stall_time := 0.0

const LIMITS := {
	"LeftLeg": Vector2(-1.2, 0.8),
	"RightLeg": Vector2(-1.2, 0.8),
	"LeftKne": Vector2(0.0, 2.4),
	"RightKne": Vector2(0.0, 2.4),
	"Head": Vector2(-0.6, 0.6),
	"LeftArm": Vector2(-2.1, 2.1),
	"RightArm": Vector2(-2.1, 2.1),
}

const MAX_TORQUES := {
	"LeftLeg": 40000.0, "RightLeg": 40000.0,
	"LeftKne": 40000.0, "RightKne": 40000.0,
	"LeftArm": 4000.0, "RightArm": 4000.0,
	"Head": 3000.0,
}

@onready var torso: RigidBody2D = $Body/Torso
@onready var left_foot: RigidBody2D = $Body/LeftLegBottom
@onready var right_foot: RigidBody2D = $Body/RightLegBottom
@onready var joints: Array[PinJoint2D] = [
	$Joints/LeftLeg,
	$Joints/RightLeg,
	$Joints/LeftKne,
	$Joints/RightKne,
	$Joints/LeftArm,
	$Joints/RightArm,
	$Joints/Head
]

var start_differences := {}

var added_score := 0.0

func _setup() -> void:
	for joint in $Joints.get_children():
		start_differences[joint] = rotation_difference(joint)
	add_visuals()
func rotation_difference(joint: PinJoint2D) -> float:
	var parent: RigidBody2D = joint.get_node(joint.node_a)
	var child: RigidBody2D = joint.get_node(joint.node_b)
	return child.global_rotation - parent.global_rotation

func joint_angle(joint: PinJoint2D) -> float:
	return angle_difference(start_differences[joint], rotation_difference(joint))

func joint_speed(joint: PinJoint2D) -> float:
	var parent: RigidBody2D = joint.get_node(joint.node_a)
	var child: RigidBody2D = joint.get_node(joint.node_b)
	return child.angular_velocity - parent.angular_velocity

func _variable_reset() -> void:
	dead = false

func stop() -> void:
	dead = true
	score += added_score

	
func _player_physics(delta: float) -> void:
	for j in $Joints.get_children():
		limit_joints(j)
	if dead or brain == null:
		return
	if $Body/Head.global_position.y > -65 or absf(torso.global_rotation) > 0.8:
		stop()
		return
	if torso.global_position.x > best_x + 5.0:
		best_x = torso.global_position.x
		stall_time = 0.0
	else:
		stall_time += delta
		if stall_time > STALL_LIMIT:
			stop()
			return

	var forward := clampf(torso.linear_velocity.x / 50.0, -1.0, 1.0)
	added_score += delta * (0.5 + forward)
	var actions: Array[float] = brain.forward(data_collector())
	for action in range(actions.size()):
		move_joint(joints[action], actions[action])

func limit_joints(joint: PinJoint2D) -> void:
	var angle = joint_angle(joint)
	var speed = joint_speed(joint)
	var limit: Vector2 = LIMITS[joint.name]
	var excess: float = 0
	if angle < limit.x:
		excess = angle - limit.x
	elif angle > limit.y:
		excess = angle - limit.y
	if excess == 0:
		return
	var torque = -excess * STIFFNESS - speed * DAMPING
	joint.get_node(joint.node_b).apply_torque(torque)
	joint.get_node(joint.node_a).apply_torque(-torque)
	
func move_joint(joint: PinJoint2D, action: float) -> void:
	action = clampf(action, -1.0, 1.0)
	var limit: Vector2 = LIMITS[joint.name]
	var target := action * limit.y if action >= 0.0 else -action * limit.x
	var max_torque: float = MAX_TORQUES[joint.name]
	var torque := (target - joint_angle(joint)) * max_torque * 1.5 - joint_speed(joint) * max_torque * 0.03
	torque = clampf(torque, -max_torque, max_torque)
	joint.get_node(joint.node_b).apply_torque(torque)
	joint.get_node(joint.node_a).apply_torque(-torque)


func data_collector() -> Array[float]:
	var data: Array[float] = [
		(FLOOR_Y - torso.global_position.y) / 100.0,
		torso.global_rotation / PI,
		torso.angular_velocity / 10.0,
		torso.linear_velocity.x / 200.0,
		torso.linear_velocity.y / 200.0,
	]
	for joint in joints:
		data.append(joint_angle(joint) / 2.5)
	for joint in joints:
		data.append(joint_speed(joint) / 10.0)
	data.append(float(not left_foot.get_colliding_bodies().is_empty()))
	data.append(float(not right_foot.get_colliding_bodies().is_empty()))
	data.append(sin(world.time_ran * 6))
	data.append(cos(world.time_ran * 6))
	for i in data.size():
		data[i] = clampf(data[i], -1.0, 1.0)
	return data
func add_visuals() -> void:
	var color := Color.from_hsv(randf(), 0.65, 0.95)
	for part in $Body.get_children():
		var outline := shape_outline(part.get_node("CollisionShape2D").shape)
		var fill := color
		if part.name.begins_with("Left"):
			fill = color.darkened(0.35)
			part.z_index = -1
		elif part.name.begins_with("Right"):
			part.z_index = 1

		var poly := Polygon2D.new()
		poly.polygon = outline
		poly.color = fill
		part.add_child(poly)

		var line := Line2D.new()
		line.points = outline
		line.closed = true
		line.width = 1.5
		line.default_color = fill.darkened(0.5)
		part.add_child(line)

	var eye := Polygon2D.new()
	eye.polygon = PackedVector2Array([Vector2(3, -4), Vector2(7, -4), Vector2(7, 0), Vector2(3, 0)])
	eye.color = Color.BLACK
	$Body/Head.add_child(eye)

func shape_outline(shape: Shape2D) -> PackedVector2Array:
	var points := PackedVector2Array()
	if shape is CircleShape2D:
		for i in 32:
			points.append(Vector2.from_angle(TAU * i / 32) * shape.radius)
	elif shape is CapsuleShape2D:
		var offset := Vector2(0, shape.height / 2.0 - shape.radius)
		for i in 17:
			points.append(Vector2.from_angle(PI + PI * i / 16) * shape.radius - offset)
		for i in 17:
			points.append(Vector2.from_angle(PI * i / 16) * shape.radius + offset)
	return points
