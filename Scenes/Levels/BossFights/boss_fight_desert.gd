extends Node2D

@onready var player: CharacterBody2D = $Player


func _ready():
	var scene = preload("res://Scenes/Player/boss_fight_health_system.tscn")
	var instance = scene.instantiate()
	player.add_child(instance)
	
	var PlayerCam = player.get_node("Camera2D")
	
	PlayerCam.zoom = Vector2(1, 1)
