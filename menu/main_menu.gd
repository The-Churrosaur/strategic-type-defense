extends Control
## Owns the title screen and starts a fresh game scene.

@export var game_scene: PackedScene
@export var endless_scene: PackedScene


func _on_start_button_pressed() -> void:
	_open_game(game_scene)


func _on_endless_button_pressed() -> void:
	_open_game(endless_scene)


func _open_game(scene: PackedScene) -> void:
	var result: Error = get_tree().change_scene_to_packed(scene)
	if result != OK:
		push_error("Could not open the game scene (%s)." % error_string(result))
