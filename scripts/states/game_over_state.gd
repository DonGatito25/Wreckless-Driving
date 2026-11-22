extends "res://scripts/states/run_state.gd"

func enter() -> void:
	_game.show_game_over()

func handle_action() -> void:
	_game.restart_run()
