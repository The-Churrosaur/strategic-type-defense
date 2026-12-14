extends CanvasLayer
## Presents typing progress and run status to the player.

signal word_submitted(word: String)

@onready var typing_box: LineEdit = %TypingBox
@onready var shot_feedback: Label = %ShotFeedback
@onready var miss_feedback: Label = %MissFeedback
@onready var breach_count: Label = %BreachCount
@onready var feedback_timer: Timer = $FeedbackTimer


func _ready() -> void:
	typing_box.grab_focus()


func _on_typing_box_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		# Consume repeats too, so holding Space doesn't insert blanks.
		typing_box.accept_event()
		if not event.echo:
			_submit_word(typing_box.text)


func _submit_word(word: String) -> void:
	if word.is_empty():
		return
	typing_box.clear()
	word_submitted.emit(word.to_lower())


func show_shot_result(hit: bool) -> void:
	shot_feedback.text = "HIT" if hit else ""
	miss_feedback.visible = not hit
	feedback_timer.start()


func show_breaches(count: int) -> void:
	breach_count.text = "Breaches  %d" % count


func _on_feedback_timer_timeout() -> void:
	shot_feedback.text = ""
	miss_feedback.hide()
