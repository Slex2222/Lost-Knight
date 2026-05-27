extends CanvasLayer

var MaxHealth: int = 6
var CurrentHealth: int = MaxHealth

@onready var PlayerHealthBar: TextureProgressBar = $PlayerHealthBar

var CanBeHit: bool = true

func UpdateHealth(DamagePoints: int):
	if CanBeHit:
		CurrentHealth += DamagePoints
		UpdateHealthBar()

func UpdateHealthBar():
	PlayerHealthBar.value = CurrentHealth
	
	if CurrentHealth <= 0: 
		GameState.OpenInGameSettings()
	
	CanBeHit = false
	await get_tree().create_timer(0.5).timeout
	CanBeHit = true
