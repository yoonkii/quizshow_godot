extends Node
## Top-level game state machine. Manages round progression and player roster.

enum GameState {
	MENU,
	LOBBY,
	LOADING,
	PLAYING,
	ROUND_END,
	RESULTS,
}

var current_state: GameState = GameState.MENU
var player_scores: Dictionary = {}  # peer_id -> int
var alive_players: Array[int] = []  # peer_ids of surviving players
var current_round: int = 0
var total_rounds: int = 4

var stage_order: Array[String] = [
	"flying_chair",
	"truth_door",
	"collapsing_ark",
	"hot_potato",
]
var current_stage_index: int = 0

func _ready() -> void:
	EventBus.player_eliminated.connect(_on_player_eliminated)
	EventBus.round_ended.connect(_on_round_ended)
	EventBus.match_complete.connect(_on_match_complete)


func transition_to(new_state: GameState) -> void:
	var old_state := current_state
	current_state = new_state
	_on_state_entered(new_state, old_state)


func _on_state_entered(state: GameState, _prev: GameState) -> void:
	match state:
		GameState.PLAYING:
			current_round += 1
			EventBus.round_started.emit(current_round)
		GameState.ROUND_END:
			pass
		GameState.RESULTS:
			EventBus.match_complete.emit(_build_final_rankings())


func register_player(peer_id: int) -> void:
	player_scores[peer_id] = 0
	alive_players.append(peer_id)


func update_score(peer_id: int, delta: int) -> void:
	player_scores[peer_id] = player_scores.get(peer_id, 0) + delta
	EventBus.scoreboard_updated.emit(player_scores)


func _on_player_eliminated(peer_id: int) -> void:
	alive_players.erase(peer_id)
	if alive_players.size() <= 1:
		EventBus.round_ended.emit(alive_players)


func _on_round_ended(_survivors: Array) -> void:
	transition_to(GameState.ROUND_END)


func _on_match_complete(_rankings: Array) -> void:
	transition_to(GameState.RESULTS)


func _build_final_rankings() -> Array:
	var rankings: Array = []
	for peer_id in player_scores:
		rankings.append({
			"peer_id": peer_id,
			"score": player_scores[peer_id],
			"alive": peer_id in alive_players,
		})
	rankings.sort_custom(func(a, b): return a["score"] > b["score"])
	return rankings


func get_current_stage_id() -> String:
	return stage_order[current_stage_index % stage_order.size()]


func advance_stage() -> void:
	current_stage_index = (current_stage_index + 1) % stage_order.size()


func reset_game() -> void:
	current_state = GameState.MENU
	player_scores.clear()
	alive_players.clear()
	current_round = 0
	current_stage_index = 0
