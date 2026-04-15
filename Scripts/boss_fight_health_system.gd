extends CanvasLayer

var MaxHealth: int = 6
var CurrentHealth: int = MaxHealth

@onready var PlayerHealthBar: TextureProgressBar = $PlayerHealthBar

func UpdateHealth(DamagePoints: int):
	CurrentHealth += DamagePoints
	UpdateHealthBar()

func UpdateHealthBar():
	PlayerHealthBar.value = CurrentHealth
	
	if CurrentHealth <= 0: 
		GameState.OpenInGameSettings()
