extends Node
## Owns wave timing and instantiation of enemies for a level.

signal enemy_breached

@export var enemy_scene: PackedScene
@export var enemy_container: Node2D
@export var word_bank: WordBank
@export var spawn_interval: float = 2.4
@export var max_active_enemies: int = 6
@export var spawn_left: float = 92.0
@export var spawn_right: float = 708.0
@export var spawn_y: float = 88.0

var _defense_y: float
var _word_pool: Array[String] = []
var _remaining_words: Array[String] = []

@onready var spawn_timer: Timer = $SpawnTimer


func start(defense_y: float) -> void:
	_defense_y = defense_y
	_word_pool.assign(word_bank.three_letters + word_bank.four_letters + word_bank.five_letters)
	_remaining_words.clear()
	_spawn_enemy()
	spawn_timer.start(spawn_interval)


func _spawn_enemy() -> void:
	var active_words: Array[String] = []
	for enemy: Enemy in enemy_container.get_children():
		if enemy.active:
			active_words.append(enemy.word)
	if active_words.size() >= max_active_enemies:
		return

	# Draw from a shuffled copy to cycle through the pool without changing the resource.
	if _remaining_words.is_empty():
		_remaining_words = _word_pool.duplicate()
		_remaining_words.shuffle()
	for index in range(_remaining_words.size()):
		var word: String = _remaining_words[index]
		if word in active_words:
			# Leave the word in the pool for a later spawn so each target is unambiguous.
			continue
		_remaining_words.remove_at(index)
		var enemy: Enemy = enemy_scene.instantiate()
		enemy.word = word
		enemy.defense_y = _defense_y
		enemy.position = Vector2(randf_range(spawn_left, spawn_right), spawn_y)
		enemy.breached.connect(enemy_breached.emit)
		enemy_container.add_child(enemy)
		return
