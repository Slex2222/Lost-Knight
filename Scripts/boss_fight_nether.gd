extends Node2D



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
	
	StartPhase3()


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
	$Player.add_child(instance)
	

func StartPhase1() -> void:
	BossFightNetherState = BossfightNetherStates.BlueDragonFlyByWithGem

func StartPhase2() -> void:
	BossFightNetherState = BossfightNetherStates.RedDragonFlyByWithGem

func StartPhase3() -> void:
	SpawnBlueDragon(true)
	SpawnRedDragon(true)
