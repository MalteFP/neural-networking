class_name Track_Generator extends Node3D

const START_HEIGHT := 6.0
const MAX_HEIGHT := 46.0
const WIDTH := 14.0
const WALL_HEIGHT := 1.5
const STEP := 2.0
const GOAL_SPACING := 20.0
const CLEARANCE := 5.0         # height needed between two layers
const TRIES := 15              # attempts before backing up

var goals: Array[Vector3] = []

var _built := "" # seed and size of the current track

var _pos := Vector3.ZERO
var _heading := 0.0
var _since_goal := 0.0
var _road: Array[Vector3] = []
var _walls: Array[Vector3] = []
var _centers: Array[Vector3] = [] # road middle, used to detect collisions

func build(rng: RandomNumberGenerator, pieces: int) -> void:
	# The same seed gives the same track, so don't build it again every generation
	var key := "%d:%d" % [rng.seed, pieces]
	if key == _built:
		return
	_built = key
	
	for child in get_children():
		remove_child(child)
		child.queue_free()
	
	goals.clear()
	_road.clear()
	_walls.clear()
	_centers.clear()
	_pos = Vector3(0, START_HEIGHT, 0)
	_heading = 0.0
	_since_goal = 0.0
	
	_quad(_walls, _edge(-1), _edge(1), _edge(1) + Vector3.UP * WALL_HEIGHT, _edge(-1) + Vector3.UP * WALL_HEIGHT)
	_piece(30.0, 0.0, 0.0)
	
	var history := [] # state before each piece, so we can back up
	var budget := pieces * 10
	while history.size() < pieces and budget > 0:
		budget -= 1
		var state := _save()
		if _try_add(func(): _random_piece(rng)):
			history.append(state)
		else:
			# boxed in: remove the last few pieces and go another way
			for k in mini(3, history.size()):
				_restore(history.pop_back())

	# finish straight, backing up further if it doesn't fit
	while not _try_add(func(): _piece(30.0, 0.0, 0.0)) and not history.is_empty():
		_restore(history.pop_back())
	goals.append(_pos)
	_add_body(_road, Color(0.25, 0.25, 0.28))
	_add_body(_walls, Color(0.8, 0.3, 0.2))




func _random_piece(rng: RandomNumberGenerator) -> void:
	match rng.randi_range(0, 5):
		0:  # straight
			_piece(rng.randf_range(20, 40), 0.0, _random_rise(rng, 4.0))
		1, 2, 3:  # curve, often climbing or diving, up to a half circle
			var turn := rng.randf_range(PI / 4, PI) * (1 if rng.randf() < 0.5 else -1)
			var radius := rng.randf_range(20, 35)
			var length := radius * absf(turn)
			_piece(length, turn, _random_rise(rng, minf(length * 0.15, 8.0)))
		4:  # big hill
			_piece(rng.randf_range(50, 70), 0.0, _random_rise(rng, 10.0))
		5:  # small bumps
			for b in 3:
				_piece(5.0, 0.0, 0.2)
				_piece(5.0, 0.0, -0.2)
		6:
			_jump(rng.randf_range(3.0, 6.0))


# A height change of at most `amount` that stays between the lowest and highest level
func _random_rise(rng: RandomNumberGenerator, amount: float) -> float:
	var target := clampf(_pos.y + rng.randf_range(-amount, amount), START_HEIGHT, MAX_HEIGHT)
	return target - _pos.y


# Builds a piece, and removes it again if it runs into earlier road
func _try_add(make_piece: Callable) -> bool:
	for attempt in TRIES:
		var state := _save()
		make_piece.call()
		if not _collides(state[6]):
			return true
		_restore(state)
	return false


func _save() -> Array:
	return [_pos, _heading, _since_goal, _road.size(), _walls.size(), goals.size(), _centers.size()]


func _restore(state: Array) -> void:
	_pos = state[0]
	_heading = state[1]
	_since_goal = state[2]
	_road.resize(state[3])
	_walls.resize(state[4])
	goals.resize(state[5])
	_centers.resize(state[6])


func _collides(first_new: int) -> bool:
	for i in range(first_new, _centers.size()):
		var a := _centers[i]
		# skip the closest 32 m, which is simply the road we just drove on
		for j in range(0, i - 16):
			var b := _centers[j]
			if absf(a.y - b.y) < CLEARANCE and Vector2(a.x - b.x, a.z - b.z).length() < WIDTH + 1.0:
				return true
	return false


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
		_centers.append(_pos)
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
