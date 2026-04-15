extends CanvasLayer

var MaxHealth: int = 6
var CurrentHealth: int = MaxHealth

@onready var heart1: TextureProgressBar = $Heart1
@onready var heart_2: TextureProgressBar = $Heart2
@onready var heart_3: TextureProgressBar = $Heart3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	UpdateHealth(5)


func UpdateHealth(DamagePoints: int):
	CurrentHealth -= DamagePoints
	UpdateHealthBar()

func UpdateHealthBar():
	if CurrentHealth == 5 or CurrentHealth == 6:
		heart_3.value = CurrentHealth -  4
	elif CurrentHealth == 3 or CurrentHealth == 4:
		heart_3.value = 0
		heart_2.value = CurrentHealth -2
	elif CurrentHealth == 1 or CurrentHealth == 2:
		heart_3.value = 0
		heart_2.value = 0
		heart1.value = CurrentHealth
	elif CurrentHealth == 0:
		GameState.OpenInGameSettings()
