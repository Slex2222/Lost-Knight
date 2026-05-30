extends Node2D

var Speed = 200

var Damage: int = -3

var CanMoveBig: bool = true
var CanMoveSmall: bool = false

@onready var LeftBig: Area2D = $Left/LeftBig
@onready var LeftSmall: Area2D = $Left/LeftSmall
@onready var RightBig: Area2D = $Right/RightBig
@onready var RightSmall: Area2D = $Right/RightSmall


func _ready() -> void:
	StartTimerToStartSmall()


func _process(_delta: float) -> void:
	if CanMoveBig:
		MoveBig()
	if CanMoveSmall:
		MoveSmall()


func MoveBig():
	LeftBig.global_position.x += Speed * get_process_delta_time()
	RightBig.global_position.x += -Speed * get_process_delta_time()

func MoveSmall():
	LeftSmall.global_position.x += Speed * get_process_delta_time()
	RightSmall.global_position.x += -Speed * get_process_delta_time()

func StartTimerToStartSmall():
	await get_tree().create_timer(0.2).timeout
	
	ActivateSmall()
	CanMoveSmall = true

func ActivateSmall():
	LeftSmall.get_node("CollisionShape2D").disabled = false
	LeftSmall.get_node("AnimatedSprite2D").visible = true
	RightSmall.get_node("CollisionShape2D").disabled = false
	RightSmall.get_node("AnimatedSprite2D").visible = true

func DamagePlayer():
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)

func LeftSmallHitWall(Body: Node2D):
	if Body is TileMap:
		StartDespawnTimer()

func StartDespawnTimer():
	await get_tree().create_timer(3.0).timeout
	
	queue_free()

func PlayerHitGroundSlam(Body: Node2D):
	if Body.is_in_group("Player"):
		DamagePlayer()
