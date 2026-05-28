extends Area2D

var RotateSpeed: int = 60
var RotateDirection: int = 1


@onready var CanonBarrelSpriteFoculPoint: Node2D = $BarrelFoculPoint
@onready var player: CharacterBody2D = $"../PlayerV2"

var CannonBallScene = preload("res://Scenes/Enemies/BossAttackProjectiles/cannon_ball.tscn")

var HasShot: bool = false

enum CannonStates {
	Idle,
	PlayerEntered,
	ShootPlayer,
}

var CannonState: CannonStates = CannonStates.Idle

func _process(_delta: float) -> void:
	match CannonState:
		CannonStates.Idle:
			RotateBarrel()
		CannonStates.PlayerEntered:
			RotateBarrel()
			CheckIfPlayerPressedSpace()
		CannonStates.ShootPlayer:
			ShootPlayer()

func RotateBarrel():
	CanonBarrelSpriteFoculPoint.rotation += deg_to_rad(RotateSpeed) * RotateDirection * get_process_delta_time()
	
	if CanonBarrelSpriteFoculPoint.rotation_degrees >= 60:
		RotateDirection = -1
	elif CanonBarrelSpriteFoculPoint.rotation_degrees <= -60:
		RotateDirection = 1

func CheckIfPlayerPressedSpace():
	if Input.is_action_just_pressed("Launch"):
		CannonState = CannonStates.ShootPlayer

func ShootPlayer():
	CannonState = CannonStates.Idle
	
	var CannonBallInstance = CannonBallScene.instantiate()
	CannonBallInstance.Init($BarrelFoculPoint.rotation)
	CannonBallInstance.global_position = global_position
	get_tree().current_scene.add_child(CannonBallInstance)
	
	$Camera2D.enabled = false
	
	HasShot = true


func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.PLayerState == body.PLayerStates.Dashing:
		CannonState = CannonStates.PlayerEntered
		body.queue_free()
		$Camera2D.enabled = true
		var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
		$"..".PlayerHealth = PlayerHealthBar.CurrentHealth

		ShootCountDown()

func ShootCountDown():
	await get_tree().create_timer(3.0).timeout
	if HasShot == false:
		CannonState = CannonStates.ShootPlayer
	
	HasShot = false
