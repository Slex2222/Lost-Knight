extends Control


func SoundPressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/sound_interface.tscn")


func RestartPressed() -> void:
	get_tree().change_scene_to_file(GameState.GetCurrentLevel())
	GameState.InGameSettingOpen = false


func HomePressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/start_screen.tscn")


var TauntList: Array[String] = [
	"Probeer het te halen",
	"Als je niet valt, dan kan je het halen",
	"Ik zou even proberen wat rustiger te ademen",
	"Adem in, adem uit",
	"Heeeeeeeeeeee, rustig",
	"De deur is waar je moet zijn, niet hier",
	"Als je het level niet leuk vind, dan moet je bij Sven zijn",
	"Ik zou dit keer proberen om niet te vallen",
]


func _ready() -> void:
	randomize()
	$TortureText/Label.text = ChooseRandomTaunt()

func ChooseRandomTaunt() -> String:
	return TauntList.pick_random()
