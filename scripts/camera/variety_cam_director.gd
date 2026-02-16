extends Node
class_name VarietyCamDirector
## Automatic camera direction for dramatic moments, mimicking K-variety show style.

enum DirectingMode {
	FOLLOW_PLAYER,
	LAUNCH_TRACKING,
	SLOW_MO_CLOSEUP,
	SPLAT_REACTION,
	WINNER_CELEBRATION,
}

var game_camera: GameCamera = null
var current_mode: DirectingMode = DirectingMode.FOLLOW_PLAYER
var is_directing: bool = false


func setup(camera: GameCamera) -> void:
	game_camera = camera
	EventBus.player_launched.connect(_on_player_launched)
	EventBus.player_landed_in_pool.connect(_on_pool_landing)
	EventBus.round_ended.connect(_on_round_ended)


func _on_player_launched(peer_id: int, _force: Vector3) -> void:
	if not game_camera:
		return
	is_directing = true
	current_mode = DirectingMode.LAUNCH_TRACKING
	# Camera tracking is handled by GameCamera._on_player_launched


func _on_pool_landing(_peer_id: int) -> void:
	current_mode = DirectingMode.SPLAT_REACTION
	# GameCamera handles the hold-and-return


func _on_round_ended(_survivors: Array) -> void:
	current_mode = DirectingMode.WINNER_CELEBRATION
	is_directing = false
