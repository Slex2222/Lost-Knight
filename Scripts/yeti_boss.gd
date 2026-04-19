extends CharacterBody2D






func PlayerEntered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GameState.OpenInGameSettings()
