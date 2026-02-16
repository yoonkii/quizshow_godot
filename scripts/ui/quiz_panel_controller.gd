extends Control
## Quiz panel UI: shows question, accepts typed answer, displays timer.

@onready var question_label: RichTextLabel = %QuestionLabel
@onready var answer_input: LineEdit = %AnswerInput
@onready var submit_button: Button = %SubmitButton
@onready var timer_bar: ProgressBar = %TimerBar
@onready var remaining_label: Label = %RemainingLabel

var answer_time_limit: float = 30.0
var time_remaining: float = 0.0
var is_active: bool = false


func _ready() -> void:
	EventBus.quiz_question_presented.connect(_on_question_presented)
	EventBus.quiz_grading_complete.connect(_on_grading_complete)
	EventBus.quiz_queue_updated.connect(_on_queue_updated)
	submit_button.pressed.connect(_on_submit_pressed)
	answer_input.text_submitted.connect(_on_answer_text_submitted)
	visible = false


func _process(delta: float) -> void:
	if not is_active:
		return
	if time_remaining > 0:
		time_remaining -= delta
		timer_bar.value = (time_remaining / answer_time_limit) * 100.0
		if time_remaining <= 0:
			_on_time_expired()


func _on_question_presented(question: QuizData) -> void:
	question_label.text = "[center][font_size=28]%s[/font_size][/center]" % question.question_text
	answer_input.text = ""
	answer_input.editable = true
	submit_button.disabled = false
	time_remaining = answer_time_limit
	timer_bar.value = 100.0
	is_active = true
	visible = true
	# Grab focus with small delay to ensure UI is ready
	await get_tree().create_timer(0.1).timeout
	answer_input.grab_focus()


func _on_submit_pressed() -> void:
	_submit_current_answer()


func _on_answer_text_submitted(_text: String) -> void:
	_submit_current_answer()


func _submit_current_answer() -> void:
	var answer := answer_input.text.strip_edges()
	if answer.is_empty():
		return
	answer_input.editable = false
	submit_button.disabled = true
	is_active = false
	QuizManager.submit_answer(1, answer)  # peer_id=1 for single player


func _on_time_expired() -> void:
	is_active = false
	answer_input.editable = false
	submit_button.disabled = true
	QuizManager.submit_answer(1, "")  # Empty = auto-wrong


func _on_grading_complete(_peer_id: int, _result: Resource) -> void:
	# Hide quiz panel after grading; next question will re-show it
	visible = false


func _on_queue_updated(remaining: int) -> void:
	if remaining_label:
		remaining_label.text = "남은 문제: %d" % remaining
