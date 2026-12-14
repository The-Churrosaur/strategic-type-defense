class_name DefenseLevel
extends Node2D
## Owns the playfield layout, player placement, and enemies for this level.

signal breaches_changed(count: int)
signal wave_started(number: int)

var _breaches: int = 0

@onready var enemies: Node2D = $Enemies
@onready var wave_spawner: WaveSpawner = $WaveSpawner
@onready var wave_runner: WaveRunner = $WaveRunner
@onready var player_controller: Node = $PlayerController
@onready var defense_line: Line2D = $DefenseLine


func _ready() -> void:
	wave_spawner.setup(defense_line.position.y)
	wave_runner.wave_started.connect(wave_started.emit)
	wave_runner.start()


func fire_at_word(word: String) -> Enemy:
	for enemy: Enemy in enemies.get_children():
		if enemy.active and enemy.word == word:
			player_controller.fire(enemy)
			enemy.destroy()
			return enemy
	player_controller.fire(null)
	return null


func has_active_targets() -> bool:
	return wave_spawner.has_active_enemies()


func stop() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


func _on_enemy_breached() -> void:
	_breaches += 1
	breaches_changed.emit(_breaches)
