extends CharacterBody2D

var Speed: int = 300

enum DunesDragonStates {
	idle,
	FlyBy,
	FlyByWithBirds,
	WindBreath
}

var DunesDragonState: DunesDragonStates = DunesDragonStates.idle

func _process(_delta: float) -> void:
	match DunesDragonState:
		DunesDragonStates.idle:
			pass
		DunesDragonStates.FlyBy:
			FlyBy()
		DunesDragonStates.FlyByWithBirds:
			FlyByWithBirds()
		DunesDragonStates.WindBreath:
			WindBreath()


func FlyBy():
	pass

func FlyByWithBirds():
	pass

func WindBreath():
	pass
