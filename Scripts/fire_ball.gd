extends Area2D

var Speed = 130

var Direction: Vector2

enum FireBallStates {
	Flying,
	Exploding,
	Idle
}

var FireBallState: FireBallStates = FireBallStates.Flying
@onready var AnimatedSprite: AnimatedSprite2D = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Direction = Vector2.DOWN.rotated(rotation)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	match FireBallState:
		FireBallStates.Flying:
			Fly(delta)
		FireBallStates.Exploding:
			Explode()
		FireBallStates.Idle:
			pass

func Fly(delta):
	global_position += Speed * Direction * delta

func Explode():
	FireBallState = FireBallStates.Idle
	
	AnimatedSprite.play("Explode")
	
	await AnimatedSprite.animation_finished
	
	queue_free()


func PlayerEnteredBody(Body: Node2D):
	if Body.is_in_group("Player"):
		DamagePlayer(-1)

	elif Body is not CharacterBody2D:
		FireBallState = FireBallStates.Exploding

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
