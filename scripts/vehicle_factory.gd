extends Node
## Simple Factory: creates configured sedan, semi, and police variants of one scene.
## TrafficManager chooses when and where to spawn. This node owns construction details.

const TrafficVehicle = preload("res://scripts/traffic_vehicle.gd")
const SEDAN_SPRITES := [
	preload("res://assets/Cars/white.png"),
	preload("res://assets/Cars/black.png"),
	preload("res://assets/Cars/silver.png"),
	preload("res://assets/Cars/blue.png"),
	preload("res://assets/Cars/red.png"),
	preload("res://assets/Cars/green.png"),
	preload("res://assets/Cars/gold.png"),
]
const SEMI_SPRITES := [
	preload("res://assets/Trucks/white.png"),
	preload("res://assets/Trucks/blue.png"),
	preload("res://assets/Trucks/red.png"),
	preload("res://assets/Trucks/pink.png"),
]
const POLICE_SPRITE := preload("res://assets/Cars/cruiser1.png")

@export var vehicle_scene: PackedScene

@export_group("Vehicle Widths")
@export_range(0.4, 0.9, 0.01) var sedan_lane_fraction := 0.67
@export_range(0.4, 0.9, 0.01) var semi_lane_fraction := 0.72
@export_range(0.4, 0.9, 0.01) var police_lane_fraction := 0.68

@export_group("Civilian Paint")
@export var sedan_color_weights := PackedFloat32Array([30.0, 25.0, 20.0, 12.0, 8.0, 4.0, 1.0])
@export var semi_color_weights := PackedFloat32Array([30.0, 12.0, 8.0, 4.0])


func size_for(kind: TrafficVehicle.Kind, lane_width: float, player_width: float) -> Vector2:
	var fraction := sedan_lane_fraction

	if kind == TrafficVehicle.Kind.SEMI:
		fraction = semi_lane_fraction
	elif kind == TrafficVehicle.Kind.POLICE:
		fraction = police_lane_fraction

	var minimum_width := lane_width - player_width * 0.8
	var width := clampf(lane_width * fraction, minimum_width, lane_width)

	return TrafficVehicle.size_for_width(kind, width)


func create(
		kind: TrafficVehicle.Kind, lane: int, spawn_position: Vector2, size: Vector2,
		velocity_y: float, viewport_bottom: float, despawn_margin: float,
		allow_lane_change: bool, warning_distance: float, rng: RandomNumberGenerator,
		allow_brake_check: bool = false
) -> TrafficVehicle:
	if vehicle_scene == null:
		push_error("VehicleFactory needs a traffic vehicle scene.")
		return null

	var instance := vehicle_scene.instantiate()
	var vehicle := instance as TrafficVehicle

	if vehicle == null:
		instance.free()
		push_error("VehicleFactory's scene must use traffic_vehicle.gd.")
		return null

	vehicle.position = spawn_position
	vehicle.can_change_lanes = kind == TrafficVehicle.Kind.SEDAN and allow_lane_change
	vehicle.can_brake_check = (
		kind == TrafficVehicle.Kind.SEDAN and allow_brake_check and not vehicle.can_change_lanes
	)
	vehicle.warning_distance = warning_distance if kind == TrafficVehicle.Kind.POLICE else 0.0
	
	vehicle.configure(
		lane, kind, _texture_for(kind, rng), size,
		velocity_y, viewport_bottom, despawn_margin
	)

	return vehicle

func _texture_for(kind: TrafficVehicle.Kind, rng: RandomNumberGenerator) -> Texture2D:
	match kind:
		TrafficVehicle.Kind.SEMI:
			return SEMI_SPRITES[weighted_index(semi_color_weights, SEMI_SPRITES.size(), rng)]
		TrafficVehicle.Kind.POLICE:
			return POLICE_SPRITE
		_:
			return SEDAN_SPRITES[weighted_index(sedan_color_weights, SEDAN_SPRITES.size(), rng)]

static func weighted_index(weights: PackedFloat32Array, option_count: int, rng: RandomNumberGenerator) -> int:
	var eligible := weights.slice(0, mini(weights.size(), option_count))
	var total := 0.0

	for index in range(eligible.size()):
		eligible[index] = maxf(0.0, eligible[index])
		total += eligible[index]
		
	return rng.rand_weighted(eligible) if total > 0.0 else 0
