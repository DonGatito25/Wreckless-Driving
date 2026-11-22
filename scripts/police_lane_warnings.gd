extends Node2D
## Renders lane warnings while police approach from below, before their front enters view.

const Highway = preload("res://scripts/highway_manager.gd")
const TrafficVehicle = preload("res://scripts/traffic_vehicle.gd")

const TOP_BADGE_Y := 92.0
const BOTTOM_BADGE_OFFSET := 78.0
const ARROW_SPACING := 80.0

const ALERT_RED := Color("#ff6a80")
const ALERT_BLUE := Color("#72aaff")

var _highway: Highway
var _vehicles: Node2D

func configure(highway: Highway, vehicles: Node2D) -> void:
	_highway = highway
	_vehicles = vehicles

func _physics_process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if _highway == null or _vehicles == null:
		return

	var height := _highway.road_rect().end.y
	var lane_width := _highway.lane_width()

	for child in _vehicles.get_children():
		var vehicle := child as TrafficVehicle
		if vehicle == null:
			continue

		var progress := vehicle.police_warning_progress()

		if progress >= 0.0:
			_draw_lane_warning(
				_highway.lane_center(vehicle.lane),
				lane_width,
				height,
				progress
			)

## Reveal upward arrows from the bottom as an approaching police car gets closer.
func _draw_lane_warning(
	x: float,
	lane_width: float,
	height: float,
	progress: float
) -> void:
	var top := minf(TOP_BADGE_Y, height * 0.25)
	var bottom := height - minf(BOTTOM_BADGE_OFFSET, height * 0.25)

	var arrow_top := top + 38.0
	var arrow_bottom := bottom - 30.0
	var size := minf(lane_width * 0.17, 15.0)

	var arrow_count := maxi(
		0,
		int(ceil((arrow_bottom - arrow_top) / ARROW_SPACING))
	)

	if arrow_count == 0:
		return

	var visible_count := clampi(
		int(floor(progress * arrow_count)) + 1,
		0,
		arrow_count
	)

	# Draw from bottom to top.
	for i in range(visible_count):
		var y := arrow_top + (
			arrow_count - 1 - i
		) * ARROW_SPACING

		var reveal_progress := clampf(
			progress * arrow_count - i,
			0.0,
			1.0
		)

		var opacity := lerpf(
			0.0,
			0.85,
			reveal_progress
		)

		_draw_chevron(
			Vector2(x, y),
			size,
			opacity
		)

## Draw arrow.
func _draw_chevron(
	center: Vector2,
	size: float,
	opacity: float
) -> void:
	var left := center + Vector2(-size, size * 0.28)
	var tip := center + Vector2(0.0, -size * 0.40)
	var right := center + Vector2(size, size * 0.28)

	draw_line(
		left,
		tip,
		Color(ALERT_RED, opacity),
		2.5,
		true
	)

	draw_line(
		tip,
		right,
		Color(ALERT_BLUE, opacity),
		2.5,
		true
	)