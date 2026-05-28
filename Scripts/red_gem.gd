extends Area2D

var Speed: int = 30

var RotationSpeed: int = 90

var LaserDirectionX = 1

enum RedGemStates {
	Chase,
	FireBalls,
	RedLasers,
}

var RedGemState: RedGemStates = RedGemStates.Chase

var CanDoAttack: bool = true

@onready var Player: CharacterBody2D = $"../../PlayerV2"

var FireBallScene = preload("res://Scenes/Enemies/BossAttackProjectiles/fire_ball.tscn")
var RedLaserWallScene = preload("res://Scenes/Enemies/BossAttackProjectiles/red_laser_wall.tscn")

var RNG = RandomNumberGenerator.new()

func _ready() -> void:
	await get_tree().create_timer(RNG.randf_range(1.0, 2.0)).timeout
	ChooseNextAttack()

func _process(_delta: float) -> void:
	match RedGemState:
		RedGemStates.Chase:
			Chase()
			Rotate()
			Player = $"../../PlayerV2"
		RedGemStates.FireBalls:
			SpawnFireballs(ChooseAmount())
			RedGemState = RedGemStates.Chase
		RedGemStates.RedLasers:
			SpawnRedLasers()



func Chase():
	if Player:
		var Direction = CalcDirection()
		
		global_position += Direction * Speed * get_process_delta_time()


func CalcDirection():
	if Player:
		return (Player.global_position - global_position).normalized()


func Rotate():
	rotation += deg_to_rad(RotationSpeed * get_process_delta_time())

func ChooseAmount():
	RedGemState = RedGemStates.Chase
	
	return RNG.randi_range(3, 5)

func SpawnFireballs(Amount):
	for y in range(Amount):
		if CanDoAttack:
			var FireBallStartRotation: int = 135
			
			for x in range(4):
				var FireBallInstance = FireBallScene.instantiate()
				FireBallInstance.rotation = deg_to_rad(FireBallStartRotation) + rotation
				FireBallInstance.global_position = global_position
				get_tree().current_scene.add_child(FireBallInstance)  # neutral parent
				
				FireBallStartRotation -= 90
			
			await get_tree().create_timer(RNG.randf_range(1.0, 2.0)).timeout
	
	ChooseNextAttack()

func SpawnRedLasers():
	var RedLaserWallInstance = RedLaserWallScene.instantiate()
	RedLaserWallInstance.Init(global_position, LaserDirectionX)
	get_tree().current_scene.add_child(RedLaserWallInstance)
	RedGemState = RedGemStates.Chase
	LaserDirectionX *= -1
	

func ChooseNextAttack():
	if CanDoAttack:
		if RNG.randi_range(0, 2):
			await get_tree().create_timer(RNG.randf_range(3.0, 4.0)).timeout
			RedGemState = RedGemStates.RedLasers
		else:
			await get_tree().create_timer(RNG.randf_range(4.0, 8.0)).timeout
			RedGemState = RedGemStates.FireBalls


func PlayerEnteredGem(Body: Node2D):
	if Body.is_in_group("Player"):
		DamagePlayer(-1)

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
