extends Node2D

var NetherPhase = 1
var SpawnNewFlyBy = true

var PlayerHealth: int = 6
var BossHealth: int = 4

enum BossfightNetherStates {
	idle,
	BlueDragonFlyBy,
	RedDragonFlyBy,
	BlueDragonFlyByWithGem,
	RedDragonFlyByWithGem,
}

var BossFightNetherState: BossfightNetherStates = BossfightNetherStates.idle

var RedDragonScene = preload("res://Scenes/Enemies/Bosses/Dragons/red_dragon.tscn")
var BlueDragonScene = preload("res://Scenes/Enemies/Bosses/Dragons/blue_dragon.tscn")

var RNG = RandomNumberGenerator.new()

func _ready() -> void:
	AddPlayerHealthSystem()
	
	StartPhase1()


func _process(_delta: float) -> void:
	match BossFightNetherState:
		BossfightNetherStates.idle:
			pass
		BossfightNetherStates.BlueDragonFlyBy:
			SpawnBlueDragon(false)
		BossfightNetherStates.RedDragonFlyBy:
			SpawnRedDragon(false)
		BossfightNetherStates.BlueDragonFlyByWithGem:
			SpawnBlueDragon(true)
		BossfightNetherStates.RedDragonFlyByWithGem:
			SpawnRedDragon(true)
	
	if SpawnNewFlyBy:
		SpawnNewFlyBy = false
		SpawnFlyBys()



func SpawnRedDragon(ShootGem: bool):
	var RedDragonInstance = RedDragonScene.instantiate()
	RedDragonInstance.Init(ShootGem)
	$Enemies.add_child(RedDragonInstance)
	
	BossFightNetherState = BossfightNetherStates.idle

func SpawnBlueDragon(ShootGem: bool):
	var RedDragonInstance = BlueDragonScene.instantiate()
	RedDragonInstance.Init(ShootGem)
	$Enemies.add_child(RedDragonInstance)
	
	BossFightNetherState = BossfightNetherStates.idle


func AddPlayerHealthSystem():
	var scene = preload("res://Scenes/Player/boss_fight_health_system.tscn")
	var instance = scene.instantiate()
	$PlayerV2.add_child(instance)
	
	DamagePlayer(PlayerHealth - 6)
	

func StartPhase1() -> void:
	BossFightNetherState = BossfightNetherStates.BlueDragonFlyByWithGem

func StartPhase2() -> void:
	BossFightNetherState = BossfightNetherStates.RedDragonFlyByWithGem
	NetherPhase = 2

func StartPhase3() -> void:
	SpawnBlueDragon(true)
	SpawnRedDragon(true)
	NetherPhase = 3

func SpawnFlyBys() -> void:
	await get_tree().create_timer(25.0).timeout
	if NetherPhase == 1:
		BossFightNetherState = BossfightNetherStates.BlueDragonFlyBy
	if NetherPhase == 2:
		BossFightNetherState = BossfightNetherStates.RedDragonFlyBy
	if NetherPhase == 3:
		if RNG.randi_range(0, 1):
			SpawnBlueDragon(false)
		else:
			SpawnRedDragon(false)
	
	
	SpawnNewFlyBy = true

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
