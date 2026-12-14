class_name Enemy
extends Node2D
## Owns an individual threat's movement, typing target, and resolution.

signal breached

@export var fall_speed: float = 30.0
@export_range(0, 1000, 1, "or_greater") var base_score: int = 100
@export var is_recovery_pickup: bool = false

var word: String
var defense_y: float
var active: bool = true

@onready var visuals: Node2D = $Visuals
@onready var word_label: Label = %WordLabel
@onready var explosion: EnemyExplosion = $EnemyExplosion


func _ready() -> void:
	word_label.text = word


func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	if position.y >= defense_y:
		if is_recovery_pickup:
			active = false
			set_physics_process(false)
			queue_free()
		else:
			destroy()
			breached.emit()


func destroy() -> void:
	if not active:
		return
	# Resolve the enemy immediately while its visuals finish playing.
	active = false
	set_physics_process(false)
	var fade: Tween = create_tween()
	fade.tween_property(visuals, "modulate:a", 0.0, 0.16)
	explosion.finished.connect(queue_free, CONNECT_ONE_SHOT)
	explosion.play()
