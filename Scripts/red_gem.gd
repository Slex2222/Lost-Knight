extends Area2D

var Speed: int = 40

var RotationSpeed: int = 90

enum RedGemStates {
	Chase,
	FireBalls,
	RedLasers,
}

var RedGemState: RedGemStates = RedGemStates.RedLasers


@onready var Player: CharacterBody2D = $"../../Player"

var FireBallScene = preload("res://Scenes/Enemies/BossAttackProjectiles/fire_ball.tscn")
var RedLaserWallScene = preload("res://Scenes/Enemies/BossAttackProjectiles/red_laser_wall.tscn")

var RNG = RandomNumberGenerator.new()

func _process(_delta: float) -> void:
	match RedGemState:
		RedGemStates.Chase:
			Chase()
			Rotate()
		RedGemStates.FireBalls:
			SpawnFireballs(ChooseAmount())
			RedGemState = RedGemStates.Chase
		RedGemStates.RedLasers:
			SpawnRedLasers()



func Chase():
	var Direction = CalcDirection()
	
	global_position += Direction * Speed * get_process_delta_time()


func CalcDirection():
	return (Player.global_position - global_position).normalized()


func Rotate():
	rotation += deg_to_rad(RotationSpeed * get_process_delta_time())

func ChooseAmount():
	RedGemState = RedGemStates.Chase
	
	return RNG.randi_range(3, 5)

func SpawnFireballs(Amount):
	for y in range(Amount):
		var FireBallStartRotation: int = 135
		
		for x in range(4):
			var FireBallInstance = FireBallScene.instantiate()
			FireBallInstance.rotation = deg_to_rad(FireBallStartRotation) + rotation
			FireBallInstance.global_position = global_position
			get_tree().current_scene.add_child(FireBallInstance)  # neutral parent
			
			FireBallStartRotation -= 90
		
		await get_tree().create_timer(RNG.randf_range(1.0, 2.0)).timeout

func SpawnRedLasers():
	var RedLaserWallInstance = RedLaserWallScene.instantiate()
	RedLaserWallInstance.Init(global_position)
	get_tree().current_scene.add_child(RedLaserWallInstance)
	RedGemState = RedGemStates.Chase

func PlayerEnteredGem(Body: Node2D):
	if Body.is_in_group("Player"):
		GameState.OpenInGameSettings()
