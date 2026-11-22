extends Control
# Reusable pause / game-over view. Publishes a button event without choosing its meaning.

signal action_requested

@onready var _title: Label = %Title
@onready var _details: Label = %Details
@onready var _action: Button = %Action

func _ready() -> void:
	_action.pressed.connect(_on_action_pressed)

func _on_action_pressed() -> void:
	action_requested.emit()

func show_pause() -> void:
	_show_panel("Paused", "", "Resume")

func show_game_over(score: int) -> void:
	_show_panel("Game Over", "Final score  %d" % score, "Restart")

func _show_panel(title: String, details: String, button_text: String) -> void:
	_title.text = title
	_details.text = details
	_details.visible = not details.is_empty()
	_action.text = button_text
	show()
	_action.grab_focus()