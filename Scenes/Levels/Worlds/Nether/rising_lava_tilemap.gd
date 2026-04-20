extends TileMap


func PlayerTouchesLava(body: Node2D) -> void:
	if body is CharacterBody2D:
		GameState.OpenInGameSettings()


@export var SPEED = 25

func _physics_process(delta):
	# movement script
	MoveLava(delta)


func MoveLava(delta):
	if GameState.current_level == "res://Scenes/Levels/Worlds/Nether/lv_5_nether.tscn":
		global_position.y -= SPEED * delta
