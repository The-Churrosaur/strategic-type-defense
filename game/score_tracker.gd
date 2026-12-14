class_name ScoreTracker
extends RefCounted
## Owns the score and the history of successful submissions for one run.

signal changed

class HitSample:
	var time: float
	var characters: int

	func _init(hit_time: float, hit_characters: int) -> void:
		time = hit_time
		characters = hit_characters

var points: int = 0
var streak: int = 0
var best_streak: int = 0
var kills: int = 0
var wpm: float = 0.0
var combo: float = 1.0

var _rules: ScoringRules
var _active_time: float = 0.0
var _samples: Array[HitSample] = []
var _characters: int = 0


func _init(rules: ScoringRules) -> void:
	_rules = rules


func record_hit(base_score: int, characters: int) -> void:
	_samples.append(HitSample.new(_active_time, characters))
	_characters += characters
	_update_pace()
	var bonus: int = mini(streak * _rules.streak_bonus_per_hit, _rules.max_streak_bonus)
	points += roundi((base_score + bonus) * combo)
	kills += 1
	streak += 1
	best_streak = maxi(best_streak, streak)
	changed.emit()


func record_miss() -> void:
	streak = 0
	changed.emit()


func advance_active_time(delta: float) -> void:
	_active_time += delta
	var cutoff: float = _active_time - _rules.combo_window_seconds
	if _samples.is_empty() or _samples[0].time > cutoff:
		return
	while not _samples.is_empty() and _samples[0].time <= cutoff:
		_characters -= _samples[0].characters
		_samples.pop_front()
	_update_pace()
	changed.emit()


func _update_pace() -> void:
	# A full window prevents a fast first submission from inflating the rate.
	wpm = _characters * 60.0 / (_rules.characters_per_word * _rules.combo_window_seconds)
	combo = 1.0
	if _samples.size() < _rules.minimum_combo_hits:
		return
	var best_threshold: float = -1.0
	for threshold: float in _rules.combo_multipliers_by_wpm:
		if threshold <= wpm and threshold > best_threshold:
			best_threshold = threshold
			combo = _rules.combo_multipliers_by_wpm[threshold]
