extends TextureProgressBar


func BossTakeDamage(Damage): 
	value -= Damage
	if value == 2:
		for child in $"../../Gems".get_children():
			child.queue_free()
		for child in $"../../Enemies".get_children():
			child.queue_free()
		$"../../Wind/WindParticlesL/GPUParticles2D".emitting = false
		$"../../Wind/WindParticlesR/GPUParticles2D".emitting = false
		$"../..".StartPhase2()
	
	if value == 0:
		get_tree().call_deferred("change_scene_to_file", "res://Scenes/UI/nether_levels_ui.tscn")
