extends Node2D

var LevelStatesPhase1 = [
	"FlyBy",
	"FlyByWithBirds",
	"Birds",
	"GemStone"
]

var LevelStatesPhase2 = [
	"FlyBy",
	"FlyByWithBirds",
	"Birds",
	"WallClose"
]

var LevelStatesPhase3 = [
	"WindBreath"
]

enum Phases {
	LevelStatesPhase1,
	LevelStatesPhase2,
	LevelStatesPhase3
}

var LevelState = LevelStatesPhase1.idle
var Phase = Phases.LevelStatesPhase1
