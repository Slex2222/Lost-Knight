extends CharacterBody2D

@export var Speed: int = 50
@export var ChargeSpeed: int = 200

@export var StunTime: float = 3.0 # in secs

var SearchingForNewAttack := true

var attacks = [
	{
		"Name": "Charge",
		"Weight": 30,
		"MinRange": 50,
		"MaxRange": 9999,
		"Cooldown": 8,
		"CooldownCompleted": true
	},
	{
		"Name": "IcicleThrow",
		"Weight": 120,
		"MinRange": 160,
		"MaxRange": 999,
		"Cooldown": 0,
		"CooldownCompleted": true
	},
	{
		"Name": "Jump",
		"Weight":90,
		"MinRange": 128,
		"MaxRange": 256,
		"Cooldown": 2,
		"CooldownCompleted": true
	},
	{
		"Name": "GroundSlam",
		"Weight": 75,
		"MinRange": 0,
		"MaxRange": 512,
		"Cooldown": 0,
		"CooldownCompleted": true
	}
]

var ValidAttacks: Array = []

enum YetiBossStates {
	Idle,
	Chasing,
	Stunned,
	Charging,
	Jump,
	IceThrow,
	GroundSlam
} 

var YetiBossState = YetiBossStates.GroundSlam

const IceSpikeScene = preload("res://Scenes/Enemies/BossAttackProjectiles/ice_spike.tscn")
const GroundSlamScene = preload("res://Scenes/Enemies/BossAttackProjectiles/ground_slam.tscn")

var StartPos: Vector2
var PeakPos: Vector2
var EndPos: Vector2
var JumpDuration: float
var JumpT: float = 0.0 


@onready var player: CharacterBody2D = $"../../Player"
@onready var PlayerCam: Camera2D = $"../../Player/Camera2D"
@onready var progress_bar: TextureProgressBar = $CanvasLayer/ProgressBar
@onready var AnimatedSprite: AnimatedSprite2D = $AnimatedSprite2D


var chaseDirX: int = 1
var WasRightOfPlayer: bool
var WaitingForSwitch: bool = false

var GroundSlamDirX: int

var ChargeDirX: int


var CurrentHealth: int = 4

func _ready() -> void:
	CheckIfWasRight()
	CheckChargeDir()


func _process(delta: float) -> void:
	GetValidAttacks()

	if not YetiBossState == YetiBossStates.Jump:
		velocity = get_gravity() * delta

	match YetiBossState:
		YetiBossStates.Idle:
			pass # makes it do nothing this is used for te stun
		YetiBossStates.Chasing: 
			SwitchChaseDir()
			Chase()
		YetiBossStates.Stunned:
			Stun()
		YetiBossStates.Charging:
			Charge() # CheckChargeDir() call it where YetiBossState = YetiBossStates.Charging is set
			CheckIfHitWall()
		YetiBossStates.Jump:
			Jump(delta)
		YetiBossStates.IceThrow:
			IceThrow()
		YetiBossStates.GroundSlam:
			GroundSlam()
			
	move_and_slide()

	ChooseAttack()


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
	
	if chaseDirX == 1:
		AnimatedSprite.flip_h = false
		$IceSpikeSpawnPos.scale.x = 1
	else:
		AnimatedSprite.flip_h = true
		$IceSpikeSpawnPos.scale.x = -1


func Stun():
	YetiBossState = YetiBossStates.Idle
	AnimatedSprite.play("Stun")
	
	await get_tree().create_timer(StunTime).timeout
	
	YetiBossState = YetiBossStates.Chasing
	AnimatedSprite.play("Run")
	WaitForNewAttack()

func Charge():
	velocity.x = ChargeSpeed * chaseDirX
	
	AnimatedSprite.play("Chase")

func CheckIfHitWall():
	if is_on_wall():
		YetiBossState = YetiBossStates.Stunned
		player.get_node("Camera2D").CameraShake(20, 3)
		
		MakeIciclesFall()
		CooldownTimerAttacks("Charge")
		WaitForNewAttack()

func MakeIciclesFall():
	var Icicles = $"../../Special Blocks/Icicles".get_children()
	
	for Icicle in Icicles:
		Icicle.SetupIcicleFall()

func CheckChargeDir():
	if player.global_position.x > global_position.x:
		ChargeDirX = 1
	else: 
		ChargeDirX = -1


func StartJump():
	velocity = Vector2.ZERO
	CalcStartPos()
	CalcPeakPos()
	CalcEndPos()
	CalcT()
	
	JumpT = 0.0
	AnimatedSprite.play("Jump")
	
func Jump(Delta):
	global_position = GameState._quadratic_bezier(StartPos, PeakPos, EndPos, JumpT)
	
	JumpT += Delta / JumpDuration
	if JumpT > 1.0:
		YetiBossState = YetiBossStates.Chasing
		AnimatedSprite.play("Run")
		PlayerCam.CameraShake(30.0, 5.0)
		
		CooldownTimerAttacks("Jump")
		WaitForNewAttack()
	
func IceThrow():
	YetiBossState = YetiBossStates.Idle
	AnimatedSprite.play("IcicleThrow")
	
	await AnimatedSprite.animation_finished
	
	var IceSpikeInstance = IceSpikeScene.instantiate()
	
	IceSpikeInstance.Init($IceSpikeSpawnPos.global_position, player.global_position)
	
	get_tree().current_scene.add_child(IceSpikeInstance)  # neutral parent
	
	
	CooldownTimerAttacks("IcicleThrow")
	WaitForNewAttack()
	YetiBossState = YetiBossStates.Chasing
	AnimatedSprite.play("Run")

func GroundSlam():
	YetiBossState = YetiBossStates.Idle
	AnimatedSprite.play("GroundSlam")
	
	await AnimatedSprite.animation_finished
	
	PlayerCam.CameraShake(10.0, 5.0)
	
	if player.global_position.x > global_position.x:
		GroundSlamDirX = 1
	else:
		GroundSlamDirX = -1
	
	var GroundSlamInstance = GroundSlamScene.instantiate()
	
	GroundSlamInstance.global_position = global_position
	GroundSlamInstance.global_position.y += 32
	
	get_tree().current_scene.add_child(GroundSlamInstance)  # neutral parent
	
	CooldownTimerAttacks("GroundSlam")
	WaitForNewAttack()
	
	AnimatedSprite.play("Run")
	YetiBossState = YetiBossStates.Chasing

func PlayerEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		DamagePlayer(-6)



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
	
	JumpDuration = clamp(JumpDuration, 0.4, 1.0) # make it so the jump doesnt go for unreasable short or long

func CooldownTimerAttacks(AttackName: String):
	for attack in attacks:
		if attack.Name == AttackName:
			attack.CooldownCompleted = false
			
			await get_tree().create_timer(attack.Cooldown).timeout
			
			attack.CooldownCompleted = true

func GetValidAttacks():
	var PlayerDistance = global_position.distance_to(player.global_position)
	ValidAttacks.clear()

	for Attack in attacks:
		if PlayerDistance >= Attack.MinRange and PlayerDistance <= Attack.MaxRange:
			if Attack.CooldownCompleted:
				ValidAttacks.append([Attack.Name, Attack.Weight])


func ChooseAttack():
	if SearchingForNewAttack:
		var TotalWeight = 0

		for Attack in ValidAttacks:
			TotalWeight += Attack[1] # [1] references to the weight

		var roll = randf() * TotalWeight
		var running = 0

		for Attack in ValidAttacks:
			running += Attack[1]
			if roll <= running and Attack[0] != "Chase":
				SearchingForNewAttack = false

				var ChosenAttack = Attack[0]

				match ChosenAttack:
					"Chase":
						YetiBossState = YetiBossStates.Chasing
					"Charge":
						CheckChargeDir()
						YetiBossState = YetiBossStates.Charging
					"IcicleThrow":
						YetiBossState = YetiBossStates.IceThrow
					"Jump":
						StartJump()
						YetiBossState = YetiBossStates.Jump
					"GroundSlam":
						YetiBossState = YetiBossStates.GroundSlam

				return


func WaitForNewAttack():
	SearchingForNewAttack = false
	await get_tree().create_timer(1.6).timeout
	SearchingForNewAttack = true

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)

func DamageBoss():
	CurrentHealth -= 1
		
	HandleHealthUpdates()
		
	if CurrentHealth <= 0.0:
		GameState.WorldUnlocked[3] = true
		get_tree().call_deferred("change_scene_to_file", "res://Scenes/UI/nether_levels_ui.tscn")

func HandleHealthUpdates():
	progress_bar.Update()
