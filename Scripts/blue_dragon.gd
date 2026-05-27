extends Node2D

var Speed: int = 100
var DirectionX: int = 1

enum RedDragonStates {
	Flying,
	TryToShoot,
	Shooting,
}

var RedDragonState: RedDragonStates = RedDragonStates.Flying

var RedGemScene = preload("res://Scenes/Enemies/BossAttackProjectiles/blue_gem.tscn")

func Init(ShootGem: bool):
	if ShootGem:
		RedDragonState = RedDragonStates.TryToShoot
	
	global_position.x = -800


func _physics_process(delta: float) -> void:
	match RedDragonState:
		RedDragonStates.Flying:
			Fly(delta, false)
		RedDragonStates.TryToShoot:
			Fly(delta, true)
		RedDragonStates.Shooting:
			Shoot()
	


func Fly(delta: float, CheckToShoot: bool) -> void:
	global_position.x += Speed * DirectionX * delta
	
	if global_position.x > 900 or global_position.x < -900:
		queue_free()
	
	if CheckToShoot:
		if global_position.x <= 50 and global_position.x >= -50:
			RedDragonState = RedDragonStates.Shooting
	

func Shoot():
	RedDragonState = RedDragonStates.Flying
	
	$AnimatedSprite2D.play("Shoot")
	await $AnimatedSprite2D.animation_finished
	
	$AnimatedSprite2D.play("Fly")
	
	var RedGemInstance = RedGemScene.instantiate()
	RedGemInstance.global_position = global_position
	$"../../Gems".add_child(RedGemInstance)  # neutral parent

func PlayerEnteredDragon(Body: Node2D):
	if Body.is_in_group("Player"):
		GameState.OpenInGameSettings()
