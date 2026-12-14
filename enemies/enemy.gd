class_name Enemy
extends Node2D
## Owns an individual threat's movement, typing target, and resolution.

signal breached

@export var fall_speed: float = 30.0
@export_range(0, 1000, 1, "or_greater") var base_score: int = 100

var word: String
var defense_y: float
var active: bool = true

@onready var word_label: Label = $WordLabel


func _ready() -> void:
	word_label.text = word


func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta
	if position.y >= defense_y:
		active = false
		set_physics_process(false)
		breached.emit()
		queue_free()


func destroy() -> void:
	# Resolve the enemy before the fade so it can neither be targeted nor breach.
	active = false
	set_physics_process(false)
	var fade: Tween = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.16)
	fade.tween_callback(queue_free)
