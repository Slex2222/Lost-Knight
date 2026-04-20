extends TileMap


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func PlayerTouchesLava(body: Node2D) -> void:
	if body is CharacterBody2D:
		GameState.OpenInGameSettings()


const SPEED = 50

func _physics_process(delta):
	# movement script
	MoveLava(delta)


func MoveLava(delta):
	if GameState.current_level == "res://Scenes/Levels/Worlds/Nether/lv_3_nether.tscn":
		global_position.y -= SPEED * delta
