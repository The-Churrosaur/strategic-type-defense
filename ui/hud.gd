extends CanvasLayer
## Presents typing progress and run status to the player.

signal word_submitted(word: String)
signal restart_requested
signal menu_requested

@onready var typing_box: LineEdit = %TypingBox
@onready var shot_feedback: Label = %ShotFeedback
@onready var miss_feedback: Label = %MissFeedback
@onready var breach_count: Label = %BreachCount
@onready var recovery_status: Label = %RecoveryStatus
@onready var feedback_timer: Timer = $FeedbackTimer
@onready var score_display: Label = %ScoreDisplay
@onready var run_over_panel: PanelContainer = %RunOverPanel
@onready var run_summary: Label = %RunSummary
@onready var retry_button: Button = %RetryButton
@onready var back_to_menu_button: Button = %BackToMenu


func _ready() -> void:
	typing_box.grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if not run_over_panel.visible or get_viewport().gui_get_focus_owner() != null:
		return
	# Wait for deliberate keyboard navigation so Space cannot retry as the run ends.
	if event.is_action_pressed(&"ui_focus_prev", false, true):
		back_to_menu_button.grab_focus()
	elif event.is_action_pressed(&"ui_focus_next", false, true):
		retry_button.grab_focus()
	else:
		return
	get_viewport().set_input_as_handled()


func set_typing_paused(paused: bool) -> void:
	if paused:
		typing_box.release_focus()
		typing_box.focus_mode = Control.FOCUS_NONE
	else:
		typing_box.focus_mode = Control.FOCUS_ALL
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


func show_recovery(charges: int, capacity: int, seconds_left: float) -> void:
	var text: String = "Bullet time [Tab]  %d / %d" % [charges, capacity]
	if seconds_left > 0.0:
		text += "   %.1fs" % seconds_left
	recovery_status.text = text


func show_score(wave: int, points: int, streak: int, combo: float, wpm: float) -> void:
	score_display.text = "Wave %d     Score %d     Streak %d     ×%s     %d WPM" % [
		wave, points, streak, str(combo), floori(wpm),
	]
	score_display.show()


func show_run_over(wave: int, points: int, kills: int, best_streak: int) -> void:
	recovery_status.hide()
	typing_box.editable = false
	typing_box.clear()
	set_typing_paused(true)
	feedback_timer.stop()
	_on_feedback_timer_timeout()
	run_summary.text = "Score %d\nWave %d   ·   %d destroyed   ·   Best streak %d" % [points, wave, kills, best_streak]
	run_over_panel.show()


func _on_retry_button_pressed() -> void:
	restart_requested.emit()


func _on_back_to_menu_pressed() -> void:
	menu_requested.emit()


func _on_feedback_timer_timeout() -> void:
	shot_feedback.text = ""
	miss_feedback.hide()
