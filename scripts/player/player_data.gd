extends Resource
class_name PlayerData
## Per-player persistent data within a match.

@export var player_name: String = "Player"
@export var peer_id: int = 1
@export var score: int = 0
@export var lives: int = 3
@export var is_alive: bool = true
