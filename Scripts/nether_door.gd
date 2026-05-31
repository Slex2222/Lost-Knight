extends Area2D

enum States {Idle, PlayerInRange, Opened}

var DoorState: States = States.Idle

@export var current_level: int
@export var current_world: int = 3

func _process(_delta: float) -> void:
	if DoorState == States.PlayerInRange and Input.is_action_just_pressed("Interact"):
		LevelComplete()


func LevelComplete():
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/UI/nether_levels_ui.tscn")
	GameState.mark_level_completed(current_world, current_level)
	if current_level == 5:
		GameState.BossLevelLavaUnlocked = true

func PlayerEnteredRange(body: Node2D) -> void:
	if body is CharacterBody2D:
		DoorState = States.PlayerInRange


func PlayerLeavingRange(body: Node2D) -> void:
	if body is CharacterBody2D:
		DoorState = States.Idle
