extends CanvasLayer
## Presents pause controls and routes the pause action while the run is frozen.

signal toggle_requested
signal menu_requested

@onready var resume_button: Button = %Resume
@onready var back_to_menu_button: Button = %BackToMenu


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		toggle_requested.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or get_viewport().gui_get_focus_owner() != null:
		return
	if event.is_action_pressed(&"ui_focus_prev", false, true):
		back_to_menu_button.grab_focus()
	elif event.is_action_pressed(&"ui_focus_next", false, true):
		resume_button.grab_focus()
	else:
		return
	get_viewport().set_input_as_handled()


func _on_resume_pressed() -> void:
	toggle_requested.emit()


func _on_menu_pressed() -> void:
	menu_requested.emit()
