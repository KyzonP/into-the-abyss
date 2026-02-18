extends Area2D

@onready var game = get_parent().get_parent()

@export var points = 500

var triggered = false

var exploding = false
var specificTimer = 0.0
var specificTimerMax = 0.5

func _ready():
	self.connect("body_entered", Callable(get_parent().get_parent(), "endGame"))
	
func _physics_process(delta):
	if exploding:
		specificTimer += delta
		if specificTimer >= specificTimerMax:
			$Sprite2D.play("destroyed")

func destroy():
	if !triggered:
		triggered = true
		
		exploding = true
		
		$Explosion.play()
		
		$Specific.emitting = true
		$AllOver.emitting = true
		#$Sprite2D.play("destroyed")
		$CollisionShape2D.disabled = true
		
		self.disconnect("body_entered", Callable(get_parent().get_parent(), "endGame"))
		
		
		game.increaseScore(points)
		game.nextLevel()
		#queue_free()


func _on_specific_finished():
	exploding = false
	$AllOver.emitting = false
