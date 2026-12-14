extends Control
## Owns the title screen and starts a fresh game scene.

@export var game_scene: PackedScene


func _on_start_button_pressed() -> void:
	var result: Error = get_tree().change_scene_to_packed(game_scene)
	if result != OK:
		push_error("Could not open the game scene (%s)." % error_string(result))
