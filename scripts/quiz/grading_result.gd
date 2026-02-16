extends Resource
class_name GradingResult
## Result of grading a player's answer.

@export var verdict: String = ""  # "correct", "wrong", "entertainment"
@export var message: String = ""  # AI commentary text
@export var score_delta: int = 0
@export var entertainment_score: float = 0.0
@export var explanation: String = ""
@export var is_first_correct: bool = false


static func create(p_verdict: String, p_message: String, p_score: int = 0) -> GradingResult:
	var r := GradingResult.new()
	r.verdict = p_verdict
	r.message = p_message
	r.score_delta = p_score
	return r
