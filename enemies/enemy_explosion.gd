class_name EnemyExplosion
extends Node2D

signal finished

var _effects_remaining: int = 0

@onready var debris: CPUParticles2D = $CPUParticles2D
@onready var flash: AnimatedSprite2D = $AnimatedSprite2D


func play() -> void:
	_effects_remaining = 2
	flash.show()
	flash.play()
	debris.restart()


func _on_flash_finished() -> void:
	flash.hide()
	_on_effect_finished()


func _on_effect_finished() -> void:
	_effects_remaining -= 1
	if _effects_remaining == 0:
		finished.emit()
