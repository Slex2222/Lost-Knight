extends TextureProgressBar


@onready var cactus_boss_1: Area2D = $"../.."


func Update():
	value = cactus_boss_1.CurrentHealth
