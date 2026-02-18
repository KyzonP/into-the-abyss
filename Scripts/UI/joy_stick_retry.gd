extends TouchScreenButton

signal joystick_moved
signal joystick_released

var radiusJoyStick
var radiusJoyBase
var maxLength
var doubleLength

var touchInsideJoyStick = false

var held = false
var posOffset = Vector2.ZERO
var lastMousePos = Vector2.ZERO

func _ready():
	radiusJoyStick = 38
	radiusJoyBase = 60
	
	maxLength = radiusJoyBase - radiusJoyStick
	doubleLength = maxLength * 2
	
	posOffset = get_parent().position + Vector2(-60,-60)

func _physics_process(delta):
	if held:
		var relative = get_global_mouse_position() - lastMousePos
		lastMousePos = get_global_mouse_position()
		
		position.x = position.x + relative.x
		position.y = position.y + relative.y
		if position.length() > maxLength:
			var angle = position.angle()
			position.x = (cos(angle) * maxLength)
			position.y = (sin(angle) * maxLength)
		emit_signal("joystick_moved", position)
	else:
		position.x = 0
		position.y = 0
		lastMousePos = posOffset
		emit_signal("joystick_released")
		

func _on_pressed():
	held = true
	print(held)

func _on_released():
	held = false
	print(held)
