extends Area2D

var Speed: int = 500
var Direction: Vector2

var RotateSpeed: int = 30

var PlayerScene = preload("res://Scenes/Player/player.tscn")

func Init(Angle):
	Direction = Vector2.UP.rotated(Angle)

func _ready() -> void:
	$Camera2D.enabled = true

func _process(_delta: float) -> void:
	Fly()
	RotateBall()

func Fly():
	global_position += Speed * Direction * get_process_delta_time()

func RotateBall():
	rotation += deg_to_rad(RotateSpeed) * get_process_delta_time()

func TurnOnPlayer():
	var PlayerInstance = PlayerScene.instantiate()
	PlayerInstance.global_position = global_position
	PlayerInstance.UnlockDash = true
	PlayerInstance.UnlockWallJump = true
	PlayerInstance.global_position.y += 32
	get_tree().current_scene.add_child(PlayerInstance)
	$"..".AddPlayerHealthSystem()
	
	$Camera2D.enabled = false

func BodyEntered(Body: Node2D) -> void:
	if Body is TileMap:
		TurnOnPlayer()
		queue_free()

func DragonEntered(_area: Area2D) -> void:
	DamageDragon()


func DamageDragon():
	$"../BossHealthBar/ProgressBar".BossTakeDamage(1)
