extends Control
# Observer view: displays score notifications without owning the scoring rules.

@onready var _score_label: Label = %Score
@onready var _mode_label: Label = %Mode

func set_mode(mode_name: String) -> void:
	_mode_label.text = mode_name

# Keeps score.
func set_score(score: int) -> void:
	_score_label.text = str(score)
