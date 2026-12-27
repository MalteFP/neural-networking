class_name Interval_Player extends Player

const PLAYER_SIZE = 50
const gravity = 1500
var color: Color
var text_color: Color
var player_poly: Polygon2D
var falling_speed := 0.0
var body: Node2D

func _setup() -> void:
	body = Node2D.new()
	body.draw.connect(_draw_body)
	add_child(body)
	color = Color.from_hsv(randf(), 1.0, 1.0, 0.3)
	text_color = get_contrast_color(color)
	body.position.y = world.viewport_size.y / 2
	body.position.x = randf_range(0, world.viewport_size.x)

func _player_physics(delta: float) -> void:
	if dead:
		return
	if body.position.y < 0 or body.position.y > world.viewport_size.y:
		stop()
		return
	
	if brain.forward(data_collector())[0] > 0:
		flap()
	
	falling_speed += gravity * delta
	body.position.y += falling_speed * delta
	if body.position.y > world.interval_position and body.position.y < world.interval_position + world.INTERVAL_SIZE:
		score += delta * 10
	body.queue_redraw()

func _draw_body() -> void:
	body.draw_circle(Vector2.ZERO, PLAYER_SIZE, color)
	var font := ThemeDB.fallback_font
	var font_size := 16
	var text := str(int(score))
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	body.draw_string(font, Vector2(-text_size.x / 2, text_size.y / 4), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)

func get_contrast_color(bg: Color) -> Color:
	return Color.BLACK if bg.get_luminance() > 0.179 else Color.WHITE

func flap() -> void:
	falling_speed = -100

func stop() -> void:
	dead = true
	body.hide()

func _variable_reset() -> void:
	dead = false
	body.show()
	body.position.y = world.viewport_size.y / 2
	falling_speed = 0

func data_collector() -> Array[float]:
	return [
		body.position.y / world.viewport_size.y,
		falling_speed / 200,
		(world.interval_position - body.position.y) / 100,
		sign(world.direction)
	]
