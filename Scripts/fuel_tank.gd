extends Area2D

var fuelRate = 15
var fueling = false
var active = true
@export var points = 80

@onready var game = get_parent().get_parent()

func _physics_process(delta):
	if fueling and active:
		game.adjustFuel(fuelRate * delta)

func _on_body_entered(body):
	if body.is_in_group("Player"):
		fueling = true
		
		$Charge.play()

func _on_body_exited(body):
	if body.is_in_group("Player"):
		fueling = false
		
		$Charge.stop()

# Destroying doesn't actually kill the tank, it just makes it invisible and inactive, so it can easily be 'respawned' later
func destroy():
	$Explosion.emitting = true
	
	$Explosion2.play()
	
	fueling = false
	active = false
	$CollisionShape2D.disabled = true
	$Sprite2D.visible = false
	$Shadow.visible = false
	game.increaseScore(points)

func reset():
	active = true
	$CollisionShape2D.disabled = false
	$Sprite2D.visible = true
	$Shadow.visible = true
