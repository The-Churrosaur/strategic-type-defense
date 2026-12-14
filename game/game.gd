extends Node
## Owns the active level and the flow into and out of a run.

const MAIN_MENU_PATH: String = "res://menu/main_menu.tscn"

@export var level_scene: PackedScene
@export var scoring_rules: ScoringRules
## Zero keeps breaches informational.
@export_range(0, 20, 1, "or_greater") var breach_limit: int = 0

var _level: DefenseLevel
var _score: ScoreTracker
var _wave_number: int = 0
var _run_ended: bool = false

@onready var hud: CanvasLayer = $HUD
@onready var navigation: CanvasLayer = $Navigation
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var fire_sound: AudioStreamPlayer = $FireSound
@onready var destruction_sound: AudioStreamPlayer = $DestructionSound
@onready var miss_sound: AudioStreamPlayer = $MissSound


func _ready() -> void:
	if scoring_rules != null:
		_score = ScoreTracker.new(scoring_rules)
		_score.changed.connect(_refresh_score)
	_level = level_scene.instantiate()
	_level.name = "Level"
	_level.wave_started.connect(_on_wave_started)
	_level.breaches_changed.connect(_on_breaches_changed)
	add_child(_level)
	hud.show_breaches(0, breach_limit)
	set_physics_process(_score != null)
	EventBus.run_started.emit()


func _physics_process(delta: float) -> void:
	# Time without a target shouldn't drain a combo between waves.
	if _level.has_active_targets():
		_score.advance_active_time(delta)


func _on_word_submitted(word: String) -> void:
	if _run_ended or get_tree().paused:
		return
	fire_sound.play()
	var target: Enemy = _level.fire_at_word(word)
	var hit: bool = target != null
	if hit:
		destruction_sound.play()
		if _score != null:
			_score.record_hit(target.base_score, target.word.length())
	else:
		miss_sound.play()
		if _score != null:
			_score.record_miss()
	hud.show_shot_result(hit)


func _on_wave_started(number: int) -> void:
	_wave_number = number
	_refresh_score()


func _refresh_score() -> void:
	if _score != null:
		hud.show_score(_wave_number, _score.points, _score.streak, _score.combo, _score.wpm)


func _on_breaches_changed(count: int) -> void:
	if _run_ended:
		return
	hud.show_breaches(count, breach_limit)
	if breach_limit == 0 or count < breach_limit:
		return
	_run_ended = true
	navigation.hide()
	_level.stop()
	set_physics_process(false)
	if _score == null:
		hud.show_run_over(_wave_number, 0, 0, 0)
	else:
		hud.show_run_over(_wave_number, _score.points, _score.kills, _score.best_streak)


func _on_restart_requested() -> void:
	var result: Error = get_tree().reload_current_scene()
	if result == OK:
		EventBus.run_left.emit()
	else:
		push_error("Could not restart the game scene (%s)." % error_string(result))


func _on_pause_toggle_requested() -> void:
	if _run_ended:
		return
	var paused: bool = not get_tree().paused
	get_tree().paused = paused
	hud.set_typing_paused(paused)
	navigation.visible = not paused
	pause_menu.visible = paused


func _on_menu_requested() -> void:
	var tree: SceneTree = get_tree()
	var result: Error = tree.change_scene_to_file(MAIN_MENU_PATH)
	if result == OK:
		tree.paused = false
		EventBus.run_left.emit()
	else:
		push_error("Could not return to the main menu (%s)." % error_string(result))
