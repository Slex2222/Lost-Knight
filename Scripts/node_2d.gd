extends Node2D

enum PenguinStates{
	Walking,
	GoingDown,
	Sliding,
	GoingUp,
	Idle,
}

var PenguinState: PenguinStates = PenguinStates.Walking


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match PenguinState:
		PenguinStates.Walking:
			pass
		PenguinStates.GoingDown:
			pass
		PenguinStates.Sliding:
			pass
		PenguinStates.GoingUp:
			pass
		PenguinStates.Idle:
			pass
