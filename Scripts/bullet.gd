extends Area2D

@export var speed = 140

var bulparticle = preload("res://Prefabs/bulletParticle.tscn")

var particleTimer = 0.0
var particleTimerMax = 0.2

func _physics_process(delta):
	position.y -= speed * delta
	
	particleTimer += delta
	if particleTimer >= particleTimerMax:
		particleTimer = 0.0
		spawnParticle()
	
func destroy():
	queue_free()
	
func spawnParticle():
	var particle = bulparticle.instantiate()
	get_parent().add_child(particle)
	particle.global_position = self.global_position
	particle.emitting = true
	get_parent().moveNodes.append(particle)


func _on_area_entered(area):
	if area.is_in_group("Enemy") || area.is_in_group("Bridge"):
		if area.is_in_group("Enemy"):
			if !area.active:
				return
		area.destroy()
		
	queue_free()
