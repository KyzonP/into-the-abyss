extends CharacterBody2D

@export var horSpeed = 200
@export var friction = 0.1
@export var acceleration = 0.1

# For joystick input
var joystick_vector = Vector2.ZERO
var mobile = false
var mobileShootPause = false

var bullet = preload("res://Prefabs/bullet.tscn")

# Animation #
@onready var bodyAnim = $Body
@onready var wingAnim = $Wings
@onready var shadowAnim = $Shadow

# For respawn/cutscene
var active = false

func _input(event):
	if Input.is_action_just_pressed("shoot"):
		spawnBullet()
	
func get_horizontal_input():
	var input = Vector2()
	if Input.is_action_pressed("move_right"):
		input.x +=1
	if Input.is_action_pressed("move_left"):
		input.x -=1
		
	return input
	
func get_joystick_input():
	var input = Vector2()
	
	if abs(joystick_vector.y) < abs(joystick_vector.x):
		if joystick_vector.x < 0:
			input.x -= 0.01
		elif joystick_vector.x > 0:
			input.x += 0.01
	
	return input
	
func _on_joystick_moved(v):
	joystick_vector = v
	
func _on_joystick_released():
	joystick_vector = Vector2.ZERO
	
func _physics_process(delta):
	### HORIZONTAL MOVEMENT ###
	if active:
		var direction
		if mobile:
			direction = get_joystick_input()
		else:
			direction = get_horizontal_input()
		
		if direction.length() > 0:
			velocity = velocity.lerp(direction.normalized() * horSpeed, acceleration)
		else:
			velocity = velocity.lerp(Vector2.ZERO, friction)
			
		move_and_slide()
		
		### ANIMATION ###
		if direction.length() > 0:
			if direction.x > 0:
				animPlayer("Right")
			elif direction.x < 0:
				animPlayer("Left")
		else:
			animPlayer("Forward")
	
func shoot():
	if !mobile:
		spawnBullet()
	else:
		if !mobileShootPause:
			mobileShootPause = true
			spawnBullet()
	
			
func resetShoot():
	mobileShootPause = false
	
func spawnBullet():
	$Shoot.play()
	
	var bullet = bullet.instantiate()
	get_parent().add_child(bullet)
	bullet.global_position = self.global_position
	
func animPlayer(dir):
	if dir == "Forward":
		if bodyAnim.animation == "left":
			bodyAnim.play("leftReverse")
		elif bodyAnim.animation == "leftReverse":
			if !bodyAnim.is_playing():
				bodyAnim.play("default")
				
		if bodyAnim.animation == "right":
			bodyAnim.play("rightReverse")
		elif bodyAnim.animation == "rightReverse":
			if !bodyAnim.is_playing():
				bodyAnim.play("default")

	elif dir == "Left":
		if bodyAnim.animation == "right":
			bodyAnim.play("rightReverse")
		elif bodyAnim.animation == "rightReverse":
			if !bodyAnim.is_playing():
				bodyAnim.play("left")
		elif bodyAnim.animation == "default":
			bodyAnim.play("left")
		
	elif dir == "Right":
		if bodyAnim.animation == "left":
			bodyAnim.play("leftReverse")
		elif bodyAnim.animation == "leftReverse":
			if !bodyAnim.is_playing():
				bodyAnim.play("right")
		elif bodyAnim.animation == "default":
			bodyAnim.play("right")

# Starting the game's reset
func startReset():
	$Explosion.emitting = true
	$Explosion2.play()
	bodyAnim.visible = false
	shadowAnim.visible = false
	wingAnim.visible = false
	
	active = false


func finishReset():
	bodyAnim.visible = true
	shadowAnim.visible = true
	wingAnim.visible = true
	
func endGame():
	$Explosion.emitting = true
	$Explosion2.play()
	bodyAnim.visible = false
	shadowAnim.visible = false
	wingAnim.visible = false
	
	active = false


func _on_wings_animation_looped():
	$Wings2.play()
