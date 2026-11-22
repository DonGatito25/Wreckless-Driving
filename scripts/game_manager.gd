extends Node

signal score_changed(score: int)

const Highway = preload("res://scripts/highway_manager.gd")
const Player = preload("res://scripts/player_controller.gd")
const Difficulty = preload("res://scripts/difficulty_manager.gd")
const Traffic = preload("res://scripts/traffic_manager.gd")
const Hud = preload("res://ui/hud.gd")
const RunOverlay = preload("res://ui/game_over.gd")
const RunState = preload("res://scripts/states/run_state.gd")
const PlayingState = preload("res://scripts/states/playing_state.gd")
const PausedState = preload("res://scripts/states/paused_state.gd")
const GameOverState = preload("res://scripts/states/game_over_state.gd")
const State = RunState.Id

@export var points_per_tick: int = 150
@export_range(0.1, 5.0, 0.1) var score_interval: float = 0.5

var _state := State.PLAYING
var _active_state: RunState
var _states: Dictionary = {}
var _elapsed := 0.0
var _score := 0

@onready var _highway: Highway = $World/Highway
@onready var _player: Player = $World/Player
@onready var _difficulty: Difficulty = $World/Difficulty
@onready var _traffic: Traffic = $World/Traffic
@onready var _hud: Hud = $Interface/HUD
@onready var _overlay: RunOverlay = $Interface/GameOver


## Wire observers once, prepare the state objects, and begin a fresh run.
func _ready() -> void:
	_player.place_on_road(_highway.road_rect(), _highway.lane_center(2), _highway.lane_width())
	_player.crashed.connect(_on_player_crashed)
	_overlay.action_requested.connect(_on_overlay_action)
	score_changed.connect(_hud.set_score)
	score_changed.emit(0)

	_states = {
		State.PLAYING: PlayingState.new(),
		State.PAUSED: PausedState.new(),
		State.GAME_OVER: GameOverState.new(),
	}

	for state: RunState in _states.values():
		state.setup(self)

	change_state(State.PLAYING)
	_traffic.start(_highway, _player, _difficulty)


## Only PlayingState advances score; the other states inherit an idle update.
func _process(delta: float) -> void:
	_active_state.update(delta)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_active_state.handle_pause()

func change_state(next_state: RunState.Id) -> void:
	if _active_state != null and _state == next_state:
		return

	_state = next_state
	_active_state = _states[next_state]
	_active_state.enter()

func current_state() -> RunState.Id:
	return _state

func advance_score(delta: float) -> void:
	_elapsed += delta

	while _elapsed >= score_interval:
		_elapsed -= score_interval
		_score += points_per_tick
		score_changed.emit(_score)

func show_playing() -> void:
	_overlay.hide()
	get_tree().paused = false

func show_paused() -> void:
	get_tree().paused = true
	_overlay.show_pause()

func show_game_over() -> void:
	get_tree().paused = true
	_overlay.show_game_over(_score)

func restart_run() -> void:
	var tree := get_tree()
	var error := tree.reload_current_scene()

	if error == OK:
		tree.paused = false
	else:
		push_error("Could not restart the run: %s" % error_string(error))

func _on_player_crashed() -> void:
	_active_state.handle_crash()

func _on_overlay_action() -> void:
	_active_state.handle_action()