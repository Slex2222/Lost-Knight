extends Area2D

@export var KnockBackAmountHorizontal: int = 800
@export var KnockBackAmountVertical: int = 600


@onready var AnimatedSprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var Player: CharacterBody2D = $"../../Player"

var PlayerIsInKnockBackRange: bool = false

func KnockBack() -> void:
	AnimatedSprite.play("KnockBackAttack")
	
	global_position.y -= 7
	
	await AnimatedSprite.animation_finished
	
	GetBackToFlying()
	
	if PlayerIsInKnockBackRange:
		ApplyKnockBack()


func ApplyKnockBack():
	var Direction = (Player.global_position - global_position).normalized()
	
	#Direction * KnockBackAmount 
	Player.velocity = Vector2(Direction.x * KnockBackAmountHorizontal, Direction.y * KnockBackAmountVertical)

func GetBackToFlying() -> void:
	AnimatedSprite.play("Fly")
	
	global_position.y += 7

func PlayerEnteredRange(Body: Node2D):
	if Body.is_in_group("Player"):
		KnockBack()
		PlayerIsInKnockBackRange = true

func PlayerLeftRange(Body: Node2D):
	if Body.is_in_group("Player"):
		PlayerIsInKnockBackRange = false
