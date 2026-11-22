extends Control
# Observer view: displays score notifications without owning the scoring rules.

@onready var _score_label: Label = %Score

# Keeps score.
func set_score(score: int) -> void:
	_score_label.text = str(score)