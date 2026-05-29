extends Area2D

var Speed: int = 30
var RotationSpeed: int = 45 # in degrees per second

var LaserRotationSpeed: float = 15

var WindDirection: int  = 1
var WindPower: int = 1100

@onready var Lasers: Node2D = $Lasers
@onready var CollisionShapesLasers: Array[CollisionShape2D] = [$Lasers/LaserLD/CollisionShape2D, $Lasers/LaserRD/CollisionShape2D, $Lasers/LaserU/CollisionShape2D]
@onready var Player: CharacterBody2D = $"../../PlayerV2"
@onready var WindParticlesRight: GPUParticles2D = $"../../Wind/WindParticlesR/GPUParticles2D"
@onready var WindParticlesLeft: GPUParticles2D = $"../../Wind/WindParticlesL/GPUParticles2D"


var RNG = RandomNumberGenerator.new()


enum BlueGemStates  {
	Chase,
	Lasers,
	Wind,
	RotatingLasers
}

var BlueGemState: BlueGemStates = BlueGemStates.Chase

func _ready() -> void:
	await get_tree().create_timer(2.0).timeout
	
	ChooseNextAttack()
	

func _process(_delta: float) -> void:
	match BlueGemState:
		BlueGemStates.Chase:
			Chase()
			Rotate()
		BlueGemStates.Lasers:
			StartLasers()
		BlueGemStates.Wind:
			AddVeloctity()
		BlueGemStates.RotatingLasers:
			RotateLasers()


func Chase():
	if Player:
		var Direction = CalcDirection()
		
		global_position += Direction * Speed * get_process_delta_time()


func CalcDirection():
	if Player:
		return (Player.global_position - global_position).normalized()


func Rotate():
	rotation += deg_to_rad(RotationSpeed * get_process_delta_time())

func StartLasers():
	Lasers.visible = true
	
	for x in CollisionShapesLasers:
		x.disabled = false
	
	BlueGemState = BlueGemStates.RotatingLasers
	if $"../RedGem":
		$"../RedGem".CanDoAttack = false
		
	StopRotateLasersTimer()
	SwitchLaserRotationDirTimer()

func StopLasers():
	Lasers.visible = false
	
	for x in CollisionShapesLasers:
		x.disabled = true
	
	if $"../RedGem":
		$"../RedGem".CanDoAttack = true

func RotateLasers():
	rotation += deg_to_rad(LaserRotationSpeed * get_process_delta_time())

func SwitchLaserRotationDirTimer():
	await get_tree().create_timer(3.0).timeout
	
	LaserRotationSpeed = 0 
	
	await get_tree().create_timer(0.5).timeout
	
	LaserRotationSpeed = -10

func StopRotateLasersTimer():
	await get_tree().create_timer(6.0).timeout
	
	BlueGemState = BlueGemStates.Chase
	StopLasers()
	LaserRotationSpeed *= -1 
	rotation = 0
	await get_tree().create_timer(2.0).timeout
	ChooseNextAttack()

# to start wind StartWind() StopWind()

func StartWind():
	WindDirection *= -1
	
	if WindDirection == -1:
		WindParticlesRight.emitting = true
	elif WindDirection == 1:
		WindParticlesLeft.emitting = true
	
	await get_tree().create_timer(1.0).timeout
	
	BlueGemState = BlueGemStates.Wind


func StopWind():
	await get_tree().create_timer(5.0).timeout
	
	if WindDirection == -1:
		WindParticlesRight.emitting = false
	elif WindDirection == 1:
		WindParticlesLeft.emitting = false
	
	await get_tree().create_timer(0.5).timeout
	BlueGemState = BlueGemStates.Chase
	
	await get_tree().create_timer(2.0).timeout
	ChooseNextAttack()


func AddVeloctity():
	Player = get_node_or_null("../../PlayerV2")
	if Player:
		Player.velocity.x += WindDirection * WindPower * get_process_delta_time()

func ChooseNextAttack():
	if RNG.randi_range(0, 2):
		StartWind() 
		StopWind()
	else:
		BlueGemState = BlueGemStates.Lasers

func PlayerEnteredLasers(Body: Node2D):
	if Body.is_in_group("Player"):
		DamagePlayer(-1)

func PlayerEnteredGem(Body: Node2D):
	if Body.is_in_group("Player"):
		DamagePlayer(-1)

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
