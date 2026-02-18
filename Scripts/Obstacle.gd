extends Area2D

# If enemy is moving side to side
var moving = false
# If enemy is moving right (true) or left (false)
var forward = true
var startForward
# Which point on the y axis the enemy reaches before it starts moving
@export var movePoint = -140
# Base speed of enemy
@export var baseSpeed = 130.0
# If an enemy is a jet or not
var jet = false
var boat = false
var heli = false

# Score for defeating enemy - depends on type
@export var points = 0
@onready var game = get_parent().get_parent()

# Tracking if defeated or not
var active = true
# Starting position of enemy (for reset)
var startPos

# Remaining sprite, shadow and collider
var sprite
var collider
var shadow

# Determine starting direction of enemy, type of enemy, and start them moving if they are a jet
func _ready():
	forward = determineSide()
	startForward = forward
	
	
	determineType()
	
	if !forward:
		sprite.flip_h = true
		shadow.flip_h = true
		
		if boat:
			$BoatParticles.direction = Vector2(1,0)
	
	if jet:
		moving = true
		$JetSound.play()
		
func determineType():
	var type = Nedact.rng.randi_range(0,2)
	if type == 0:
		### Setup boat ###
		points = 60
		
		sprite = $BoatSprite
		collider = $BoatCollider
		shadow = $BoatShadow
		
		$HeliSprite.queue_free()
		$HeliShadow.queue_free()
		$HeliSound.queue_free()
		$JetSprite.queue_free()
		$JetShadow.queue_free()
		$JetSound.queue_free()
		$HeliJetCollider.queue_free()
		
		boat = true
		
		baseSpeed = 120.0
		

	elif type == 1:
		### Setup heli ###
		points = 30
		
		sprite = $HeliSprite
		collider = $HeliJetCollider
		shadow = $HeliShadow
		
		$BoatSprite.queue_free()
		$BoatShadow.queue_free()
		$BoatSound.queue_free()
		$JetSprite.queue_free()
		$JetShadow.queue_free()
		$JetSound.queue_free()
		$BoatCollider.queue_free()
		
		$BoatParticles.queue_free()
		$BoatIdle.queue_free()
		
		heli = true
		
		baseSpeed = 80.0
		

	elif type == 2:
		### Setup jet - anim, becoming jet, etc ###
		points = 100
		
		sprite = $JetSprite
		collider = $HeliJetCollider
		shadow = $JetShadow
		
		$BoatSprite.queue_free()
		$BoatShadow.queue_free()
		$BoatSound.queue_free()
		$BoatCollider.queue_free()
		$HeliSprite.queue_free()
		$HeliShadow.queue_free()
		$HeliSound.queue_free()
		
		
		$BoatParticles.queue_free()
		$BoatIdle.queue_free()
		jet = true
	
# Return enemy to starting position (relative to parent)
func reset():
	self.position = startPos
	forward = startForward
	sprite.flip_h = !forward
	shadow.flip_h = !forward
	
	active = true
	collider.disabled = false
	sprite.visible = true
	shadow.visible = true
	
	if boat:
		$BoatIdle.emitting = true
		
		if forward:
			$BoatParticles.direction = Vector2(-1,0)
		else:
			$BoatParticles.direction = Vector2(1,0)
	
	if !jet:
		moving = false
	
	
func _physics_process(delta):
	if startPos == null:
		startPos = position
	
	if active:
		if moving:
			if forward:
				position.x += baseSpeed * delta
			else:
				position.x -= baseSpeed * delta
		else:
			if global_position.y >= movePoint and Nedact.level > 1:
				moving = true
				if boat:
					sprite.play("moving")
					shadow.play("default")
					$BoatParticles.emitting = true
					$BoatIdle.emitting = false
					
					$BoatSound.play()
	
func determineSide():
	var side = Nedact.rng.randi_range(0,1)
	if (side == 0):
		return true
	else:
		return false
		
func destroy():
	$DeathParticles.emitting = true
	
	$DeathParticles.restart()
	
	active = false
	collider.disabled = true
	sprite.visible = false
	shadow.visible = false
	if boat:
		$BoatParticles.emitting = false
		$BoatIdle.emitting = false
		$BoatSound.play()
	if heli:
		$HeliParticles.emitting = true
	if jet:
		$JetSound.stop()
		
	$Death.play()
		
	game.increaseScore(points)

func _on_area_entered(area):
	if active:
		if !jet:
			if area.is_in_group("Bank"):
				forward = !forward
				sprite.flip_h = !sprite.flip_h
				shadow.flip_h = !shadow.flip_h
				
				if boat:
					
					$BoatParticles.direction = $BoatParticles.direction * -1
					$BoatParticles.restart()
					
		else:
			if area.is_in_group("Edge"):
				forward = !forward
				sprite.flip_h = !sprite.flip_h
				shadow.flip_h = !shadow.flip_h
				
			if area.is_in_group("Bank"):
				$JetShadow.position.y = 24
				
		if area.is_in_group("Player"):
			get_parent().get_parent().endGame(area)


func _on_area_exited(area):
	if jet:
		if area.is_in_group("Bank"):
			$JetShadow.position.y = 32


func _on_boat_shadow_animation_finished():
	if shadow.animation == "default":
		shadow.play("moving")


func _on_heli_sprite_animation_looped():
	if active:
		$HeliSound.play()
