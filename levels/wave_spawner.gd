class_name WaveSpawner
extends Node
## Instantiates enemies and assigns a word that is unique on screen.

signal enemy_breached

@export var enemy_scene: PackedScene
@export var recovery_pickup_scene: PackedScene
@export var enemy_container: Node2D
@export var word_bank: WordBank
@export var max_active_enemies: int = 6
@export var spawn_left: float = 92.0
@export var spawn_right: float = 708.0
@export var spawn_y: float = 88.0

var _defense_y: float
var _draw_piles: Dictionary[Vector2i, Array] = {}


func setup(defense_y: float) -> void:
	_defense_y = defense_y
	_draw_piles.clear()


func has_active_enemies() -> bool:
	for enemy: Enemy in enemy_container.get_children():
		if enemy.active and not enemy.is_recovery_pickup:
			return true
	return false


func spawn(cue: SpawnCue) -> void:
	var active_words: Array[String] = []
	var enemy_count: int = 0
	for enemy: Enemy in enemy_container.get_children():
		if enemy.active:
			active_words.append(enemy.word)
			if not enemy.is_recovery_pickup:
				enemy_count += 1
	if enemy_count >= max_active_enemies:
		return

	var word: String = cue.exact_word.strip_edges().to_lower()
	if word.is_empty():
		word = _draw_word(Vector2i(cue.min_word_length, cue.max_word_length), active_words)
	if word.is_empty() or word in active_words:
		return
	_add_enemy(enemy_scene, word, cue.lane, cue.fall_speed_multiplier)


func spawn_recovery_pickup() -> void:
	var candidates: Array[String] = []
	var active_words: Array[String] = []
	for enemy: Enemy in enemy_container.get_children():
		if enemy.active:
			active_words.append(enemy.word)
	for word in word_bank.words_for_length(3):
		if word not in active_words:
			candidates.append(word)
	if not candidates.is_empty():
		_add_enemy(recovery_pickup_scene, candidates.pick_random(), SpawnCue.Lane.RANDOM, 1.0)


func retire_recovery_pickup() -> void:
	for enemy: Enemy in enemy_container.get_children():
		if enemy.active and enemy.is_recovery_pickup:
			enemy.active = false
			enemy.queue_free()


func _add_enemy(scene: PackedScene, word: String, lane: SpawnCue.Lane, speed: float) -> void:
	var enemy: Enemy = scene.instantiate()
	enemy.word = word
	enemy.fall_speed *= speed
	enemy.defense_y = _defense_y
	enemy.position = Vector2(_lane_position(lane), spawn_y)
	enemy.breached.connect(enemy_breached.emit)
	enemy_container.add_child(enemy)


func _draw_word(lengths: Vector2i, active_words: Array[String]) -> String:
	if not _draw_piles.has(lengths) or _draw_piles[lengths].is_empty():
		var new_pile: Array[String] = []
		for length in range(lengths.x, lengths.y + 1):
			new_pile.append_array(word_bank.words_for_length(length))
		new_pile.shuffle()
		_draw_piles[lengths] = new_pile
	var pile: Array[String] = _draw_piles[lengths]
	for index in range(pile.size()):
		var word: String = pile[index]
		if word not in active_words:
			pile.remove_at(index)
			return word
	return ""


func _lane_position(lane: SpawnCue.Lane) -> float:
	match lane:
		SpawnCue.Lane.LEFT: return spawn_left
		SpawnCue.Lane.CENTER: return (spawn_left + spawn_right) * 0.5
		SpawnCue.Lane.RIGHT: return spawn_right
		_: return randf_range(spawn_left, spawn_right)
