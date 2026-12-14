class_name SpawnCue
extends Resource
## Schedules one enemy or a short group within a wave.

enum Lane { RANDOM, LEFT, CENTER, RIGHT }

@export_range(0.0, 60.0, 0.1, "or_greater", "suffix:s") var at_seconds: float = 0.0
@export_range(1, 20, 1, "or_greater") var count: int = 1
@export_range(0.0, 10.0, 0.1, "or_greater", "suffix:s") var spacing_seconds: float = 0.8
@export var lane: Lane = Lane.RANDOM
## Leave blank to draw from the selected word lengths.
@export var exact_word: String = ""
@export_range(3, 9) var min_word_length: int = 3
@export_range(3, 9) var max_word_length: int = 5
@export_range(0.1, 4.0, 0.05, "or_greater") var fall_speed_multiplier: float = 1.0
