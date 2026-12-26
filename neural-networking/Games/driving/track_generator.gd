class_name Track_Generator extends Node3D

const START_HEIGHT := 6.0
const MAX_HEIGHT := 16.0
const WIDTH := 14.0
const WALL_HEIGHT := 1.5
const STEP := 2.0
const GOAL_SPACING := 20.0
const MAX_HEADING := 1.3

var goals: Array[Vector3] = []

var _pos := Vector3.ZERO
var _heading := 0.0
var _since_goal := 0.0
var _road: Array[Vector3] = []
var _walls: Array[Vector3] = []

func build(rng: RandomNumberGenerator, pieces: int) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	
	goals.clear()
	_road.clear()
	_walls.clear()
	_pos = Vector3(0, START_HEIGHT, 0)
	_heading = 0.0
	_since_goal = 0.0
	
	_quad(_walls, _edge(-1), _edge(1), _edge(1) + Vector3.UP * WALL_HEIGHT, _edge(-1) + Vector3.UP * WALL_HEIGHT)
	_piece(30.0, 0.0, 0.0)
	
	for i in pieces:
		match rng.randi_range(0, 6):
			0:
				_piece(rng.randf_range(20, 40), 0.0, 0.0)
			1, 2, 3:
				var target := rng.randf_range(-MAX_HEADING, MAX_HEADING)
				_piece(rng.randf_range(30, 50), target - _heading, 0.0)
			4:
				var target_height := rng.randf_range(START_HEIGHT, MAX_HEIGHT)
				_piece(rng.randf_range(35, 50), 0.0, target_height - _pos.y)
			5:
				for b in 3:
					_piece(5.0, 0.0, 0.5)
					_piece(5.0, 0.0, -0.4)
			6:
				_jump(rng.randf_range(3.0, 6.0))
	
	_piece(30.0, 0.0, 0.0)
	goals.append(_pos)
	_add_body(_road, Color(0.25, 0.25, 0.28))
	_add_body(_walls, Color(0.8, 0.3, 0.2))




func _piece(length: float, turn: float, rise: float, ramp := false) -> void:
	var count := ceili(length / STEP)
	var step := length / count
	var start_y := _pos.y
	for i in count:
		var left := _edge(-1)
		var right := _edge(1)
		var t := float(i + 1) / count
		_heading += turn / count
		_pos += _forward() * step
		
		_pos.y = start_y + rise * (t * t if ramp else smoothstep(0.0, 1.0, t))
		var next_left := _edge(-1)
		var next_right := _edge(1)
		
		_quad(_road, left, right, next_right, next_left)
		var up := Vector3.UP * WALL_HEIGHT
		_quad(_walls, left, next_left, next_left + up, left + up)
		_quad(_walls, right, next_right, next_right + up, right + up)
		
		_since_goal += step
		if _since_goal >= GOAL_SPACING and not ramp:
			goals.append(_pos)
			_since_goal = 0.0


func _edge(side: int) -> Vector3:
	return _pos + Vector3(cos(_heading), 0, -sin(_heading)) * side * WIDTH / 2.0

func _forward() -> Vector3:
	return Vector3(sin(_heading), 0, cos(_heading))


func _quad(faces: Array[Vector3], a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, b, c, a, c, d]:
		faces.append(v)

func _add_body(faces: Array[Vector3], color: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for v in faces:
		surface.add_vertex(v)
	surface.generate_normals()

	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = surface.commit()
	mesh_instance.material_override = material

	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(PackedVector3Array(faces))
	var collision := CollisionShape3D.new()
	collision.shape = shape

	var body := StaticBody3D.new()
	body.add_child(mesh_instance)
	body.add_child(collision)
	add_child(body)

func _jump(gap: float) -> void:
	_piece(10.0, 0.0, 0.0)
	_piece(14.0, 0.0, 1.5, true)
	_pos += _forward() * gap
	_pos.y -= 1.5
	_since_goal += gap
	_piece(25.0, 0.0, 0.0)
