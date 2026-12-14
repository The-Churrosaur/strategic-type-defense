extends Node2D
## Owns the playfield layout, player placement, and enemies for this level.

signal breaches_changed(count: int)

var _breaches: int = 0

@onready var enemies: Node2D = $Enemies
@onready var wave_spawner: Node = $WaveSpawner
@onready var player_controller: Node = $PlayerController
@onready var defense_line: Line2D = $DefenseLine


func _ready() -> void:
	wave_spawner.start(defense_line.position.y)


func fire_at_word(word: String) -> bool:
	for enemy: Enemy in enemies.get_children():
		if enemy.active and enemy.word == word:
			# Capture the target position for the shot before resolving the enemy.
			player_controller.fire(enemy)
			enemy.destroy()
			return true
	player_controller.fire(null)
	return false


func _on_enemy_breached() -> void:
	_breaches += 1
	breaches_changed.emit(_breaches)
