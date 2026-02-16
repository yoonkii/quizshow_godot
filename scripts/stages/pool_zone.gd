extends Area3D
## Water landing zone. Detects players landing in the pool.

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	# Detect ragdoll body landing
	if body is RigidBody3D and body.name == "RagdollBody":
		var player := body.get_parent()
		if player is PlayerCharacter:
			# Trigger splash particles
			var particles: GPUParticles3D = get_node_or_null("SplashParticles")
			if particles:
				particles.global_position = body.global_position
				particles.emitting = true

			EventBus.player_landed_in_pool.emit(player.player_data.peer_id)
