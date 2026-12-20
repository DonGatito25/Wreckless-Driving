extends RefCounted

enum Id { PLAYING, PAUSED, GAME_OVER, MENU }
var _game: Node

func setup(game: Node) -> void:
	_game = game

func enter() -> void:
	pass

func update(_delta: float) -> void:
	pass

func handle_pause() -> void:
	pass

func handle_action() -> void:
	pass

func handle_crash() -> void:
	pass
