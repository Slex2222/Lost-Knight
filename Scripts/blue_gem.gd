extends Area2D

var LaserRotationSpeed: float = 30


@onready var Lasers: Node2D = $Lasers
@onready var CollisionShapesLasers: Array[CollisionShape2D] = [$Lasers/LaserLD/CollisionShape2D, $Lasers/LaserRD/CollisionShape2D, $Lasers/LaserU/CollisionShape2D]

enum BlueGemStates  {
	Chase,
	Lasers,
	Wind,
	Shockwaves,
	RotatingLasers
}

var BlueGemState: BlueGemStates = BlueGemStates.Lasers

func _process(delta: float) -> void:
	match BlueGemState:
		BlueGemStates.Chase:
			pass
		BlueGemStates.Lasers:
			StartLasers()
		BlueGemStates.Wind:
			pass
		BlueGemStates.Shockwaves:
			pass
		BlueGemStates.RotatingLasers:
			Rotate()


func StartLasers():
	Lasers.visible = true
	
	for x in CollisionShapesLasers:
		x.disabled = false
	
	BlueGemState = BlueGemStates.RotatingLasers
	StopRotateLasersTimer()
	SwitchLaserRotationDirTimer()

func StopLasers():
	Lasers.visible = false
	
	for x in CollisionShapesLasers:
		x.disabled = true

func Rotate():
	rotation += deg_to_rad(LaserRotationSpeed * get_process_delta_time())

func SwitchLaserRotationDirTimer():
	await get_tree().create_timer(4.0).timeout
	
	LaserRotationSpeed = 0 
	
	await get_tree().create_timer(0.5).timeout
	
	LaserRotationSpeed = -30

func StopRotateLasersTimer():
	await get_tree().create_timer(8.0).timeout
	
	BlueGemState = BlueGemStates.Chase
	StopLasers()
	LaserRotationSpeed *= -1 
	rotation = 0
