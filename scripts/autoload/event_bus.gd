extends Node
## Global signal bus. Declares all cross-system signals. Holds no state.

# === Quiz Flow ===
signal quiz_question_presented(question_data: Resource)
signal quiz_answer_submitted(peer_id: int, answer_text: String)
signal quiz_grading_complete(peer_id: int, result: Resource)
signal quiz_queue_updated(remaining: int)

# === Player Events ===
signal player_seated(peer_id: int, chair_index: int)
signal player_launched(peer_id: int, launch_force: Vector3)
signal player_landed_in_pool(peer_id: int)
signal player_ragdoll_started(peer_id: int)
signal player_ragdoll_ended(peer_id: int)
signal player_eliminated(peer_id: int)
signal player_dash_hit(attacker_id: int, victim_id: int)
signal player_grab_started(grabber_id: int, victim_id: int)

# === Game Juice ===
signal hit_stop_requested(duration: float)
signal slow_motion_requested(time_scale: float, duration: float)
signal camera_shake_requested(intensity: float, duration: float)
signal camera_track_target(target_node: Node3D, zoom_level: float)
signal caption_overlay_requested(text: String, color: Color, duration: float)

# === Stage Flow ===
signal stage_loading(stage_id: String)
signal stage_ready()
signal round_started(round_number: int)
signal round_ended(survivors: Array)
signal match_complete(final_rankings: Array)

# === Network ===
signal peer_connected(peer_id: int)
signal peer_disconnected(peer_id: int)
signal server_created(port: int)
signal client_connected_to_server()

# === UI ===
signal show_result_overlay(result_type: String, message: String)
signal hide_result_overlay()
signal scoreboard_updated(scores: Dictionary)
signal eject_buttons_enabled(neighbor_indices: Array)
