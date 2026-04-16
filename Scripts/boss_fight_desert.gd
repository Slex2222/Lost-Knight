extends Node2D

@onready var player: CharacterBody2D = $Player


func _ready():
	AddPlayerHealthSystem()
	
	SetCameraOffset()

func AddPlayerHealthSystem():
	var scene = preload("res://Scenes/Player/boss_fight_health_system.tscn")
	var instance = scene.instantiate()
	player.add_child(instance)

func SetCameraOffset():
	var PlayerCam = player.get_node("Camera2D")
	
	PlayerCam.offset.y -= 50
