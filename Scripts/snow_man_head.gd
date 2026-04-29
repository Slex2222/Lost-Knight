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

@export  var RotationSpeed = -10

@onready var sprite_2d: Sprite2D = $Sprite2D

func Init(BossPos, PlayerPos):
	BossPosition = BossPos
	PlayerPosition = PlayerPos
	
	CalcStartPos()
	CalcPeakPos()
	CalcEndPos()
	CalcFlyDuration()
	
	
	global_position = BossPosition
	
	LastPos = StartPos
	CurrentPos = StartPos
	

func _ready() -> void:
	CalcRotDir()

func _process(delta: float) -> void:
	MoveHead(delta)
	
	RotateHead(delta)

func CalcStartPos():
	StartPos = BossPosition

func CalcPeakPos():
	var Distance = BossPosition.distance_to(PlayerPosition)
	
	PeakPos.x = (BossPosition.x + PlayerPosition.x) / 2
	PeakPos.y = ((BossPosition.y + PlayerPosition.y) / 2) - (Distance * 0.5)

func CalcEndPos():
	EndPos = PlayerPosition

func CalcFlyDuration():
	# make the distance fly longer 150 pixels length = 0.7s
	FlyDuration = BossPosition.distance_to(PlayerPosition) / 220 
	
func CalcRotDir():
	if PlayerPosition.x > BossPosition.x:
		RotationSpeed = -RotationSpeed
		sprite_2d.flip_h = true
		

func MoveHead(delta: float):
	global_position = GameState._quadratic_bezier(StartPos, PeakPos, EndPos, FlyT)
	
	FlyT += delta / FlyDuration

func RotateHead(delta):
	rotation += RotationSpeed * delta

func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
	elif body is not CharacterBody2D:
		queue_free()
