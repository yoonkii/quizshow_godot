extends RefCounted
class_name QuizQueue
## FIFO quiz queue with evil re-queue for wrong answers.
## Wrong answers re-enter the queue so the player must learn them.

var _queue: Array[QuizData] = []
var _evil_requeue: Array[QuizData] = []
var _question_counter: int = 0
var _evil_interval: int = 3  # Pull from evil queue every N questions


func load_quiz_set(questions: Array[QuizData]) -> void:
	_queue = questions.duplicate()
	_evil_requeue.clear()
	_question_counter = 0


func get_next_question() -> QuizData:
	# Every _evil_interval questions, interleave from the evil queue
	if not _evil_requeue.is_empty() and _question_counter > 0 and _question_counter % _evil_interval == 0:
		_question_counter += 1
		return _evil_requeue.pop_front()

	if _queue.is_empty():
		if _evil_requeue.is_empty():
			return null  # All questions done
		_question_counter += 1
		return _evil_requeue.pop_front()

	_question_counter += 1
	return _queue.pop_front()


func requeue_wrong_answer(question: QuizData) -> void:
	_evil_requeue.push_back(question)


func is_empty() -> bool:
	return _queue.is_empty() and _evil_requeue.is_empty()


func remaining_count() -> int:
	return _queue.size() + _evil_requeue.size()
