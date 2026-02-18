extends Node2D

var baseSpeed = 130.0
@export var defaultSpeed = 130.0
var currentSpeed = 0.0
@export var friction = 0.1
@export var acceleration = 0.1

@onready var player = $Player

var moveNodes

var lives = 3
var score = 0
var fuel = 100
var fuelMax = 100
var fuelDrainRate = 2

# UI variables #
@onready var livesText = $Lives
@onready var scoreText = $Score
@onready var fuelText = $Fuel
@onready var levelText = $LevelText
@onready var highScoreText = $HighScore

@onready var fuelBar = $FuelBar

# Level stuff #
var pastLevel
var currentLevel
var upcomingLevel

var level = preload("res://Prefabs/level.tscn")

# For joystick input #
var joystick_vector = Vector2.ZERO
var mobile = false

# Opening 'cutscene' thing and game over var #
var active = false
var gameOver = false
var gameOverTimer = 0.0
var gameOverTimerMax = 3.0

# Move position
var moveY = 55

func _ready():
	currentSpeed = defaultSpeed
	
	moveNodes = get_tree().get_nodes_in_group("Move")
	
	pastLevel = $Level0
	currentLevel = $Level1
	upcomingLevel = $Level2
	
	if checkMobile():
		connectJoystick()
		player.mobile = true
		mobile = true
		
		$Keyboard.queue_free()
		
		$Restart.text = "[center]Tap to Restart!"
	else:
		$TouchJoystick.queue_free()
		$touch_button.queue_free()
		
	# Quickly removing the bridge in level 1 so the player doesnt die instantly
	$Level0.get_node("Bridge").queue_free()
	
	# High Score UI
	highScoreText.text = "High Score: " + str(int(Nedact.highScore))
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fuelBar, "value", 100.0, 1.5)
	
func checkMobile():
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	else:
		return false
	
func connectJoystick():
	# Connect joystick to player
	$TouchJoystick/JoyStick.connect("joystick_moved", Callable(player, "_on_joystick_moved"))
	$TouchJoystick/JoyStick.connect("joystick_released", Callable(player, "_on_joystick_released"))
	
	# Connect joystick to self
	$TouchJoystick/JoyStick.connect("joystick_moved", Callable(self, "_on_joystick_moved"))
	$TouchJoystick/JoyStick.connect("joystick_released", Callable(self, "_on_joystick_released"))
	
	### Hard coded fix to the button issue ###
	$touch_button.connect("pressed", Callable($TouchJoystick/Jotstick, "setIgnoreTouch"))
	$touch_button.connect("released", Callable($TouchJoystick/Jotstick, "setIgnoreTouch"))

func _physics_process(delta):
	### WORLD SPEED ###
	if active and !gameOver:
		var direction
		if !mobile:
			direction = get_vertical_input()
		else:
			direction = get_joystick_input()
		if direction > 0:
			currentSpeed = lerp(currentSpeed, defaultSpeed * 2, acceleration)
			adjustFuel(-fuelDrainRate * 2 * delta)
			
			player.wingAnim.speed_scale = 1.25
			player.shadowAnim.speed_scale = 1.25
			
		elif direction < 0:
			currentSpeed = lerp(currentSpeed, defaultSpeed / 2, acceleration)
			adjustFuel(-fuelDrainRate * 0.5 * delta)
			
			player.wingAnim.speed_scale = 0.75
			player.shadowAnim.speed_scale = 0.75
		else:
			currentSpeed = lerp(currentSpeed, defaultSpeed, acceleration)
			adjustFuel(-fuelDrainRate * delta)
			
			player.wingAnim.speed_scale = 1.0
			player.shadowAnim.speed_scale = 1.0
			
		for i in moveNodes:
			i.position.y += currentSpeed * delta
			
	# Getting player to starting point #
	if player.position.y > moveY:
		player.position.y -= baseSpeed * delta
		if player.position.y <= moveY:
			player.position.y = moveY
			
	# Death timer #
	if gameOver:
		gameOverTimer += delta
		
		if gameOverTimer >= gameOverTimerMax:
			$Restart.visible = true
			
# Checking for input - if detected, beging the game
func _input(event):
	if !active:
		if event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch:
			if event.pressed:
				if gameOverTimer < gameOverTimerMax:
					if player.position.y == moveY:
						active = true
						player.active = true
				else:
					Nedact.reset()
					
	if gameOver and gameOverTimer > gameOverTimerMax:
		Nedact.reset()

func adjustFuel(amount):
	fuel += amount

	if fuel > fuelMax:
		fuel = fuelMax
		
	if fuel <= 0:
		fuel = 0
		endGame(player)
		
	fuelText.text = "Fuel: " + str(int(round(fuel)))
	fuelBar.value = (fuel/fuelMax) * 100
	
func get_vertical_input():
	var input = 0
	if Input.is_action_pressed("move_up"):
		input +=1
	if Input.is_action_pressed("move_down"):
		input -=1
		
	return input
	
func get_joystick_input():
	var input = 0
	
	if joystick_vector.y < 0:
		input += 0.01
	elif joystick_vector.y > 0:
		input -= 0.01
	
	return input
	
func _on_joystick_moved(v):
	joystick_vector = v
	
func _on_joystick_released():
	joystick_vector = Vector2.ZERO
	
func endGame(body):
	if body.is_in_group("Player") and body.active:
		if lives > 0:
			#resetGame()
			
			$LivesAnim.runTween($LivesAnim.get_node(str(lives)))
			
			lives -= 1
			
			#livesText.text = "Lives: " + str(lives)
			
			player.bodyAnim.play("default")
			
			player.startReset()
		else:
			defaultSpeed = 0.0
			gameOver = true
			active = false
			
			player.endGame()
			
			$"Game Over".visible = true
			
			if score > Nedact.highScore:
				Nedact.highScore = score
				$"Game Over".text = "[center]Game Over! \nFinal Score: " + str(score) + "\nNew Record!"
			else:
				$"Game Over".text = "[center]Game Over! \nFinal Score: " + str(score)
				

			
func resetGame():
	if !gameOver:
		pastLevel.global_position = Vector2(0,2880)
		pastLevel.reset()
		
		currentLevel.global_position = Vector2.ZERO
		currentLevel.reset()
		
		upcomingLevel.global_position = Vector2(0,-2880)
		upcomingLevel.reset()
		
		fuel = fuelMax
		
		for i in self.get_children():
			if i.is_in_group("Bullet"):
				i.queue_free()
		
		player.position.x = 0
		player.position.y = 250
		active = false
		
		player.finishReset()
	
func increaseScore(points):
	score += points
	scoreText.text = "Score: " + str(score)
	
func removeMoveNodes(node):
	for i in moveNodes:
		if i == node:
			moveNodes.erase(i)
		
func nextLevel():
	
	Nedact.level += 1
	
	removeMoveNodes(pastLevel)
	
	#for i in moveNodes:
		#if i == pastLevel:
			#moveNodes.erase(i)
	
	pastLevel.queue_free()
	pastLevel = currentLevel
	currentLevel = upcomingLevel
	
	#var level = level.instantiate()
	#add_child(level)
	#level.global_position = currentLevel.global_position + Vector2(0, -2880)
	#upcomingLevel = level
	
	var levelNo = Nedact.rng.randi_range(1,10)
	var levelLoad = load("res://Prefabs/Level Shapes/level" + str(levelNo) + ".tscn")
	var level = levelLoad.instantiate()
	add_child(level)
	level.global_position = currentLevel.global_position + Vector2(0, -2880)
	upcomingLevel = level
	
	moveNodes.append(level)
	
	levelText.text = "[center]Level " + str(Nedact.level) + "[/center]"
	levelText.reset()
	### Maybe manually remove/add at this stage??
