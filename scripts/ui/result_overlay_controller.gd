extends CanvasLayer
## Full-screen result overlay showing PASS/FAIL/ENTERTAINMENT captions.

@onready var caption_label: Label = %CaptionLabel
@onready var bg_panel: Panel = %BackgroundPanel
@onready var anim_player: AnimationPlayer = %AnimPlayer

var _hide_timer: float = 0.0
var _last_verdict: String = ""


func _ready() -> void:
	EventBus.quiz_grading_complete.connect(_on_grading_complete)
	_set_visible(false)


func _process(delta: float) -> void:
	if _hide_timer > 0:
		_hide_timer -= delta
		if _hide_timer <= 0:
			_set_visible(false)
			# Only auto-advance for correct/entertainment.
			# Wrong answer flow is handled by flying_chair_stage after recovery.
			if _last_verdict in ["correct", "entertainment"]:
				await get_tree().create_timer(0.5).timeout
				QuizManager.present_next_question()


func _on_grading_complete(_peer_id: int, result: Resource) -> void:
	var grading: GradingResult = result as GradingResult
	if not grading:
		return

	_last_verdict = grading.verdict

	match grading.verdict:
		"correct":
			_show_caption(grading.message, Color(0.2, 0.9, 0.3), 2.0)
		"entertainment":
			_show_caption(grading.message, Color(1.0, 0.9, 0.2), 2.5)
		"wrong":
			_show_caption(grading.message, Color(1.0, 0.15, 0.15), 3.0)


func _show_caption(text: String, color: Color, duration: float) -> void:
	caption_label.text = text
	caption_label.add_theme_color_override("font_color", color)

	# Animate background alpha
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.7)
	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	bg_panel.add_theme_stylebox_override("panel", style)

	_set_visible(true)

	# Scale-in animation
	caption_label.scale = Vector2(0.3, 0.3)
	caption_label.pivot_offset = caption_label.size / 2.0
	var tween := create_tween()
	tween.tween_property(caption_label, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	_hide_timer = duration


func _set_visible(vis: bool) -> void:
	if caption_label:
		caption_label.visible = vis
	if bg_panel:
		bg_panel.visible = vis
