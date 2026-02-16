extends CharacterBody3D
class_name PlayerCharacter
## Main player controller: movement, interaction, dash, and launch mechanics.

@export var move_speed: float = 5.0
@export var dash_force: float = 15.0
@export var dash_cooldown: float = 1.5
@export var gravity: float = 20.0
@export var rotation_speed: float = 10.0

@export var launch_force_up: float = 80.0
@export var launch_force_back: float = 150.0

var player_data: PlayerData = PlayerData.new()
var state_machine: PlayerStateMachine = null
var ragdoll_ctrl: RagdollController = null

var _dash_timer: float = 0.0
var _current_chair: Node3D = null
var _is_local_player: bool = true

@onready var _ragdoll_body: RigidBody3D = $RagdollBody


func _ready() -> void:
	set_meta("peer_id", player_data.peer_id)

	# Setup state machine
	state_machine = PlayerStateMachine.new()
	state_machine.owner_player = self
	add_child(state_machine)

	# Setup ragdoll controller
	ragdoll_ctrl = RagdollController.new()
	ragdoll_ctrl.setup(self, _ragdoll_body)
	add_child(ragdoll_ctrl)

	state_machine.state_changed.connect(_on_state_changed)


func _physics_process(delta: float) -> void:
	if not _is_local_player:
		return

	_dash_timer = max(_dash_timer - delta, 0.0)

	match state_machine.current_state:
		PlayerStateMachine.State.IDLE, PlayerStateMachine.State.WALKING:
			_process_movement(delta)
			_process_interaction()
			_process_dash()
		PlayerStateMachine.State.SEATED, PlayerStateMachine.State.ANSWERING:
			pass  # No movement while seated
		PlayerStateMachine.State.LAUNCHED, PlayerStateMachine.State.RAGDOLL:
			pass  # Physics handles this
		PlayerStateMachine.State.ELIMINATED:
			pass


func _process_movement(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()

	if direction.length() > 0.1:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		# Rotate to face movement direction
		var target_angle := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)

		if state_machine.is_state(PlayerStateMachine.State.IDLE):
			state_machine.transition_to(PlayerStateMachine.State.WALKING)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * delta * 5.0)
		velocity.z = move_toward(velocity.z, 0, move_speed * delta * 5.0)

		if state_machine.is_state(PlayerStateMachine.State.WALKING):
			state_machine.transition_to(PlayerStateMachine.State.IDLE)

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()


func _process_interaction() -> void:
	if Input.is_action_just_pressed("interact") and state_machine.can_interact():
		# Check for nearby chair
		var chairs := get_tree().get_nodes_in_group("chairs")
		for chair in chairs:
			if global_position.distance_to(chair.global_position) < 2.5:
				seat_in_chair(chair)
				return


func _process_dash() -> void:
	if Input.is_action_just_pressed("dash") and _dash_timer <= 0.0:
		_dash_timer = dash_cooldown
		var dash_dir := -global_transform.basis.z.normalized()
		velocity += dash_dir * dash_force


func seat_in_chair(chair: Node3D) -> void:
	if not state_machine.transition_to(PlayerStateMachine.State.SEATED):
		return
	_current_chair = chair
	var seat_pos: Marker3D = chair.get_node_or_null("SeatPosition")
	if seat_pos:
		global_position = seat_pos.global_position
		rotation.y = chair.rotation.y
	EventBus.player_seated.emit(player_data.peer_id, chair.get_index())


func unseat_from_chair() -> void:
	_current_chair = null
	state_machine.transition_to(PlayerStateMachine.State.IDLE)


func launch(force: Vector3) -> void:
	if not state_machine.transition_to(PlayerStateMachine.State.LAUNCHED):
		return

	# Enable ragdoll and apply force
	ragdoll_ctrl.enable_ragdoll()
	state_machine.transition_to(PlayerStateMachine.State.RAGDOLL)
	ragdoll_ctrl.apply_launch_impulse(force)

	EventBus.player_launched.emit(player_data.peer_id, force)

	# After a delay, recover from ragdoll
	await get_tree().create_timer(4.0).timeout
	if state_machine.is_state(PlayerStateMachine.State.RAGDOLL):
		ragdoll_ctrl.disable_ragdoll()
		state_machine.transition_to(PlayerStateMachine.State.IDLE)


func get_launch_force() -> Vector3:
	var back_dir := global_transform.basis.z.normalized()
	return Vector3(back_dir.x * launch_force_back, launch_force_up, back_dir.z * launch_force_back)


func _on_state_changed(_old: PlayerStateMachine.State, _new: PlayerStateMachine.State) -> void:
	pass  # Hook for animations later
