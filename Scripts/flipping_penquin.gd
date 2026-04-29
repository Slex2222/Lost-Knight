extends Area2D


@onready var Ray_Cast_Right = $RayCastRight
@onready var Ray_Cast_Left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D
@onready var state = "first"


func _on_body_entered(body: Node2D):
	if state == "first":
		if body is CharacterBody2D:
			$"../..".scale.x *= -1 
			print ("flipmap")
			$"../../Doors".scale.x *= -1 
			$"../../Enemies".scale.x *= -1 
			$"../../Player".scale.x *= -1 
	if state == "second": 
		if body is CharacterBody2D:
			GameState.OpenInGameSettings()

func _on_body_exited(body):
	if body is CharacterBody2D: 
		state = "second"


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
