extends Area2D

var Speed: int 
var Direction: int 


func Init(speed: int, direction: int):
	Speed = speed
	Direction = direction


func _physics_process(delta: float) -> void:
	global_position.x += Speed * Direction * delta
