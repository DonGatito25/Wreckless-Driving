extends "res://scripts/vehicle_body.gd"
## Reads steering input and publishes crashes without knowing the HUD or run state.

signal crashed

@export_range(100.0, 900.0, 1.0, "or_greater") var horizontal_speed := 460.0
@export_range(0.65, 0.88, 0.01) var vertical_anchor := 0.80

var _left_limit := 0.0
var _right_limit := 0.0

## Observe physics overlap events; wait for road placement before accepting movement.
func _ready() -> void:
	area_entered.connect(_on_traffic_entered)
	set_physics_process(false)


## Fit the sprite and hitbox to a lane, establish road bounds, and position the player.
func place_on_road(road: Rect2, start_x: float, lane_width: float) -> void:
	var max_size := body_size()
	var size := fit_size($Sprite2D.region_rect.size, max_size)

	max_size.x = minf(max_size.x, lane_width * 0.68 / maxf(absf(scale.x), 0.001))
	
	resize_body(size)

	var half_width := scaled_body_size().x * 0.5

	_left_limit = road.position.x + half_width
	_right_limit = road.end.x - half_width
	position = Vector2(clampf(start_x, _left_limit, _right_limit), road.size.y * vertical_anchor)
	
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	position.x = clampf(position.x + direction * horizontal_speed * delta, _left_limit, _right_limit)

func _on_traffic_entered(_traffic: Area2D) -> void:
	crashed.emit()