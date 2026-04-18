extends CharacterBody2D

@export var GodMode: bool = false
@export var UnlockDash: bool = false
@export var UnlockWallJump: bool = false


const SPEED = 105
const JUMP_VELOCITY = -330.0

const WallJumpVelocityY = -330
const WallJumpVelocityX = 100

var DashSpeed = 350
var DashDirection := Vector2(0 , 0)  

const NormalAcceleration = 1000
const NormalFriction = 1000

const IceAccelaration = 100
const IceFriction = 20

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var cayotte_timer: Timer = $CayotteTimer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


var platform_velocity := Vector2.ZERO

var CanJump: bool = false
var WasOnFloor: bool = true

enum PLayerStates {
	Walking,
	Dashing
}

var PLayerState = PLayerStates.Walking



func _ready() -> void:
	if GameState.LatestCheckPointPos != null:
		global_position = GameState.LatestCheckPointPos
	GameState.CanDash = true


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and PLayerState != PLayerStates.Dashing and not is_on_wall():
		velocity += get_gravity() * delta 
		animated_sprite.play("Jump")
		if WasOnFloor:
			cayotte_timer.start()
		WasOnFloor = false
	
	if is_on_floor():
		CanJump = true
		WasOnFloor = true
		GameState.CanDash = true
	if UnlockWallJump:
		if is_on_wall():
			velocity.y = 0
			
			CanJump = true
			WasOnFloor = true
	
	if Input.is_action_just_pressed("Dash") and GameState.CanDash and UnlockDash:
		PLayerState = PLayerStates.Dashing
		Dash()
	
	
	if CanJump and not is_on_wall():
		# Handle jump.
		if Input.is_action_just_pressed("Jump"):
			velocity.y = JUMP_VELOCITY
			jump_sound.play()
			CanJump = false

	if UnlockWallJump:
		if CanJump and is_on_wall():
			# see if wall is on the left or the right
			var normal = get_wall_normal()
			if Input.is_action_just_pressed("Jump"):
				velocity = Vector2(WallJumpVelocityX * normal.x, WallJumpVelocityY)
				jump_sound.play()
				CanJump = false

	if PLayerState != PLayerStates.Dashing:
		# check if floortype is normal block and apply normal physics
		if GameState.FloorType == 0:
			Walk(SPEED, NormalFriction, NormalAcceleration, delta)
		
		elif GameState.FloorType == 1:
			Walk(SPEED, IceFriction, IceAccelaration, delta)

	move_and_slide()
	
	if Input.is_action_just_pressed("ScreenShot"):
		take_screenshot()


func Walk(Speed, Friction, Acceleration, Delta):
	# get input derection left = -1 and right = 1
	var direction := Input.get_axis("Left", "Right")
	if direction == 1:
		#velocity.x = direction * SPEED
		if GameState.FloorType == 1:
			velocity.x = move_toward(velocity.x, direction * Speed, Acceleration * Delta)
		elif GameState.FloorType == 0:
			velocity.x = Speed * direction 
		# switch player back
		animated_sprite.flip_h = false
	elif direction == -1:
		if GameState.FloorType == 1:
			velocity.x = move_toward(velocity.x, direction * Speed, Acceleration * Delta)
		elif GameState.FloorType == 0:
			velocity.x = Speed * direction 
		animated_sprite.flip_h = true
	else:
		velocity.x = move_toward(velocity.x, 0, Friction * Delta)
		animated_sprite.play("Idle")
			
	if not direction == 0:
		animated_sprite.play("Walking") 
		



func _on_cayotte_timer_timeout() -> void:
	CanJump = false

func Dash():
	DashDirection = Vector2(
	Input.get_axis("Left", "Right"),
	Input.get_axis("Jump", "Down")
	).normalized()
	
	animated_sprite.play("Dash")
	

	velocity = DashDirection * DashSpeed
	
	collision_shape_2d.position.y = 3.0
	collision_shape_2d.scale.y = 0.5
	
	if GodMode == false:
		GameState.CanDash = false



func DashAnimationFinished():
	if animated_sprite.animation == "Dash":
		PLayerState = PLayerStates.Walking
		collision_shape_2d.position.y = 1.5
		collision_shape_2d.scale.y = 1.0


func take_screenshot():
	await get_tree().process_frame
	var capture = get_viewport().get_texture().get_image()
	capture.save_png("user://screenshot.png")
