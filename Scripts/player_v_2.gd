extends CharacterBody2D

@export var GodMode: bool = false
@export var UnlockDash: bool = false
@export var UnlockWallJump: bool = false

const SPEED = 105
const JUMP_VELOCITY = -330.0

const WallJumpVelocity = -330
const WallPushBack = 200

var DashSpeedHorizontal = 450
var DashSpeedVertical = 300
var DashDirection := Vector2(0 , 0)  

const NormalAcceleration = 2000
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
var WasOnWall: bool  = false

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
	if not UnlockWallJump:
		# Add the gravity.
		if not is_on_floor() and PLayerState != PLayerStates.Dashing:
			velocity += get_gravity() * delta
			animated_sprite.play("Jump")
			if WasOnFloor:
				cayotte_timer.start()
			WasOnFloor = false
	else: 
		if not is_on_floor() and PLayerState != PLayerStates.Dashing and not is_on_wall():
			velocity += get_gravity() * delta
			animated_sprite.play("Jump")
			if WasOnFloor or WasOnWall:
				cayotte_timer.start()
			WasOnFloor = false
			WasOnWall = false

	if is_on_floor():
		CanJump = true
		WasOnFloor = true
		GameState.CanDash = true
	
	
	if is_on_wall() and UnlockWallJump:
		if velocity.y < 0:
			velocity += get_gravity() * delta 
		else:
			velocity += get_gravity() * delta * 0.1
		CanJump = true
		WasOnWall = true
		GameState.CanDash = true

	
	if Input.is_action_just_pressed("Dash") and GameState.CanDash and UnlockDash:
		PLayerState = PLayerStates.Dashing
		Dash()
	
	# if is on ground or cayotte time 
	if CanJump:
		# Handle jump.
		if Input.is_action_just_pressed("Jump"):
			Jump()

	if PLayerState != PLayerStates.Dashing:
		# check if floortype is normal block and apply normal physics
		if GameState.FloorType == 0:
			Walk(SPEED, NormalFriction, NormalAcceleration, delta)
		
		elif GameState.FloorType == 1:
			Walk(SPEED, IceFriction, IceAccelaration, delta)

	move_and_slide()
	
	if is_on_wall_only() and UnlockWallJump and not PLayerState == PLayerStates.Dashing:
		$AnimatedSprite2D.play("Hang")
	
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
			velocity.x = move_toward(velocity.x, direction * Speed, Acceleration * Delta)
		# switch player back
		animated_sprite.flip_h = false
	elif direction == -1:
		if GameState.FloorType == 1:
			velocity.x = move_toward(velocity.x, direction * Speed, Acceleration * Delta)
		elif GameState.FloorType == 0:
			velocity.x = move_toward(velocity.x, direction * Speed, Acceleration * Delta)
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
	
	velocity = Vector2(DashDirection.x * DashSpeedHorizontal, DashDirection.y * DashSpeedVertical)
	
	collision_shape_2d.position.y = 3.0
	collision_shape_2d.scale.y = 0.5
	
	if GodMode == false:
		GameState.CanDash = false

func Jump():
	if not is_on_wall_only():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()
		CanJump = false
	
	elif is_on_wall() and UnlockWallJump:
		var wall_dir = get_wall_normal().x
		velocity.y = JUMP_VELOCITY
		velocity.x = wall_dir * WallPushBack

func DashAnimationFinished():
	if animated_sprite.animation == "Dash":
		PLayerState = PLayerStates.Walking
		collision_shape_2d.position.y = 1.5
		collision_shape_2d.scale.y = 1.0


func take_screenshot():
	print("trying to make screenshot")
	await get_tree().process_frame
	var capture = get_viewport().get_texture().get_image()
	capture.save_png("user://screenshot.png")
