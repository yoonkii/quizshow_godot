extends StageBase
class_name FlyingChairStage
## Flying Chair Quiz round orchestrator.
## Players sit in chairs, answer questions, wrong answers trigger chair ejection.

enum RoundPhase {
	INTRO,
	QUESTION,
	ANSWERING,
	JUDGING,
	PUNISHMENT,
	NEXT_QUESTION,
	ROUND_COMPLETE,
}

var chairs: Array[FlyingChairController] = []
var current_phase: RoundPhase = RoundPhase.INTRO
var _question_delay: float = 2.0
var _player: PlayerCharacter = null


func _ready() -> void:
	stage_name = "flying_chair"
	stage_description = "플라잉 체어 장학퀴즈"

	EventBus.quiz_grading_complete.connect(_on_grading_complete)
	EventBus.player_landed_in_pool.connect(_on_player_landed_in_pool)

	# Gather chairs
	for child in $ChairRow.get_children():
		if child is FlyingChairController:
			chairs.append(child)
			child.chair_index = chairs.size() - 1

	# Spawn player and start flow
	_spawn_player()
	await get_tree().create_timer(1.0).timeout
	_start_quiz_flow()


func _spawn_player() -> void:
	var player_scene := preload("res://scenes/player/player_character.tscn")
	_player = player_scene.instantiate()
	_player.add_to_group("players")
	add_child(_player)

	# Register in game manager
	GameManager.register_player(_player.player_data.peer_id)

	# Position player in front of first chair
	if chairs.size() > 0:
		_player.global_position = chairs[0].global_position + Vector3(0, 0, 2)

	# Set camera to follow player
	var cam: GameCamera = get_node_or_null("GameCamera")
	if cam:
		cam.follow_target = _player


func _start_quiz_flow() -> void:
	current_phase = RoundPhase.INTRO
	# Auto-seat the player in the first available chair
	if _player and chairs.size() > 0:
		chairs[0].seat_player(_player)
		_player.state_machine.transition_to(PlayerStateMachine.State.ANSWERING)

	await get_tree().create_timer(0.5).timeout
	current_phase = RoundPhase.QUESTION
	QuizManager.present_next_question()
	current_phase = RoundPhase.ANSWERING


func _on_grading_complete(peer_id: int, result: Resource) -> void:
	var grading: GradingResult = result as GradingResult
	if not grading:
		return

	match grading.verdict:
		"correct":
			_handle_correct(peer_id, grading)
		"entertainment":
			_handle_entertainment(peer_id, grading)
		"wrong":
			_handle_wrong(peer_id, grading)


func _handle_correct(_peer_id: int, result: GradingResult) -> void:
	current_phase = RoundPhase.JUDGING
	GameManager.update_score(1, result.score_delta)
	# Player stays seated, wait for overlay then next question


func _handle_entertainment(_peer_id: int, result: GradingResult) -> void:
	current_phase = RoundPhase.JUDGING
	GameManager.update_score(1, result.score_delta)
	# Player survives with entertainment bonus


func _handle_wrong(_peer_id: int, result: GradingResult) -> void:
	current_phase = RoundPhase.PUNISHMENT

	# Find the chair this player is in and eject them
	for chair in chairs:
		if chair.seated_player == _player:
			chair.eject_player()
			break


func _on_player_landed_in_pool(peer_id: int) -> void:
	# After landing, wait then re-seat and continue
	await get_tree().create_timer(2.0).timeout

	if _player and _player.ragdoll_ctrl:
		if _player.ragdoll_ctrl.is_ragdolling:
			_player.ragdoll_ctrl.disable_ragdoll()

	_player.state_machine.transition_to(PlayerStateMachine.State.IDLE)

	# Re-position player and re-seat
	if chairs.size() > 0:
		_player.global_position = chairs[0].global_position + Vector3(0, 0, 2)
		await get_tree().create_timer(0.5).timeout
		chairs[0].reset()
		chairs[0].seat_player(_player)
		_player.state_machine.transition_to(PlayerStateMachine.State.ANSWERING)

	current_phase = RoundPhase.NEXT_QUESTION
	# For wrong answers, the stage owns "next question" timing (overlay skips it)
	await get_tree().create_timer(0.5).timeout
	QuizManager.present_next_question()
	current_phase = RoundPhase.ANSWERING
