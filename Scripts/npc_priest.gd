extends Area2D

@export var Tutorial: bool = true
@export var Cactusboss: bool = false



func PlayerEntered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if Tutorial:
			Dialogic.start("Priest")
		elif Cactusboss:
			Dialogic.start("CactusBossTurorial")
