extends Camera3D
class_name GameCamera
## Follow camera with shake and dramatic zoom capabilities.

@export var follow_target: Node3D = null
@export var follow_offset := Vector3(0, 6, 10)
@export var follow_speed: float = 5.0
@export var look_at_offset := Vector3(0, 1.0, 0)

var shake: CameraShake = null
var is_tracking_launch: bool = false
var _tracking_target: Node3D = null
var _original_fov: float = 70.0


func _ready() -> void:
	shake = CameraShake.new()
	add_child(shake)

	_original_fov = fov

	EventBus.camera_shake_requested.connect(_on_shake_requested)
	EventBus.camera_track_target.connect(_on_track_target)
	EventBus.player_launched.connect(_on_player_launched)
	EventBus.player_landed_in_pool.connect(_on_player_landed)


func _process(delta: float) -> void:
	if is_tracking_launch and _tracking_target and is_instance_valid(_tracking_target):
		_track_launched_target(delta)
	elif follow_target and is_instance_valid(follow_target):
		_follow_target(delta)

	# Apply shake offset
	var shake_offset := shake.get_shake_offset(delta)
	if shake_offset.length() > 0.001:
		global_position += shake_offset


func _follow_target(delta: float) -> void:
	var target_pos: Vector3 = follow_target.global_position + follow_offset
	global_position = global_position.lerp(target_pos, follow_speed * delta)
	look_at(follow_target.global_position + look_at_offset)


func _track_launched_target(delta: float) -> void:
	if not _tracking_target or not is_instance_valid(_tracking_target):
		_end_tracking()
		return

	var target_pos: Vector3 = _tracking_target.global_position
	var cam_target := target_pos + Vector3(3, 2, 5)
	global_position = global_position.lerp(cam_target, 4.0 * delta)
	look_at(target_pos)

	# Dynamic FOV zoom based on height
	var height: float = target_pos.y
	var zoom_fov: float = lerpf(50.0, _original_fov, clampf(height / 20.0, 0.0, 1.0))
	fov = lerpf(fov, zoom_fov, 3.0 * delta)


func _on_shake_requested(intensity: float, duration: float) -> void:
	shake.add_trauma(intensity)


func _on_track_target(target: Node3D, _zoom_level: float) -> void:
	is_tracking_launch = true
	_tracking_target = target


func _on_player_launched(peer_id: int, _force: Vector3) -> void:
	# Find the ragdoll body of the launched player
	var players := get_tree().get_nodes_in_group("players")
	for p in players:
		if p.get_meta("peer_id", -1) == peer_id and p is PlayerCharacter:
			var ragdoll: RigidBody3D = p.get_node_or_null("RagdollBody")
			if ragdoll:
				is_tracking_launch = true
				_tracking_target = ragdoll
				# Zoom in for dramatic effect
				var tween := create_tween()
				tween.tween_property(self, "fov", 45.0, 0.3)
			break


func _on_player_landed(_peer_id: int) -> void:
	# Hold on splash for 1 second, then return to normal
	await get_tree().create_timer(1.0).timeout
	_end_tracking()


func _end_tracking() -> void:
	is_tracking_launch = false
	_tracking_target = null
	var tween := create_tween()
	tween.tween_property(self, "fov", _original_fov, 0.5)
