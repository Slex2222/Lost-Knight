extends Area2D

var StartPos: Vector2
var PeakPos: Vector2
var EndPos: Vector2
var ChaseT: float = 0.0

var TotalDuration: float = 0.7

var PlayerPos: Vector2
var GeyserPos: Vector2

var LastPos: Vector2
var CurrentPos: Vector2

var Moving: bool = true

func Init(playerpos: Vector2, geyserpos: Vector2):
	PlayerPos = playerpos
	GeyserPos = geyserpos
	CalcStartPos()
	CalcPeakPos()
	CalcEndPos()
	
	global_position = GeyserPos
	
	LastPos = global_position
	CurrentPos = global_position
	

func _process(_delta: float) -> void:
	if Moving:
		ChasePlayer()
		RotateSpike()

func CalcStartPos():
	StartPos = GeyserPos

func CalcPeakPos():
	PeakPos.x = (PlayerPos.x + GeyserPos.x + GeyserPos.x) / 3
	PeakPos.y = ((PlayerPos.y + GeyserPos.y) / 2) - 150

func CalcEndPos():
	EndPos = PlayerPos

func ChasePlayer():
	global_position = GameState._quadratic_bezier(StartPos, PeakPos, EndPos, ChaseT)
	
	ChaseT += get_process_delta_time() / TotalDuration
func RotateSpike():
	LastPos = CurrentPos
	CurrentPos = global_position
	
	var Direction = (CurrentPos - LastPos)
	
	rotation = Direction.angle() + (PI / 2)# PI makes it turn 180 degrees

func BodyEntered(Body: Node2D) -> void:
	if Body.is_in_group("Player"):
		GameState.OpenInGameSettings()
	elif Body is not Area2D:
		global_position.y -= 8
		Moving = false
		$AnimatedSprite2D.play("Impact")
		await $AnimatedSprite2D.animation_finished
		queue_free()
