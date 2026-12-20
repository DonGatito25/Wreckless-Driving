extends "res://scripts/vehicle_body.gd"
## Factory product moves, performs one sedan maneuver, and frees itself offscreen.

enum Kind { SEDAN, SEMI, POLICE }

const SPRITE_REGIONS := {
	Kind.SEDAN: Rect2(10, 10, 160, 290),
	Kind.SEMI: Rect2(10, 10, 200, 760),
	Kind.POLICE: Rect2(10, 0, 160, 310),
}
const TURN_SIGNAL_PERIOD := 0.36
const TURN_SIGNAL_ENERGY := 1.75

var lane := -1
var target_lane := -1
var can_change_lanes := false
var can_brake_check := false
var vertical_velocity := 0.0
var warning_distance := 0.0
var _kind := Kind.SEDAN
var _viewport_bottom := 0.0
var _despawn_margin := 0.0
var _merge_start_x := 0.0
var _merge_target_x := 0.0
var _merge_elapsed := 0.0
var _signal_lead_time := 0.0
var _merge_duration := 0.0
var _brake_elapsed := -1.0
var _brake_base_speed := 0.0
var _brake_warning_time := 0.5
var _brake_ramp_time := 0.2
var _brake_multiplier := 2.0

@onready var _turn_signals: Node2D = $TurnSignals
@onready var _front_turn_light: PointLight2D = $TurnSignals/FrontLight
@onready var _rear_turn_light: PointLight2D = $TurnSignals/RearLight
@onready var _brake_lights: Node2D = $BrakeLights

static func size_for_width(kind: Kind, width: float) -> Vector2:
	var sprite_size: Vector2 = SPRITE_REGIONS[kind].size
	return sprite_size * (width / sprite_size.x)

func configure(
		assigned_lane: int, kind: Kind, texture: Texture2D, size: Vector2,
		velocity_y: float, viewport_bottom: float, despawn_margin: float
) -> void:
	lane = assigned_lane
	vertical_velocity = velocity_y
	_kind = kind
	_viewport_bottom = viewport_bottom
	_despawn_margin = despawn_margin
	var sprite := $Sprite2D as Sprite2D
	sprite.texture = texture
	sprite.region_rect = SPRITE_REGIONS[kind]
	resize_body(size)

func _ready() -> void:
	if _kind == Kind.POLICE:
		$Sprite2D/LeftLamp.enabled = true
		$Sprite2D/RightLamp.enabled = true
		$Lights.play(&"flash")

func reserved_lanes() -> Vector2i:
	if target_lane < 0:
		return Vector2i(lane, lane)
	return Vector2i(mini(lane, target_lane), maxi(lane, target_lane))

func begin_lane_change(destination: int, destination_x: float, lead_time: float, duration: float) -> void:
	if _kind != Kind.SEDAN or not can_change_lanes or _brake_elapsed >= 0.0:
		return
	can_change_lanes = false
	can_brake_check = false
	target_lane = destination
	_merge_start_x = position.x
	_merge_target_x = destination_x
	_merge_elapsed = 0.0
	_signal_lead_time = lead_time
	_merge_duration = duration
	_update_turn_signals()

func begin_brake_check(warning_time: float, ramp_time: float, multiplier: float) -> void:
	if _kind != Kind.SEDAN or not can_brake_check or target_lane >= 0:
		return
	can_brake_check = false
	can_change_lanes = false
	_brake_elapsed = 0.0
	_brake_base_speed = vertical_velocity
	_brake_warning_time = maxf(0.0, warning_time)
	_brake_ramp_time = maxf(0.01, ramp_time)
	_brake_multiplier = maxf(1.0, multiplier)
	var size := body_size()
	_brake_lights.position.y = size.y * 0.5 - 6.0
	$BrakeLights/LeftLight.position.x = -size.x * 0.35
	$BrakeLights/RightLight.position.x = size.x * 0.35
	_brake_lights.show()

func maximum_speed() -> float:
	return _brake_base_speed * _brake_multiplier if _brake_elapsed >= 0.0 else vertical_velocity

## Integrate the linear speed ramp so movement is consistent across frame rates.
func future_displacement(seconds: float) -> float:
	if _brake_elapsed < 0.0:
		return vertical_velocity * seconds
	var extra_speed := _brake_base_speed * (_brake_multiplier - 1.0)
	var ramp_area := _ramp_integral(_brake_elapsed + seconds) - _ramp_integral(_brake_elapsed)
	return _brake_base_speed * seconds + extra_speed * ramp_area

func _ramp_integral(elapsed: float) -> float:
	var time_in_ramp := maxf(0.0, elapsed - _brake_warning_time)
	if time_in_ramp < _brake_ramp_time:
		return time_in_ramp * time_in_ramp / (2.0 * _brake_ramp_time)
	return time_in_ramp - _brake_ramp_time * 0.5

func _physics_process(delta: float) -> void:
	position.y += future_displacement(delta)
	if _brake_elapsed >= 0.0:
		_brake_elapsed += delta
		var progress := clampf((_brake_elapsed - _brake_warning_time) / _brake_ramp_time, 0.0, 1.0)
		vertical_velocity = lerpf(_brake_base_speed, maximum_speed(), progress)
	
	if target_lane >= 0:
		_update_lane_change(delta)
	
	var half_height := body_size().y * 0.5
	if vertical_velocity > 0.0 and position.y - half_height > _viewport_bottom + _despawn_margin:
		queue_free()
	elif vertical_velocity < 0.0 and position.y + half_height < -_despawn_margin:
		queue_free()


func _update_lane_change(delta: float) -> void:
	_merge_elapsed += delta

	var progress := clampf((_merge_elapsed - _signal_lead_time) / _merge_duration, 0.0, 1.0)
	var eased := progress * progress * progress * (progress * (6.0 * progress - 15.0) + 10.0)
	
	position.x = lerpf(_merge_start_x, _merge_target_x, eased)

	if progress >= 1.0:
		lane = target_lane
		target_lane = -1

	_update_turn_signals()


func police_warning_progress() -> float:
	if _kind != Kind.POLICE or warning_distance <= 0.0:
		return -1.0

	var front_gap := position.y - body_size().y * 0.5 - _viewport_bottom
	
	if front_gap <= 0.0 or front_gap > warning_distance:
		return -1.0

	return 1.0 - front_gap / warning_distance


func _update_turn_signals() -> void:
	if target_lane < 0:
		_turn_signals.hide()
		return

	var phase := fposmod(_merge_elapsed, TURN_SIGNAL_PERIOD)
	var intensity := smoothstep(-0.025, 0.045, phase) * (1.0 - smoothstep(0.14, 0.24, phase))
	
	_turn_signals.visible = intensity > 0.0
	
	if not _turn_signals.visible:
		return

	var size := body_size()
	var side := signi(target_lane - lane)
	var x_offset := size.x * 0.43
	var y_offset := maxf(4.0, size.y * 0.5 - 8.0)
	
	_turn_signals.position.x = side * x_offset
	_turn_signals.modulate.a = intensity
	_front_turn_light.position.y = -y_offset
	_rear_turn_light.position.y = y_offset
	_front_turn_light.energy = TURN_SIGNAL_ENERGY * intensity
	_rear_turn_light.energy = TURN_SIGNAL_ENERGY * intensity
