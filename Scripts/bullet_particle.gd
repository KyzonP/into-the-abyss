extends CPUParticles2D


func _on_finished():
	get_parent().removeMoveNodes(self)
	
	queue_free()
	pass # Replace with function body.
