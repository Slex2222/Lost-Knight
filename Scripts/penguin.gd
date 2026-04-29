extends Area2D




func PlayerEnterdHitbox(body: Node2D) -> void:
	if body is CharacterBody2D:
		GameState.OpenInGameSettings()




func PlayerEnteredDetectionHitbox(body: Node2D) -> void:
	pass # Replace with function body.
