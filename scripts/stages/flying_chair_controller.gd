extends Node3D
class_name FlyingChairController
## Individual chair with seat/eject/launch mechanics.

@export var launch_force_up: float = 80.0
@export var launch_force_back: float = 150.0
@export var eject_rotation_speed: float = 720.0

var seated_player: PlayerCharacter = null
var is_occupied: bool = false
var chair_index: int = 0


func _ready() -> void:
	add_to_group("chairs")


func seat_player(player: PlayerCharacter) -> void:
	if is_occupied:
		return
	seated_player = player
	is_occupied = true
	player.seat_in_chair(self)


func eject_player() -> void:
	if not is_occupied or not seated_player:
		return

	var player := seated_player
	seated_player = null
	is_occupied = false

	# Catapult animation: rotate the launch pivot
	var pivot: Node3D = get_node_or_null("LaunchPivot")
	if pivot:
		var tween := create_tween()
		tween.tween_property(pivot, "rotation_degrees:x", -90.0, 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await tween.finished
		# Reset pivot after launch
		var reset_tween := create_tween()
		reset_tween.tween_property(pivot, "rotation_degrees:x", 0.0, 0.5).set_ease(Tween.EASE_OUT)

	# Launch the player
	var force := player.get_launch_force()
	player.launch(force)


func reset() -> void:
	seated_player = null
	is_occupied = false
	var pivot: Node3D = get_node_or_null("LaunchPivot")
	if pivot:
		pivot.rotation_degrees.x = 0.0
