extends Camera2D

var RNG = RandomNumberGenerator.new()

var CamShakeOffset: Vector2

var ShakeStrength: float = 0
var ShakeFade: float = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ShakeStrength > 0:
		ShakeStrength = lerpf(ShakeStrength, 0, ShakeFade * delta)
	
		CamShakeOffset = Vector2(RNG.randf_range(-ShakeStrength, ShakeStrength), RNG.randf_range(-ShakeStrength - 50, ShakeStrength - 50))
	else:
		ShakeStrength = 0.0
		CamShakeOffset = Vector2(0, -50)
	offset = CamShakeOffset


func CameraShake(Shake_Strength, Shake_Fade) -> void:
	ShakeStrength = Shake_Strength
	ShakeFade = Shake_Fade
