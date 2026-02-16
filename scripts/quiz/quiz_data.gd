extends Resource
class_name QuizData
## A single quiz question with metadata.

@export var question_id: String = ""
@export var question_text: String = ""
@export var correct_answers: PackedStringArray = []
@export var hint: String = ""
@export var difficulty: int = 1  # 1-5
@export var source_text: String = ""
