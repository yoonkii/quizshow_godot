extends Node
class_name RagdollController
## Manages ragdoll activation/deactivation and launch impulses.
## Works with a RigidBody3D ragdoll proxy since CSG primitives don't have skeletons.

var character: CharacterBody3D = null
var ragdoll_body: RigidBody3D = null
var is_ragdolling: bool = false


func setup(p_character: CharacterBody3D, p_ragdoll: RigidBody3D) -> void:
	character = p_character
	ragdoll_body = p_ragdoll
	if ragdoll_body:
		ragdoll_body.freeze = true
		ragdoll_body.visible = false


func enable_ragdoll() -> void:
	if is_ragdolling or not ragdoll_body:
		return
	is_ragdolling = true

	# Position ragdoll at character location
	ragdoll_body.global_position = character.global_position
	ragdoll_body.global_rotation = character.global_rotation
	ragdoll_body.freeze = false
	ragdoll_body.visible = true

	# Hide the main character mesh, disable collision
	var mesh := character.get_node_or_null("PlayerModel")
	if mesh:
		mesh.visible = false
	var collision := character.get_node_or_null("CollisionShape3D")
	if collision:
		collision.disabled = true

	EventBus.player_ragdoll_started.emit(character.get_meta("peer_id", 1))


func disable_ragdoll() -> void:
	if not is_ragdolling or not ragdoll_body:
		return
	is_ragdolling = false

	# Move character to ragdoll's final position
	character.global_position = ragdoll_body.global_position
	ragdoll_body.freeze = true
	ragdoll_body.visible = false
	ragdoll_body.linear_velocity = Vector3.ZERO
	ragdoll_body.angular_velocity = Vector3.ZERO

	# Re-enable character visuals and collision
	var mesh := character.get_node_or_null("PlayerModel")
	if mesh:
		mesh.visible = true
	var collision := character.get_node_or_null("CollisionShape3D")
	if collision:
		collision.disabled = false

	EventBus.player_ragdoll_ended.emit(character.get_meta("peer_id", 1))


func apply_launch_impulse(force: Vector3) -> void:
	if ragdoll_body and is_ragdolling:
		ragdoll_body.apply_central_impulse(force)
