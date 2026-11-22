extends "res://scripts/states/run_state.gd"

func enter() -> void:
	_game.show_paused()

func handle_pause() -> void:
	_game.change_state(Id.PLAYING)


func handle_action() -> void:
	_game.change_state(Id.PLAYING)
