extends Area2D

@export_group("Choose Dialog")
@export var Tutorial: bool = true
@export var CactusBoss: bool = false
@export var IntroduceWallJump: bool = false
@export var IntroduceDash: bool = false
@export var IntroduceYeti: bool = false
@export var IntroduceDragons: bool = false


func PlayerEntered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if Tutorial:
			Dialogic.start("PriestTutorial")
		elif CactusBoss:
			Dialogic.start("PriestCactusBoss")
		elif IntroduceWallJump:
			Dialogic.start("PriestIntroduceWallJump")
		elif IntroduceDash:
			Dialogic.start("PriestIntroduceDash")
			$"../Player".UnlockDash = true
		elif IntroduceYeti:
			Dialogic.start("PriestIntroduceYeti")
		elif IntroduceDragons:
			Dialogic.start("PriestIntroduceDragon")
