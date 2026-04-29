extends CharacterBody2D

@export var Speed: int = 70
@export var ChargeSpeed: int = 200

enum YetiBossStates {
	Chasing,
	Stunned,
	Charging,
	Jump,
	IceThrow,
	GroundSlam
} 

var YetiBossState = YetiBossStates.Chasing

const IceSpikeScene = preload("res://Scenes/Enemies/BossAttackProjectiles/ice_spike.tscn")
const GroundSlamScene = preload("res://Scenes/Enemies/BossAttackProjectiles/ground_slam.tscn")

var StartPos: Vector2
var PeakPos: Vector2
var EndPos: Vector2
var JumpDuration: float
var JumpT: float = 0.0 


@onready var player: CharacterBody2D = $"../../Player"


var chaseDirX: int = 1
var WasRightOfPlayer: bool
var WaitingForSwitch: bool = false

var GroundSlamDirX: int

func _ready() -> void:
	StartJump()
	CheckIfWasRight()


func _process(delta: float) -> void:
	if not YetiBossState == YetiBossStates.Jump:
		velocity = get_gravity() * delta
	
	match YetiBossState:
		YetiBossStates.Chasing: 
			SwitchChaseDir()
			Chase()
		YetiBossStates.Stunned:
			pass
		YetiBossStates.Charging:
			pass
		YetiBossStates.Jump:
			Jump(delta)
		YetiBossStates.IceThrow:
			IceThrow()
		YetiBossStates.GroundSlam:
			GroundSlam()
	move_and_slide()

func CheckIfWasRight():
	WasRightOfPlayer = global_position.x > player.global_position.x

func SwitchChaseDir():
	var IsrightOfPlayer = global_position.x > player.global_position.x

	if IsrightOfPlayer != WasRightOfPlayer and not WaitingForSwitch:
		WaitingForSwitch = true
		await get_tree().create_timer(1.0).timeout
		if chaseDirX == 1:
			chaseDirX = -1
		else:
			chaseDirX = 1
		
		WaitingForSwitch  = false
		WasRightOfPlayer = IsrightOfPlayer

func Chase():
	velocity.x = Speed * chaseDirX


func StartJump():
	CalcStartPos()
	CalcPeakPos()
	CalcEndPos()
	CalcT()
	
	JumpT = 0.0
	
func Jump(Delta):
	global_position = GameState._quadratic_bezier(StartPos, PeakPos, EndPos, JumpT)
	
	JumpT += Delta / JumpDuration
	if JumpT > 1.0:
		YetiBossState = YetiBossStates.Chasing
	
func IceThrow():
	var IceSpikeInstance = IceSpikeScene.instantiate()
	
	IceSpikeInstance.Init(global_position, player.global_position)
	
	get_tree().current_scene.add_child(IceSpikeInstance)  # neutral parent
	
	YetiBossState = YetiBossStates.Chasing

func GroundSlam():
	if player.global_position.x > global_position.x:
		GroundSlamDirX = 1
	else:
		GroundSlamDirX = -1
	
	var GroundSlamInstance = GroundSlamScene.instantiate()
	
	GroundSlamInstance.Init(GroundSlamDirX, global_position)
	
	get_tree().current_scene.add_child(GroundSlamInstance)  # neutral parent
	
	YetiBossState = YetiBossStates.Chasing

func PlayerEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()



func CalcStartPos() -> void:
	StartPos = global_position

func CalcPeakPos() -> void:
	PeakPos.x = (player.global_position.x + global_position.x) / 2
	PeakPos.y = ((player.global_position.y + global_position.y) / 2) - 100

func CalcEndPos() -> void:
	EndPos.x = player.global_position.x
	EndPos.y = global_position.y

func CalcT() -> void:
	JumpDuration = StartPos.distance_to(EndPos) / 220 
	
	JumpDuration = clamp(JumpDuration, 0.4, 1.6) # make it so the jump doesnt go for unreasable short or long
