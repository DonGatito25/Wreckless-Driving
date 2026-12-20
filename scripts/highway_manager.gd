extends Node2D
## Draws a scrolling six-lane road and supplies shared geometry to scene components.

const LANE_COUNT := 6
const DASH_LENGTH := 42.0
const DASH_PERIOD := 94.0
const VERGE_COLOR := Color("#1d2b2b")
const SHOULDER_COLOR := Color("#1d2229")
const ASPHALT_COLOR := Color("#2c313a")
const EDGE_COLOR := Color("#e8c785")
const DIVIDER_COLOR := Color("#8a939d")

@export_range(240.0, 720.0, 1.0, "or_greater") var road_width := 600.0
@export_range(0.0, 120.0, 1.0, "or_greater") var lane_width_override := 0.0
@export_range(0.0, 1200.0, 1.0, "or_greater") var scroll_speed := 630.0

var _viewport_size := Vector2.ZERO
var _road := Rect2()
var _scroll_offset := 0.0

func _ready() -> void:
	_viewport_size = get_viewport_rect().size
	var requested_width := road_width
	if lane_width_override > 0.0:
		requested_width = lane_width_override * LANE_COUNT
	var width := clampf(requested_width, 60.0, _viewport_size.x)
	_road = Rect2((_viewport_size.x - width) * 0.5, 0.0, width, _viewport_size.y)


func road_rect() -> Rect2:
	return _road

func lane_width() -> float:
	return _road.size.x / LANE_COUNT

func lane_center(lane: int) -> float:
	return _road.position.x + (lane + 0.5) * lane_width()

func lane_at(x: float) -> int:
	return clampi(floori((x - _road.position.x) / lane_width()), 0, LANE_COUNT - 1)


func reset_scroll() -> void:
	_scroll_offset = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	_scroll_offset = fposmod(_scroll_offset + scroll_speed * delta, DASH_PERIOD)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _viewport_size), VERGE_COLOR)
	draw_rect(_road.grow_individual(12.0, 0.0, 12.0, 0.0), SHOULDER_COLOR)
	draw_rect(_road, ASPHALT_COLOR)

	var bottom := _road.end.y

	for edge in [_road.position.x, _road.end.x]:
		draw_line(Vector2(edge, 0.0), Vector2(edge, bottom), EDGE_COLOR, 3.0)

	var width := lane_width()

	for lane in range(1, LANE_COUNT):
		var x := _road.position.x + lane * width
		var y := _scroll_offset - DASH_PERIOD
		while y < bottom:
			draw_rect(Rect2(x - 1.5, y, 3.0, DASH_LENGTH), DIVIDER_COLOR)
			y += DASH_PERIOD

# So obsessed with making UI stuffs via script. Really makes it neatly.
# Plus get to practice scripting in a different way.
