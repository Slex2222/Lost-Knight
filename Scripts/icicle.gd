extends Area2D

var SpawnPos: Vector2 = Vector2.ZERO

@export var GrowSpeed: float = 1.0
@export var GrowSpeedFluctuation: float = 0.4

@export var FallSpeed: float = 10.0 
var FallSpeedMultiplier: float = 0.0
var FallSpeedUp: float = 0.2

var RNG = RandomNumberGenerator.new()

var GrowDistanceY: float = 0.0

var IcicleNumber: int = 0

var Damage: int = -2

enum IcicleStates {
	Growing,
	Idle,
	Falling
}

var IcicleState = IcicleStates.Growing


var BossFightIce

func Init(Spawn_Pos, BossRef):
	SpawnPos = Spawn_Pos 
	BossFightIce = BossRef

func _ready() -> void:
	global_position = SpawnPos

	SpawnRandomIcicle()


func _process(delta: float) -> void:
	match IcicleState:
		IcicleStates.Growing:
			Grow(delta)
		IcicleStates.Idle:
			pass
		IcicleStates.Falling:
			IcicleFall(delta)

func Grow(delta):
	var Growth = (GrowSpeed + RNG.randf_range(-GrowSpeedFluctuation, GrowSpeedFluctuation)) * delta
	
	global_position.y += Growth
	GrowDistanceY += Growth
	
	if GrowDistanceY >= 16:
		IcicleState = IcicleStates.Idle
		StartFallingRandomizer()

func SpawnRandomIcicle():
	IcicleNumber = RNG.randi_range(0, 7)
	
	$AnimatedSprite2D.play(str(IcicleNumber))

func StartFallingRandomizer():
	await get_tree().create_timer(RNG.randf_range(7.5, 25.0)).timeout
	
	SetupIcicleFall()

func SetupIcicleFall():
	if IcicleState == IcicleStates.Idle:
		IcicleState = IcicleStates.Falling
		FallSpeedMultiplier = 2.0 + (IcicleNumber / 10.0)
		
		WriteBackStartPos()

func IcicleFall(Delta):
	global_position.y += FallSpeed * FallSpeedMultiplier * Delta 
	
	FallSpeed += FallSpeedUp * FallSpeedMultiplier

func WriteBackStartPos(): # make the spawn pos be a correct spawning pos for other icicles
	BossFightIce.PossibleIcicleTiles.append(SpawnPos)


func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player") and IcicleState == IcicleStates.Falling:
		DamagePlayer()
	elif body is not CharacterBody2D and IcicleState == IcicleStates.Falling:
		queue_free()

func DamagePlayer():
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
