extends Node2D

var Speed: int = -100

# 1 = right and - = left
var Direction = 1

var RNG = RandomNumberGenerator.new()

var HalfWay: bool = false

func Init(Position: Vector2, direction: int):
	Direction = direction
	global_position = Vector2(800 * Direction, Position.y + RNG.randf_range(-50.0, 50.0))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position.x += Speed * Direction * delta
	
	CheckPosition()

func CheckPosition():
	if global_position.x < 50 and global_position.x > -50:
		HalfWay = true
	if HalfWay and (global_position.x > 500 or global_position.x < -500):
		$"../Gems/RedGem".ChooseNextAttack()
		queue_free()
		

func PlayerEnteredLasers(Body: Node2D):
	if Body.is_in_group("Player"):
		DamagePlayer(-1)

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
