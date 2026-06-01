extends Area2D


func PlayerEnteredLavaSpikes(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
