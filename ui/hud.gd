extends CanvasLayer
## Presents typing progress and run status to the player.

signal word_submitted(word: String)
signal restart_requested

@onready var typing_box: LineEdit = %TypingBox
@onready var shot_feedback: Label = %ShotFeedback
@onready var miss_feedback: Label = %MissFeedback
@onready var breach_count: Label = %BreachCount
@onready var feedback_timer: Timer = $FeedbackTimer
@onready var score_display: Label = %ScoreDisplay
@onready var run_over_panel: PanelContainer = %RunOverPanel
@onready var run_summary: Label = %RunSummary
@onready var retry_button: Button = %RetryButton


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


func show_breaches(count: int, limit: int = 0) -> void:
	breach_count.text = "Breaches  %d / %d" % [count, limit] if limit > 0 else "Breaches  %d" % count


func show_score(wave: int, points: int, streak: int, combo: float, wpm: float) -> void:
	score_display.text = "Wave %d     Score %d     Streak %d     ×%s     %d WPM" % [
		wave, points, streak, str(combo), floori(wpm),
	]
	score_display.show()


func show_run_over(wave: int, points: int, kills: int, best_streak: int) -> void:
	typing_box.editable = false
	typing_box.clear()
	typing_box.release_focus()
	feedback_timer.stop()
	_on_feedback_timer_timeout()
	run_summary.text = "Score %d\nWave %d   ·   %d destroyed   ·   Best streak %d" % [points, wave, kills, best_streak]
	run_over_panel.show()
	retry_button.grab_focus()


func _on_retry_button_pressed() -> void:
	restart_requested.emit()


func _on_feedback_timer_timeout() -> void:
	shot_feedback.text = ""
	miss_feedback.hide()
