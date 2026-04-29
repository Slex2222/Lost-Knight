extends Area2D

var DirectionX: int

var StartPos: Vector2

var Speed = 200

func Init(DirX: int, BossPos: Vector2):
	DirectionX = DirX
	
	StartPos = BossPos
	
	StartPos.y += 35
	
	global_position = StartPos

func _process(delta: float) -> void:
	global_position.x += Speed * DirectionX * delta


func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
	elif body is not CharacterBody2D:
		queue_free()
