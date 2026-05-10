extends TextureProgressBar


@onready var YetiBoss: CharacterBody2D = $"../.."


func Update():
	value = YetiBoss.CurrentHealth
