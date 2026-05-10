extends Area2D

var BossPosition: Vector2
var PlayerPosition: Vector2

var StartPos: Vector2
var PeakPos: Vector2
var EndPos: Vector2

var LastPos: Vector2
var CurrentPos: Vector2

var FlyDuration: float 
var FlyT: float = 0.0

var Damage: int = -2

func Init(BossPos, PlayerPos):
	BossPosition = BossPos
	PlayerPosition = PlayerPos
	
	CalcStartPos()
	CalcPeakPos()
	CalcEndPos()
	CalcFlyDuration()
	
	global_position = BossPosition
	rotation = deg_to_rad(30) 
	
	LastPos = StartPos
	CurrentPos = StartPos

func _process(delta: float) -> void:
	MoveSpike(delta)
	
	RotateSpike()

func CalcStartPos():
	StartPos = BossPosition

func CalcPeakPos():
	var Distance = BossPosition.distance_to(PlayerPosition)
	
	PeakPos.x = (BossPosition.x + PlayerPosition.x) / 2
	PeakPos.y = ((BossPosition.y + PlayerPosition.y) / 2) - (Distance * 0.25)

func CalcEndPos():
	EndPos = PlayerPosition

func CalcFlyDuration():
	# make the distance fly longer 150 pixels length = 0.55s
	FlyDuration = BossPosition.distance_to(PlayerPosition) / 320 
	

func MoveSpike(delta: float):
	global_position = GameState._quadratic_bezier(StartPos, PeakPos, EndPos, FlyT)
	
	FlyT += delta / FlyDuration

func RotateSpike():
	LastPos = CurrentPos
	CurrentPos = global_position
	
	var Direction = (CurrentPos - LastPos)
	
	rotation = Direction.angle() + PI # PI makes it turn 180 degrees
	


func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		DamagePlayer()
	elif body is not CharacterBody2D:
		queue_free()

func DamagePlayer():
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
