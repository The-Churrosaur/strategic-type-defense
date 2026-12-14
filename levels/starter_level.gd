class_name DefenseLevel
extends Node2D
## Owns the playfield layout, player placement, and enemies for this level.

signal breaches_changed(count: int)
signal wave_started(number: int)

var _breaches: int = 0
var _breach_shake: Tween

@onready var _rest_position: Vector2 = position
@onready var starfield: Node2D = $Starfield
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
	# Let the last breach's shake and explosions finish after the run stops.
	wave_runner.set_physics_process(false)
	starfield.set_process(false)


func _on_enemy_breached() -> void:
	# Clear threats before notifying Game so nearby enemies can't also breach this frame.
	for enemy: Enemy in enemies.get_children():
		enemy.destroy()
	_shake_playfield()
	_breaches += 1
	breaches_changed.emit(_breaches)


func _shake_playfield() -> void:
	if _breach_shake != null:
		_breach_shake.kill()
	position = _rest_position + Vector2(-9, 5)
	_breach_shake = create_tween().set_ignore_time_scale()
	_breach_shake.tween_property(self, "position", _rest_position + Vector2(7, -4), 0.05)
	_breach_shake.tween_property(self, "position", _rest_position + Vector2(-4, 2), 0.05)
	_breach_shake.tween_property(self, "position", _rest_position + Vector2(2, -1), 0.06)
	_breach_shake.tween_property(self, "position", _rest_position, 0.09)
