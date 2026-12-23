extends Node2D
class_name Player

const PLAYER_SIZE = 50
const gravity = 500
var color: Color
var text_color: Color
var player_poly: Polygon2D
var world: World
var score: float = 0.0
var falling_speed := 0.0


var brain: Neural_Network
var dead: bool = false

func _ready() -> void:
	color = Color.from_hsv(randf(), 1.0, 1.0, 0.3)
	text_color = get_contrast_color(color)
	world = get_tree().get_first_node_in_group("world")
	position.y = world.viewport_size.y / 2
	position.x = randf_range(0, world.viewport_size.x)
	

	
func _physics_process(delta: float) -> void:
	if world.round_over:
		fail()
	if dead:
		return
	if position.y < 0 or position.y > world.viewport_size.y:
		fail()
		return
	
	if brain.forward(data_collector())[0] > 0:
		flap()
	
	falling_speed += gravity * delta
	position.y += falling_speed * delta
	if position.y > world.interval_position and position.y < world.interval_position + world.INTERVAL_SIZE:
		score += delta * 10
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(0, 0), PLAYER_SIZE, color)
	var font = ThemeDB.fallback_font
	var font_size = 16
	var text_size = font.get_string_size(str(int(score)), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-text_size.x / 2, text_size.y / 4),
		str(int(score)),
		HORIZONTAL_ALIGNMENT_CENTER,
		-1,
		font_size,
		text_color
	)

func get_contrast_color(bg: Color) -> Color:
	return Color.BLACK if bg.get_luminance() > 0.179 else Color.WHITE


func flap() -> void:
	falling_speed = -100

func fail() -> void:
	dead = true
	hide()


func reset(best_brain) -> void:
	if not best_brain is Neural_Network:
		brain = Neural_Network.new(world.layer_sizes)
	else:
		brain = best_brain
	dead = false
	show()
	position.y = world.viewport_size.y / 2
	score = 0
	falling_speed = 0


func data_collector() -> Array[float]:
	return [
		position.y / world.viewport_size.y,
		falling_speed / 200,
		(world.interval_position - position.y) / 100,
		sign(world.direction)
	]
