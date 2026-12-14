class_name ScoringRules
extends Resource
## Inspector settings shared by runs using the same scoring rules.

@export_range(0, 100, 1, "or_greater") var streak_bonus_per_hit: int = 10
@export_range(0, 1000, 1, "or_greater") var max_streak_bonus: int = 100
@export_range(1.0, 60.0, 0.5, "or_greater", "suffix:s") var combo_window_seconds: float = 10.0
@export_range(1, 20, 1, "or_greater") var minimum_combo_hits: int = 3
@export_range(1, 10, 1, "or_greater") var characters_per_word: int = 5
## Keys are minimum WPM and values are score multipliers.
@export var combo_multipliers_by_wpm: Dictionary[float, float] = {30.0: 1.25, 45.0: 1.5, 60.0: 2.0}
