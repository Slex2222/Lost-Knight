extends Area2D


@onready var Ray_Cast_Right = $RayCastRight
@onready var Ray_Cast_Left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D



#Death 
func _on_body_entered(body: Node2D) -> void: 
	if body is CharacterBody2D:
		GameState.OpenInGameSettings()

#Movement
const SPEED = 40
var direction = -1
func _process(delta):
	if $RayCastRight.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	if $RayCastLeft.is_colliding():
		direction = 1
		animated_sprite.flip_h = false
	global_position.x += SPEED * delta * direction
