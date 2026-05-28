extends TextureProgressBar


func BossTakeDamage(Damage): 
	value -= Damage
	if value == 3:
		for child in $"../../Gems".get_children():
			child.queue_free()
		for child in $"../../Enemies".get_children():
			child.queue_free()
		$"../../Wind/WindParticlesL/GPUParticles2D".emitting = false
		$"../../Wind/WindParticlesR/GPUParticles2D".emitting = false
		$"../..".StartPhase2()
