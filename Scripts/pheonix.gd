extends Area2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var Speed: int = 16

var DirectionY: int = -1

var Length: float = 0


func _process(_delta: float) -> void:
	MoveUpAndDown()

func KnockBack() -> void:
	animated_sprite_2d.play("KnockBackAttack")
	
	global_position.y -= 5
	
	await animated_sprite_2d.animation_finished
	
	GetBackToFlying()

func GetBackToFlying() -> void:
	animated_sprite_2d.play("Fly")
	
	global_position.y += 5

func MoveUpAndDown():
	global_position.y += Speed * get_process_delta_time() * DirectionY
	
	Length += Speed * get_process_delta_time() * DirectionY
	
	if Length <= -6:
		Length = 0
		DirectionY = 1
	elif Length >= 6:
		Length = 0
		DirectionY = -1
