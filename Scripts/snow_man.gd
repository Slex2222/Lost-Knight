extends Area2D

const Speed: int = 100
var DirX: int = -1

enum SnowManStates {
	Walking,
	Shooting,
	Recharging,
}

var SnowManState: SnowManStates = SnowManStates.Walking

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D = $"../../Player"

var SnowManHeadScene = preload("res://Scenes/Enemies/BossAttackProjectiles/snow_man_head.tscn")

var IsReacharging: bool = false
var IsInShootingRange: bool = false


@onready var LeftRayCast: RayCast2D = $Left
@onready var RightRayCast: RayCast2D = $Right


func _process(delta: float) -> void:
	match SnowManState:
		SnowManStates.Walking:
			Walk(delta)
		SnowManStates.Shooting:
			Shoot()
		SnowManStates.Recharging:
			Recharge()

func Walk(delta):
	OffsetToMatchCollissionShapeNormal()
	animated_sprite_2d.play("Walking")
	
	global_position.x += Speed * DirX * delta
	
	CheckIfDirSwitch()



func Shoot():
	OffsetToMatchCollissionShape()

	if player.global_position.x > global_position.x:
		animated_sprite_2d.flip_h = true
	else:
		animated_sprite_2d.flip_h = false

	animated_sprite_2d.play("Shooting")
	await animated_sprite_2d.animation_finished
	
	SpawnHead()
	
	SnowManState = SnowManStates.Recharging

func Recharge():
	IsReacharging = true
	
	animated_sprite_2d.play("Regrowing")
	await animated_sprite_2d.animation_finished
	
	IsReacharging = false
	
	if not IsInShootingRange:
		SnowManState = SnowManStates.Walking
	else:
		SnowManState = SnowManStates.Shooting
	
	CheckIfDirSwitch()


func OffsetToMatchCollissionShape():
	animated_sprite_2d.position.x = 5

func OffsetToMatchCollissionShapeNormal():
	animated_sprite_2d.position.x = -1
	
func DetectionBoxEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if not IsInShootingRange:
			SnowManState = SnowManStates.Shooting
		
		IsInShootingRange = true


func DetectionBoxLeft(body: Node2D) -> void:
	if body.is_in_group("Player"):
		IsInShootingRange = false

func BodyEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
	elif body.is_in_group("Yeti"):
		queue_free()

func SpawnHead():
	var SnowmanHeadInstance = SnowManHeadScene.instantiate()
	
	SnowmanHeadInstance.Init(global_position, player.global_position)
	
	get_tree().current_scene.add_child(SnowmanHeadInstance)

func CheckIfDirSwitch():
	if not LeftRayCast.is_colliding():
		DirX = 1
		animated_sprite_2d.flip_h = true
	elif not RightRayCast.is_colliding():
		DirX = -1
		animated_sprite_2d.flip_h = false
