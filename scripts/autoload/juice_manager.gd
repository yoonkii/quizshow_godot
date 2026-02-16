extends Node
## Controls hit-stop, slow-motion, and screen effects for game juice.

var _is_hit_stopping: bool = false
var _is_slow_mo: bool = false

func _ready() -> void:
	EventBus.hit_stop_requested.connect(do_hit_stop)
	EventBus.slow_motion_requested.connect(do_slow_motion)
	EventBus.quiz_grading_complete.connect(_on_grading_complete)


func do_hit_stop(duration: float) -> void:
	if _is_hit_stopping:
		return
	_is_hit_stopping = true
	Engine.time_scale = 0.0
	# process_always=true so timer works even at time_scale 0
	await get_tree().create_timer(duration, true, false, true).timeout
	if not _is_slow_mo:
		Engine.time_scale = 1.0
	_is_hit_stopping = false


func do_slow_motion(time_scale: float, duration: float) -> void:
	_is_slow_mo = true
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	# Ease back to normal
	var tween := create_tween()
	tween.tween_method(
		func(val: float): Engine.time_scale = val,
		Engine.time_scale, 1.0, 0.4
	)
	await tween.finished
	_is_slow_mo = false


func do_wrong_answer_sequence(peer_id: int) -> void:
	# Full "wrong answer punishment" juice chain:
	# 1. Hit-stop (0.15s freeze)
	do_hit_stop(0.15)
	await get_tree().create_timer(0.15, true, false, true).timeout
	# 2. Camera shake
	EventBus.camera_shake_requested.emit(0.8, 0.5)
	# 3. Slow-motion (1/10 speed for 1.5s)
	do_slow_motion(0.1, 1.5)


func _on_grading_complete(peer_id: int, result: Resource) -> void:
	if result.verdict == "wrong":
		do_wrong_answer_sequence(peer_id)
