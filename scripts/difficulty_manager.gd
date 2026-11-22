extends Node

@export_group("Regular Traffic")
@export var traffic_interval := Vector2(0.24, 0.54)
@export_range(60.0, 800.0, 1.0, "or_greater") var traffic_speed := 365.0

@export_range(0.0, 0.5, 0.01) var traffic_speed_variation := 0.12
@export var vehicle_weights := PackedFloat32Array([70.0, 30.0])

@export_group("Lane Changes")

@export_range(0.0, 1.0, 0.01) var lane_change_chance := 0.21
@export_range(0.4, 1.5, 0.01) var turn_signal_lead_time := 0.72
@export_range(0.2, 0.8, 0.01) var lane_change_duration := 0.46

@export_group("Police")

@export var police_interval := Vector2(9.0, 16.0)
@export_range(60.0, 1500.0, 1.0, "or_greater") var police_speed := 760.0
