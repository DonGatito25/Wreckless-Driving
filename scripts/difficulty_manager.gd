extends Node

enum Mode { HIGHWAY, POLICE_RUSH }

var mode := Mode.HIGHWAY

@export_group("Regular Traffic")
@export var traffic_interval := Vector2(0.24, 0.54)
@export_range(60.0, 800.0, 1.0, "or_greater") var traffic_speed := 365.0

@export_range(0.0, 0.5, 0.01) var traffic_speed_variation := 0.12
@export var vehicle_weights := PackedFloat32Array([70.0, 30.0])

@export_group("Lane Changes")

@export_range(0.0, 1.0, 0.01) var lane_change_chance := 0.21
@export_range(0.4, 1.5, 0.01) var turn_signal_lead_time := 0.72
@export_range(0.2, 0.8, 0.01) var lane_change_duration := 0.46

@export_group("Brake Checks")
## Fraction of sedans assigned a brake check, triggered ahead in the player's current lane.
@export_range(0.0, 0.5, 0.01) var brake_check_chance := 0.14
@export_range(0.3, 1.5, 0.01) var brake_warning_time := 0.5
@export_range(0.1, 0.6, 0.01) var brake_ramp_time := 0.2
@export_range(1.1, 3.0, 0.1) var brake_speed_multiplier := 2.0

@export_group("Police")

@export var police_interval := Vector2(9.0, 16.0)
@export_range(60.0, 1500.0, 1.0, "or_greater") var police_speed := 760.0

@export_group("Police Rush")
@export var police_rush_interval := Vector2(0.85, 1.35)
## Number of cruisers requested per encounter. Unsafe lanes can reduce the group.
@export var police_rush_group_size := Vector2i(1, 3)
## Each cruiser gets an individual speed within this fraction of the base police speed.
@export_range(0.0, 0.5, 0.01) var police_rush_speed_variation := 0.20
@export_range(0.3, 2.0, 0.01) var police_rush_warning_time := 0.95


func mode_name() -> String:
	return "Police Rush" if mode == Mode.POLICE_RUSH else "Highway"


func current_police_interval() -> Vector2:
	return police_rush_interval if mode == Mode.POLICE_RUSH else police_interval
