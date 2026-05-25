extends Area2D

var StartPos: Vector2
var PeakPos: Vector2
var EndPos: Vector2
var ChaseT: float = 0.0

var TotalDuration: float = 0.7

var PlayerPos: Vector2
var GeyserPos: Vector2

func Init(playerpos: Vector2, geyserpos: Vector2):
	PlayerPos = playerpos
	GeyserPos = geyserpos
	CalcStartPos()
	CalcPeakPos()
	CalcEndPos()
	
	global_position = GeyserPos

func _process(_delta: float) -> void:
	ChasePlayer()

func CalcStartPos():
	StartPos = GeyserPos

func CalcPeakPos():
	PeakPos.x = (PlayerPos.x + GeyserPos.x + GeyserPos.x) / 3
	PeakPos.y = ((PlayerPos.y + GeyserPos.y) / 2) + 150

func CalcEndPos():
	EndPos = PlayerPos

func ChasePlayer():
	global_position = GameState._quadratic_bezier(StartPos, PeakPos, EndPos, ChaseT)
	
	ChaseT += TotalDuration * get_process_delta_time()
