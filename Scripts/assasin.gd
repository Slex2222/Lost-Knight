extends Area2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	animated_sprite_2d.flip_h = true

func PlayerEntered(body: Node2D) -> void:
	if body is CharacterBody2D:
		Dialogic.start_timeline("CactusBossTurorial")
