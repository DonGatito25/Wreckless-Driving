extends Control

const Difficulty = preload("res://scripts/difficulty_manager.gd")

signal mode_selected(mode: Difficulty.Mode)

@onready var _highway: Button = %Highway
@onready var _police_rush: Button = %PoliceRush


func _ready() -> void:
	_highway.pressed.connect(_on_highway_pressed)
	_police_rush.pressed.connect(_on_police_rush_pressed)


func open() -> void:
	show()
	_highway.grab_focus()


func _on_highway_pressed() -> void:
	mode_selected.emit(Difficulty.Mode.HIGHWAY)


func _on_police_rush_pressed() -> void:
	mode_selected.emit(Difficulty.Mode.POLICE_RUSH)
