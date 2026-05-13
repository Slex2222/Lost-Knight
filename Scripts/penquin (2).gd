extends Area2D
@onready var Ray_Cast_Right: RayCast2D = $RayCastRight
@onready var Ray_Cast_Left: RayCast2D = $RayCastLeft
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D = $"../../Player"
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 40
enum PenquinStates {Walking, GoingDown, GoingUp, Sliding}
@onready var PenquinState = PenquinStates.Walking
var SlidingSpeed = 140
var max_SlidingSpeed = 140
var min_SlidingSpeed = SPEED
enum EyesStates {Awake, Tired}
@onready var EyesState = EyesStates.Awake



func DecidingSpeed():
	if PenquinState == PenquinStates.Sliding:
		SlidingSpeed += -1
	if PenquinState == PenquinStates.Walking:
		SlidingSpeed += 100
	SlidingSpeed = clamp(SlidingSpeed, min_SlidingSpeed, max_SlidingSpeed)


#Movement
var direction = -1
func _process(delta):
	DecidingSpeed()
	if PenquinState == PenquinStates.GoingDown: 
		if animated_sprite_2d.animation != "GoDown":
			ChooseDirection()
			animated_sprite_2d.play("GoDown")
			$HitboxPenquinBody.rotation = deg_to_rad(90)
			$HitboxPenquinBody.position.y += 4
	if PenquinState == PenquinStates.GoingUp:
		if animated_sprite_2d.animation != "GoUp":
			animated_sprite_2d.play("GoUp")
			$HitboxPenquinBody.rotation = deg_to_rad(0) 
			$HitboxPenquinBody.position.y += -4
	if PenquinState == PenquinStates.Walking:
		animated_sprite_2d.play("Walking") 
		if player.global_position.x < global_position.x:
			direction = -1
			animated_sprite.flip_h = true
		else: 
			direction = 1
			animated_sprite.flip_h = false
		if $RayCastRight.is_colliding():
			direction = -1
			animated_sprite.flip_h = true
		if $RayCastLeft.is_colliding():
			direction = 1
			animated_sprite.flip_h = false
		global_position.x += SPEED * delta * direction
	if PenquinState == PenquinStates.Sliding:
		animated_sprite_2d.play("Sliding")
		global_position.x += SlidingSpeed * delta * direction
		if $RayCastRight.is_colliding() or $RayCastLeft.is_colliding() or SlidingSpeed == SPEED:
			PenquinState = PenquinStates.GoingUp


func ChooseDirection ():
	if player.global_position.x < global_position.x:
		direction = -1
		animated_sprite.flip_h = true
	else: 
		direction = 1
		animated_sprite.flip_h = false

func PlayerEnteredPenquin(body: Node2D) -> void:
	if body is CharacterBody2D:
		GameState.OpenInGameSettings()

func UpponStublingIntoTheSeventhSenseOfTheAllOberservingPenquin(body: Node2D) -> void:
	if body is CharacterBody2D:
		if EyesState == EyesStates.Awake:
			PenquinState = PenquinStates.GoingDown
			EyesState = EyesStates.Tired
			Eyerest()

func Eyerest():
	await get_tree().create_timer(2.0).timeout
	EyesState = EyesStates.Awake

func _on_animated_sprite_2d_animation_finished():
	if animated_sprite_2d.animation == "GoDown":
		PenquinState = PenquinStates.Sliding
	if animated_sprite_2d.animation == "GoUp":
		PenquinState = PenquinStates.Walking
