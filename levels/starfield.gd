extends Node2D
## Draws and recycles stars within the current viewport.

@export_range(0, 500, 1) var star_count: int = 90
@export var scroll_speed: float = 24.0

const FAR_COLOR: Color = Color(0.34, 0.46, 0.59)
const NEAR_COLOR: Color = Color(0.57, 0.68, 0.78)
const EDGE_MARGIN: float = 2.0

var _stars: PackedVector2Array = PackedVector2Array()
var _far_offset: float = 0.0
var _near_offset: float = 0.0


func _ready() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	_stars.resize(star_count)
	for index in _stars.size():
		_stars[index] = Vector2(rng.randf(), rng.randf())


func _process(delta: float) -> void:
	var height: float = get_viewport_rect().size.y + EDGE_MARGIN * 2.0
	_far_offset = fposmod(_far_offset + scroll_speed * 0.45 * delta, height)
	_near_offset = fposmod(_near_offset + scroll_speed * delta, height)
	queue_redraw()


func _draw() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var height: float = viewport_size.y + EDGE_MARGIN * 2.0
	for index in _stars.size():
		var star: Vector2 = _stars[index]
		var near: bool = index % 4 == 0
		var offset: float = _near_offset if near else _far_offset
		# Wrap beyond the visible edges so dots never pop halfway through the screen.
		var y: float = fposmod(star.y * height + offset, height) - EDGE_MARGIN
		draw_circle(Vector2(star.x * viewport_size.x, y), 1.35 if near else 0.75,
			NEAR_COLOR if near else FAR_COLOR, true, -1.0, true)
