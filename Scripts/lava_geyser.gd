extends Area2D



@onready var earth_sensor: CollisionShape2D = $EarthSense/EarthSensor
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var GeyserBody: CharacterBody2D = $GeyserBody
@onready var BurnedToLava: Area2D = $BurnedToLava
@onready var Explosion: Area2D = $Explosion
@onready var EarthSense: Area2D = $EarthSense
@onready var WallCollider: RayCast2D = $WallCollider
@onready var CanShoot = false
@onready var PlayerInRange = false
@onready var Shootable = false
enum LoadedStates {Loaded, Unloaded}
@onready var LoadedState = LoadedStates.Loaded
@onready var player: CharacterBody2D = $"../../Player"
enum GeyserStates {Smoking, Shooting, Growing}
@onready var GeyserState = GeyserStates.Smoking

var CometScene = preload("res://Scenes/Enemies/comet_geyser.tscn")

func _ready() -> void:
	HitboxCocktailSmoking()

func HitboxCocktailShooting():
	GeyserBody.set_collision_layer_value(1, false)
	BurnedToLava.set_collision_mask_value(1, false)
	Explosion.set_collision_mask_value(1, true)
	EarthSense.set_collision_mask_value(1, false)
func HitboxCocktailSmoking(): 
	GeyserBody.set_collision_layer_value(1, true)
	BurnedToLava.set_collision_mask_value(1, true)
	Explosion.set_collision_mask_value(1, false)
	EarthSense.set_collision_mask_value(1, true)
func HitboxCocktailGrowing(): 
	GeyserBody.set_collision_layer_value(1, true)
	BurnedToLava.set_collision_mask_value(1, true)
	Explosion.set_collision_mask_value(1, false)
	EarthSense.set_collision_mask_value(1, true)

func _process(delta: float):
	CheckIfCanShootFunc()
	IsPlayerShootable()
	if GeyserState == GeyserStates.Smoking:
		HitboxCocktailSmoking()
		animated_sprite_2d.play("Smoking")
	if GeyserState == GeyserStates.Shooting:  
		HitboxCocktailShooting()
		animated_sprite_2d.play("Shooting")
		await animated_sprite_2d.animation_finished
		LoadComet()
	if GeyserState == GeyserStates.Growing:
		HitboxCocktailGrowing() 
		animated_sprite_2d.play("Growing")
		Loading()



#Entering hitbox results in death
func PlayerBurnedToLava(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
func PlayerBlownByExplosion(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()

#If everything checks out, geyser will shoot: 
#checking if player is in range 
func PlayerEnteredEarthSense(body: Node2D) -> void: 
	if body.is_in_group("Player"):
		PlayerInRange = true
func PlayerLeftEarthSense(body: Node2D) -> void:
	if body.is_in_group("Player"):
		PlayerInRange = false
#check of er blok tussen zit
func CheckIfCanShootFunc():
	WallCollider.target_position = to_local(player.global_position) + Vector2(0, -16)
	WallCollider.force_raycast_update()
	if WallCollider.is_colliding():
		var collider = WallCollider.get_collider()
		if collider == player:
			CanShoot = true
		else:
			CanShoot = false
	else:
		CanShoot = false

#conclusie
func IsPlayerShootable():
	if CanShoot and PlayerInRange and LoadedState == LoadedStates.Loaded and GeyserState == GeyserStates.Smoking: 
		GeyserState = GeyserStates.Shooting
		LoadedState = LoadedStates.Unloaded

func Loading():
	await get_tree().create_timer(4.0).timeout
	LoadedState = LoadedStates.Loaded


func _on_animated_sprite_2d_animation_finished():
	if animated_sprite_2d.animation == "Shooting":
		GeyserState = GeyserStates.Growing
	if animated_sprite_2d.animation == "Growing":
		GeyserState = GeyserStates.Smoking


func LoadComet():
	var CometInstance = CometScene.instantiate()
	CometInstance.Init(player.global_position, global_position)
	$Comets.add_child(CometInstance)
