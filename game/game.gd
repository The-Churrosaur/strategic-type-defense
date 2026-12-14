extends Node
## Owns the active level and the flow into and out of a run.

const MAIN_MENU_PATH: String = "res://menu/main_menu.tscn"

@onready var level: Node2D = $Level
@onready var hud: CanvasLayer = $HUD
@onready var fire_sound: AudioStreamPlayer = $FireSound
@onready var destruction_sound: AudioStreamPlayer = $DestructionSound
@onready var miss_sound: AudioStreamPlayer = $MissSound


func _ready() -> void:
	EventBus.run_started.emit()


func _on_word_submitted(word: String) -> void:
	fire_sound.play()
	var hit: bool = level.fire_at_word(word)
	if hit:
		destruction_sound.play()
	else:
		miss_sound.play()
	hud.show_shot_result(hit)


func _on_menu_button_pressed() -> void:
	var result: Error = get_tree().change_scene_to_file(MAIN_MENU_PATH)
	if result == OK:
		EventBus.run_left.emit()
	else:
		push_error("Could not return to the main menu (%s)." % error_string(result))
