extends Area2D

var DirectionX: int

var StartPos: Vector2

var Speed = 200

var Damage: int = -3

func Init(DirX: int, BossPos: Vector2):
	DirectionX = DirX
	
	StartPos = BossPos
	
	StartPos.y += 35
	
	global_position = StartPos

func _process(delta: float) -> void:
	global_position.x += Speed * DirectionX * delta


func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		DamagePlayer()
	elif body is not CharacterBody2D:
		queue_free()

func DamagePlayer():
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
