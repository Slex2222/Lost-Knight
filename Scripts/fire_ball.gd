extends Node2D

var Speed = 200

var Direction: Vector2

enum FireBallStates {
	Flying,
	Exploding,
	Idle
}

var FireBallState: FireBallStates = FireBallStates.Flying

@onready var ExplosionCollisionShape: CollisionShape2D = $Explosion/CollisionShape2D
@onready var BodyCollisionShape: CollisionShape2D = $Body/CollisionShape2D
@onready var AnimatedSprite: AnimatedSprite2D = $AnimatedSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Direction = Vector2.DOWN.rotated(rotation)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	match FireBallState:
		FireBallStates.Flying:
			Fly()
		FireBallStates.Exploding:
			Explode()
		FireBallStates.Idle:
			pass

func Fly():
	global_position += Speed * Direction * get_process_delta_time()

func Explode():
	FireBallState = FireBallStates.Idle
	
	BodyCollisionShape.disabled = true
	ExplosionCollisionShape.disabled = false
	
	AnimatedSprite.play("Explode")
	
	await AnimatedSprite.animation_finished
	
	queue_free()


func PlayerEnteredBody(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
	elif body is not CharacterBody2D:
		FireBallState = FireBallStates.Exploding


func PlayerEnteredExplosion(Body: Node2D) -> void:
	if Body.is_in_group("Player"):
		GameState.OpenInGameSettings()
