extends Node2D
## Schedules traffic and reserves safe encounter windows; delegates creation to a factory.

const Highway = preload("res://scripts/highway_manager.gd")
const Player = preload("res://scripts/player_controller.gd")
const Difficulty = preload("res://scripts/difficulty_manager.gd")
const TrafficVehicle = preload("res://scripts/traffic_vehicle.gd")
const PoliceLaneWarnings = preload("res://scripts/police_lane_warnings.gd")

const VehicleFactory = preload("res://scripts/vehicle_factory.gd")
const CIVILIAN_KINDS := [TrafficVehicle.Kind.SEDAN, TrafficVehicle.Kind.SEMI]
const MIN_SPAWN_GAP := 36.0
const MERGE_CLEARANCE_TIME := 0.10
const SIGNAL_VISIBLE_Y := 82.0

@export_range(0.0, 1.5, 0.01) var reaction_time := 0.24
@export_range(0.1, 2.0, 0.01) var police_warning_time := 0.65
@export_range(0.0, 120.0, 1.0) var offscreen_margin := 38.0

var _highway: Highway
var _player: Player
var _difficulty: Difficulty
var _rng := RandomNumberGenerator.new()

@onready var _vehicles: Node2D = $Vehicles
@onready var _police_warnings: PoliceLaneWarnings = $PoliceLaneWarnings
@onready var _factory: VehicleFactory = $VehicleFactory
@onready var _regular_timer: Timer = $RegularTimer
@onready var _police_timer: Timer = $PoliceTimer

func _ready() -> void:
	_regular_timer.timeout.connect(_on_regular_timeout)
	_police_timer.timeout.connect(_on_police_timeout)

func start(highway: Highway, player: Player, difficulty: Difficulty) -> void:
	_highway = highway
	_player = player
	_difficulty = difficulty
	_police_warnings.configure(highway, _vehicles)
	_regular_timer.start(_random_delay(_difficulty.traffic_interval))
	_police_timer.start(_random_delay(_difficulty.police_interval))

func _physics_process(_delta: float) -> void:
	if _player == null:
		return
		
	var player_lane := _highway.lane_at(_player.position.x)
	var signal_time := _difficulty.turn_signal_lead_time
	var duration := _difficulty.lane_change_duration
	var time_needed := signal_time + duration + MERGE_CLEARANCE_TIME
	
	for child in _vehicles.get_children():
		var vehicle := child as TrafficVehicle
		if (
			not vehicle.can_change_lanes
			or vehicle.is_queued_for_deletion()
			or absi(vehicle.lane - player_lane) != 1
		):
			continue
			
		var height := vehicle.body_size().y
		var arrival := _encounter_window(vehicle.position.y, height, vehicle.vertical_velocity)
		
		if arrival.x < time_needed:
			continue
		
		if vehicle.position.y + height * 0.5 < SIGNAL_VISIBLE_Y:
			continue
		
		if _can_change_into(vehicle, player_lane, arrival):
			vehicle.begin_lane_change(player_lane, _highway.lane_center(player_lane), signal_time, duration)


func _on_regular_timeout() -> void:
	var index := VehicleFactory.weighted_index(_difficulty.vehicle_weights, CIVILIAN_KINDS.size(), _rng)
	var kind: TrafficVehicle.Kind = CIVILIAN_KINDS[index]
	var variation := _difficulty.traffic_speed_variation
	var speed := maxf(1.0, _difficulty.traffic_speed * _rng.randf_range(1.0 - variation, 1.0 + variation))
	
	_try_spawn(kind, speed)
	
	_regular_timer.start(_random_delay(_difficulty.traffic_interval))


## Send police upward from below the viewport; retry soon if every lane is blocked.
func _on_police_timeout() -> void:
	var speed := maxf(1.0, _difficulty.police_speed)
	var spawned := _try_spawn(TrafficVehicle.Kind.POLICE, -speed)
	
	_police_timer.start(_random_delay(_difficulty.police_interval) if spawned else 1.0)


## Find a safe lane first, then ask the Simple Factory for an unattached vehicle.
func _try_spawn(kind: TrafficVehicle.Kind, velocity_y: float) -> bool:
	var size := _factory.size_for(kind, _highway.lane_width(), _player.scaled_body_size().x)
	var viewport_bottom := _highway.road_rect().end.y
	var can_change_lanes := kind == TrafficVehicle.Kind.SEDAN and _rng.randf() < _difficulty.lane_change_chance
	var warning_distance := 0.0
	var spawn_y := -offscreen_margin - size.y * 0.5
	
	# Police approach from behind, leaving an offscreen interval for lane warnings.
	if velocity_y < 0.0:
		warning_distance = maxf(offscreen_margin, -velocity_y * police_warning_time)
		spawn_y = viewport_bottom + size.y * 0.5 + warning_distance

	var lanes := _open_lanes(spawn_y, size, velocity_y)
	
	# A farther police spawn can allow existing downward traffic to clear first.
	if lanes.is_empty() and velocity_y < 0.0:
		spawn_y -= velocity_y * _traffic_clearance_time()
		lanes = _open_lanes(spawn_y, size, velocity_y)
	
	if lanes.is_empty():
		return false

	var lane := lanes[_rng.randi_range(0, lanes.size() - 1)]
	
	var vehicle := _factory.create(
		kind, lane, Vector2(_highway.lane_center(lane), spawn_y), size,
		velocity_y, viewport_bottom, offscreen_margin, can_change_lanes, warning_distance, _rng
	)
	if vehicle == null:
		return false
	
	_vehicles.add_child(vehicle)
	return true


## Remove lanes whose encounter windows, merge reservations, or closing gaps conflict.
func _open_lanes(spawn_y: float, size: Vector2, velocity_y: float) -> Array[int]:
	var lanes: Array[int] = []
	var player_size := _player.scaled_body_size()
	
	# Police cannot begin directly behind the player inside the same horizontal band.
	for lane in range(Highway.LANE_COUNT):
		var distance_to_player := absf(_highway.lane_center(lane) - _player.position.x)
		if velocity_y > 0.0 or distance_to_player > (player_size.x + size.x) * 0.5:
			lanes.append(lane)

	var arrival := _encounter_window(spawn_y, size.y, velocity_y)
	var escape_time := _lane_escape_time()
	
	for child in _vehicles.get_children():
		var active := child as TrafficVehicle
	
		if active.is_queued_for_deletion():
			continue
	
		var active_window := _encounter_window(active.position.y, active.body_size().y, active.vertical_velocity)
		var blocked := active.reserved_lanes()
	
		if _encounters_overlap(arrival, active_window, escape_time):
			# Leave room to dodge around both lanes of a pending merge.
			blocked += Vector2i(-1, 1)
		elif active.vertical_velocity > 0.0 and not _will_close_gap(spawn_y, size.y, velocity_y, active):
			continue
	
		for lane in range(blocked.x, blocked.y + 1):
			lanes.erase(lane)
	
	return lanes


## Reserve room around a proposed merge so neighboring traffic leaves a dodge route.
func _can_change_into(vehicle: TrafficVehicle, target: int, arrival: Vector2) -> bool:
	var escape_time := _lane_escape_time()
	
	for child in _vehicles.get_children():
		var active := child as TrafficVehicle
	
		if active == vehicle or active.is_queued_for_deletion():
			continue
	
		var occupied := active.reserved_lanes()
	
		if target < occupied.x - 1 or target > occupied.y + 1:
			continue
	
		var active_window := _encounter_window(active.position.y, active.body_size().y, active.vertical_velocity)
	
		if _encounters_overlap(arrival, active_window, escape_time):
			return false
	
		if target >= occupied.x and target <= occupied.y:
			if active.vertical_velocity < 0.0 or _will_close_gap(
				vehicle.position.y, vehicle.body_size().y, vehicle.vertical_velocity, active
			):
				return false
	return true


## Combine a reaction allowance with the player's time to cross one lane.
func _lane_escape_time() -> float:
	return reaction_time + _highway.lane_width() / maxf(_player.horizontal_speed, 1.0)


## Compare occupied time ranges, expanded by the time needed to escape sideways.
func _encounters_overlap(first: Vector2, second: Vector2, padding: float) -> bool:
	return first.x <= second.y + padding and second.x <= first.y + padding


## Find when all current downward traffic will leave, plus one physics frame.
func _traffic_clearance_time() -> float:
	var clearance_time := 0.0
	
	for child in _vehicles.get_children():
		var vehicle := child as TrafficVehicle
	
		if vehicle.vertical_velocity > 0.0:
			clearance_time = maxf(clearance_time, _exit_time(vehicle.position.y, vehicle.body_size().y, vehicle.vertical_velocity))
	
	return clearance_time + 1.0 / Engine.physics_ticks_per_second


## Predict when the whole vehicle crosses the appropriate despawn boundary.
func _exit_time(y: float, height: float, speed: float) -> float:
	var limit := _highway.road_rect().end.y + offscreen_margin if speed > 0.0 else -offscreen_margin
	
	return maxf(0.0, (limit - y) / speed + height * 0.5 / absf(speed))


## Predict the closest separation while two differently paced vehicles coexist.
func _will_close_gap(y: float, height: float, speed: float, other: TrafficVehicle) -> bool:
	var other_height := other.body_size().y
	var time_together := minf(
		_exit_time(y, height, speed), _exit_time(other.position.y, other_height, other.vertical_velocity)
	)
	
	time_together += 1.0 / Engine.physics_ticks_per_second
	
	# Signed relative displacement detects overtaking as well as an already small gap.
	var separation := other.position.y - y
	var final_distance := (separation + (other.vertical_velocity - speed) * time_together) * signf(separation)
	
	return minf(absf(separation), final_distance) < (height + other_height) * 0.5 + MIN_SPAWN_GAP


## Estimate the interval in which a vehicle overlaps the player's vertical position.
func _encounter_window(y: float, height: float, velocity_y: float) -> Vector2:
	var time_to_player := (_player.position.y - y) / velocity_y
	var overlap_duration := (height + _player.scaled_body_size().y) / absf(velocity_y)
	
	return Vector2(time_to_player - overlap_duration * 0.5, time_to_player + overlap_duration * 0.5)


## Normalize Inspector bounds and keep timer delays strictly positive.
func _random_delay(interval: Vector2) -> float:
	var minimum := maxf(0.1, minf(interval.x, interval.y))
	var maximum := maxf(minimum, maxf(interval.x, interval.y))
	
	return _rng.randf_range(minimum, maximum)
