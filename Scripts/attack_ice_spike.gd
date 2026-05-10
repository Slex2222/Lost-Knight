extends Area2D

@export var GrowSpeed: float = 1.0
@export var GrowSpeedFluctuation: float = 0.4

@export var FallSpeed: float = 10.0 
var FallSpeedMultiplier: float = 0.0
var FallSpeedUp: float = 0.2

@export var MaxFlySpeed: float = 100.0

@export var RotationSpeed: float = 2.0
@export var RotationSpeedMultiplier: float = 1.008

@export var DiveSpeed: float = 500.0

@export var KnockBackStrenght: float = 700.0

var RNG = RandomNumberGenerator.new()

var GrowDistanceY: float = 0.

var KeepPlayerAtIceLocation: bool = false
var IcicleSpinning: bool = false

enum IcicleStates {
	Growing,
	Idle,
	Falling,
	Landed,
	Used,
}

var IcicleState = IcicleStates.Growing

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D = $"../../../Player"
@onready var SpinTimer: Timer = $SpinTimer
@onready var YetiBoss: CharacterBody2D = $"../../../Enemies/YetiBoss"

var BossFightIce
var SpawnPos

func Init(Spawn_Pos, BossRef):
	SpawnPos = Spawn_Pos 
	BossFightIce = BossRef

func _ready() -> void:
	global_position = SpawnPos


func _process(delta: float) -> void:
	match IcicleState:
		IcicleStates.Growing:
			Grow(delta)
		IcicleStates.Idle:
			pass
		IcicleStates.Falling:
			IcicleFall(delta)
		IcicleStates.Landed:
			pass
		IcicleStates.Used:
			IcicleUse()
	
	KeepPlayerAtIceLocationFunc()

func Grow(delta):
	var Growth = (GrowSpeed + RNG.randf_range(-GrowSpeedFluctuation, GrowSpeedFluctuation)) * delta
	
	global_position.y += Growth
	GrowDistanceY += Growth
	
	if GrowDistanceY >= 16:
		IcicleState = IcicleStates.Idle
		StartFallingRandomizer()
		return

func StartFallingRandomizer():
	await get_tree().create_timer(RNG.randf_range(7.5, 25.0)).timeout
	
	SetupIcicleFall()

func SetupIcicleFall():
	animated_sprite_2d.play("Animation")
	
	if IcicleState == IcicleStates.Idle:
		IcicleState = IcicleStates.Falling
		FallSpeedMultiplier = 2.0 + (8 / 10.0)


func IcicleFall(Delta):
	global_position.y += FallSpeed * FallSpeedMultiplier * Delta 
	
	FallSpeed += FallSpeedUp * FallSpeedMultiplier


func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player") and IcicleState == IcicleStates.Landed and player.PLayerState == player.PLayerStates.Dashing:
		IcicleState = IcicleStates.Used
	elif body is not CharacterBody2D and IcicleState == IcicleStates.Falling:
		IcicleState = IcicleStates.Landed


func IcicleUse():
	IcicleState = IcicleStates.Landed
	player.get_node("AnimatedSprite2D").visible = false

	player.get_node("CollisionShape2D").disabled = true

	await FlyToMiddle()


func FlyToMiddle():
	animated_sprite_2d.play("default")
	
	KeepPlayerAtIceLocation = true
	
	var Angle = (Vector2.ZERO - global_position).angle()
	animated_sprite_2d.rotation = Angle + PI / 2
	
	while global_position.distance_to(Vector2.ZERO) > 1:
		var Direction = Vector2(0, 0) - global_position
		var Movement = Direction.normalized() * MaxFlySpeed * get_process_delta_time()
		
		global_position += Movement
		
		await get_tree().process_frame
		
		if global_position.distance_to(Vector2.ZERO) < 1:
			BecomeSpinnyFuck()


func BecomeSpinnyFuck():
	SpinTimer.start()
	SpinTimer.connect("timeout", StopSpinning)
	
	IcicleSpinning = true
	
	while IcicleSpinning:
		rotation += deg_to_rad(RotationSpeed)
		
		RotationSpeed *= RotationSpeedMultiplier
		
		await get_tree().process_frame

func ShootYeti():
	while true:
		var Direction = YetiBoss.global_position - global_position
		
		global_position += get_process_delta_time() * DiveSpeed * Direction.normalized()
		
		if YetiBoss.global_position.distance_to(global_position) < 20:
			player.get_node("AnimatedSprite2D").visible = true
			queue_free()
			player.velocity = Vector2(0,0)
			var direction = -(YetiBoss.global_position - global_position).normalized()
			player.velocity = direction * KnockBackStrenght
			player.get_node("CollisionShape2D").disabled = false
			
			YetiBoss.DamageBoss()
			WriteBackStartPos()
		
		
		await get_tree().process_frame

func KeepPlayerAtIceLocationFunc():
	while KeepPlayerAtIceLocation:
		player.global_position = global_position
		await get_tree().process_frame

func StopSpinning():
	IcicleSpinning = false
	
	FaceBoss()
	ShootYeti()

func FaceBoss():
	var Angle = (YetiBoss.global_position - global_position).angle()
	animated_sprite_2d.rotation = Angle + PI / 2

func WriteBackStartPos(): # make the spawn pos be a correct spawning pos for other icicles
	BossFightIce.PossibleIcicleTiles.append(SpawnPos)
