extends Area2D

@onready var Player: CharacterBody2D = $".."

func PlayerEnteredBouncyLava(_Body: Node2D):
	DamagePlayer(-1)
	Player.velocity.y = -600

func DamagePlayer(Damage):
	var PlayerHealthBar = get_tree().get_first_node_in_group("PlayerHealthBossFight")
	
	PlayerHealthBar.UpdateHealth(Damage)
