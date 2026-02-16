extends Node
## Manages the quiz queue, current question, grading, and evil re-queue.

var quiz_queue: QuizQueue = QuizQueue.new()
var current_question: QuizData = null
var player_answers: Dictionary = {}  # peer_id -> String
var use_backend: bool = false  # Toggle for offline/online mode

# Hardcoded sample quiz for Phase 1 testing
var _sample_questions: Array[QuizData] = []


func _ready() -> void:
	_create_sample_quiz()
	quiz_queue.load_quiz_set(_sample_questions)


func _create_sample_quiz() -> void:
	_sample_questions = [
		_make_q("q1", "대한민국의 수도는?", ["서울", "서울특별시", "Seoul"], "한국의 중심 도시", 1),
		_make_q("q2", "물의 화학식은?", ["H2O", "h2o"], "수소 2개 + 산소 1개", 1),
		_make_q("q3", "지구에서 가장 큰 대양은?", ["태평양", "Pacific", "Pacific Ocean"], "Earth's largest body of water", 2),
		_make_q("q4", "1 + 1 = ?", ["2", "이", "two"], "기본 수학", 1),
		_make_q("q5", "세종대왕이 만든 문자는?", ["한글", "훈민정음", "Hangul"], "1443년에 창제", 2),
		_make_q("q6", "빛의 속도는 초속 약 몇 km?", ["30만", "300000", "3십만"], "우주에서 가장 빠른 속도", 3),
		_make_q("q7", "DNA의 이중나선 구조를 발견한 과학자는?", ["왓슨", "크릭", "Watson", "Crick", "왓슨과 크릭"], "1953년 발견", 3),
		_make_q("q8", "대한민국의 국화(國花)는?", ["무궁화", "Rose of Sharon"], "영원히 피고 또 피는 꽃", 2),
		_make_q("q9", "파이(π)의 소수점 둘째 자리까지의 값은?", ["3.14", "삼점일사"], "원주율", 2),
		_make_q("q10", "광합성에 필요한 기체는?", ["이산화탄소", "CO2", "co2"], "식물이 흡수하는 기체", 2),
	]


func _make_q(id: String, text: String, answers: Array, hint: String, diff: int) -> QuizData:
	var q := QuizData.new()
	q.question_id = id
	q.question_text = text
	q.correct_answers = PackedStringArray(answers)
	q.hint = hint
	q.difficulty = diff
	return q


func present_next_question() -> void:
	current_question = quiz_queue.get_next_question()
	if current_question:
		player_answers.clear()
		EventBus.quiz_question_presented.emit(current_question)
		EventBus.quiz_queue_updated.emit(quiz_queue.remaining_count())
	else:
		# No more questions — round complete
		EventBus.round_ended.emit(GameManager.alive_players)


func submit_answer(peer_id: int, answer: String) -> void:
	if player_answers.has(peer_id):
		return  # Already answered
	player_answers[peer_id] = answer
	EventBus.quiz_answer_submitted.emit(peer_id, answer)
	_grade_answer(peer_id, answer)


func _grade_answer(peer_id: int, answer: String) -> void:
	# Phase 1: local string matching
	var result := GradingResult.new()

	if answer.strip_edges().is_empty():
		result.verdict = "wrong"
		result.message = "시간 초과! 답도 안 적다니... 날아가라!"
		result.score_delta = 0
		quiz_queue.requeue_wrong_answer(current_question)
	elif _is_correct(answer, current_question.correct_answers):
		result.verdict = "correct"
		result.message = "핵심은 맞췄네. 통과."
		result.score_delta = 100
	else:
		result.verdict = "wrong"
		result.message = "이걸 틀려? 날아가라! 정답: %s" % current_question.correct_answers[0]
		result.score_delta = 0
		quiz_queue.requeue_wrong_answer(current_question)

	EventBus.quiz_grading_complete.emit(peer_id, result)


func _is_correct(answer: String, correct_answers: PackedStringArray) -> bool:
	var normalized := answer.strip_edges().to_lower()
	for correct in correct_answers:
		var norm_correct := correct.strip_edges().to_lower()
		if normalized == norm_correct:
			return true
		# Fuzzy: check if input contains the full correct answer or vice versa
		if normalized.length() >= 2 and (norm_correct.contains(normalized) or normalized.contains(norm_correct)):
			return true
	return false


func reset() -> void:
	current_question = null
	player_answers.clear()
	quiz_queue = QuizQueue.new()
	_create_sample_quiz()
	quiz_queue.load_quiz_set(_sample_questions)
