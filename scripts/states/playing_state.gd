extends "res://scripts/states/run_state.gd"

func enter() -> void:
	_game.show_playing()

func update(delta: float) -> void:
	_game.advance_score(delta)

func handle_pause() -> void:
	_game.change_state(Id.PAUSED)

func handle_crash() -> void:
	_game.change_state(Id.GAME_OVER)
