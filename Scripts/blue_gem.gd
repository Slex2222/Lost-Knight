extends Area2D

var Speed: int = 30
var RotationSpeed: int = 45 # in degrees per second

var LaserRotationSpeed: float = 30

var WindDirection: int  = 1
var WindPower: int = 18

@onready var Lasers: Node2D = $Lasers
@onready var CollisionShapesLasers: Array[CollisionShape2D] = [$Lasers/LaserLD/CollisionShape2D, $Lasers/LaserRD/CollisionShape2D, $Lasers/LaserU/CollisionShape2D]
@onready var Player: CharacterBody2D = $"../../Player"
@onready var WindParticlesRight: GPUParticles2D = $"../../Wind/WindParticlesR/GPUParticles2D"
@onready var WindParticlesLeft: GPUParticles2D = $"../../Wind/WindParticlesL/GPUParticles2D"


enum BlueGemStates  {
	Chase,
	Lasers,
	Wind,
	Shockwaves,
	RotatingLasers
}

var BlueGemState: BlueGemStates = BlueGemStates.Chase

func _ready() -> void:
	StartWind()
	StopWind()

func _process(_delta: float) -> void:
	match BlueGemState:
		BlueGemStates.Chase:
			Chase()
			Rotate()
		BlueGemStates.Lasers:
			StartLasers()
		BlueGemStates.Wind:
			AddVeloctity()
		BlueGemStates.Shockwaves:
			pass
		BlueGemStates.RotatingLasers:
			RotateLasers()


func Chase():
	var Direction = CalcDirection()
	
	global_position += Direction * Speed * get_process_delta_time()


func CalcDirection():
	return (Player.global_position - global_position).normalized()


func Rotate():
	rotation += deg_to_rad(RotationSpeed * get_process_delta_time())

func StartLasers():
	Lasers.visible = true
	
	for x in CollisionShapesLasers:
		x.disabled = false
	
	BlueGemState = BlueGemStates.RotatingLasers
	StopRotateLasersTimer()
	SwitchLaserRotationDirTimer()

func StopLasers():
	Lasers.visible = false
	
	for x in CollisionShapesLasers:
		x.disabled = true

func RotateLasers():
	rotation += deg_to_rad(LaserRotationSpeed * get_process_delta_time())

func SwitchLaserRotationDirTimer():
	await get_tree().create_timer(4.0).timeout
	
	LaserRotationSpeed = 0 
	
	await get_tree().create_timer(0.5).timeout
	
	LaserRotationSpeed = -30

func StopRotateLasersTimer():
	await get_tree().create_timer(8.0).timeout
	
	BlueGemState = BlueGemStates.Chase
	StopLasers()
	LaserRotationSpeed *= -1 
	rotation = 0

func StartWind():
	WindDirection *= -1
	
	if WindDirection == -1:
		WindParticlesRight.emitting = true
	elif WindDirection == 1:
		WindParticlesLeft.emitting = true
	
	await get_tree().create_timer(0.5).timeout
	
	BlueGemState = BlueGemStates.Wind


func StopWind():
	await get_tree().create_timer(5.0).timeout
	
	
	if WindDirection == -1:
		WindParticlesRight.emitting = false
	elif WindDirection == 1:
		WindParticlesLeft.emitting = false
	
	await get_tree().create_timer(0.5).timeout
	
	BlueGemState = BlueGemStates.Chase




func AddVeloctity():
	Player.velocity.x += WindDirection * WindPower 

func PlayerEnteredLasers(Body: Node2D):
	if Body.is_in_group("Player"):
		GameState.OpenInGameSettings()

func PlayerEnteredGem(Body: Node2D):
	if Body.is_in_group("Player"):
		GameState.OpenInGameSettings()
