extends Area2D




func _on_body_entered(body: Node2D):
	$"../..".scale.x *= -1  
	print ("flipmap")
	$"../../Enemies".scale.x *= -1 
	$"../../Player".scale.x *= -1 
	$"../../Doors".scale.x *= -1 
	queue_free()
