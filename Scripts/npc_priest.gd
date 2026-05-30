extends Area2D

@export_group("Choose Dialog")
@export var Tutorial: bool = true
@export var CactusBoss: bool = false
@export var Level2Ice: bool = false



func PlayerEntered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if Tutorial:
			Dialogic.start("PriestTutorial")
		elif CactusBoss:
			Dialogic.start("PriestCactusBoss")
