extends Node3D
class_name StageBase
## Abstract base class for all stage modes.

@export var stage_name: String = ""
@export var stage_description: String = ""
@export var min_players: int = 1
@export var max_players: int = 8

var players_in_stage: Array = []
var is_round_active: bool = false


func initialize(player_list: Array) -> void:
	players_in_stage = player_list


func start_round() -> void:
	is_round_active = true


func end_round() -> void:
	is_round_active = false


func get_survivors() -> Array:
	return []


func cleanup() -> void:
	pass
