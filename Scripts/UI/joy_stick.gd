extends Sprite2D

signal joystick_moved
signal joystick_released

var radiusJoyStick
var radiusJoyBase
var maxLength

var touchInsideJoyStick = false

# Temp bad function for a hard coded fix #
var ignoreTouch = false

func _ready():
	radiusJoyStick = global_scale.x * texture.get_size().x/2
	radiusJoyBase = get_parent().get_node("JoyBase").global_scale.x * get_parent().get_node("JoyBase").texture.get_size().x/2
	
	radiusJoyStick = 38
	radiusJoyBase = 60
	
	maxLength = radiusJoyBase - radiusJoyStick

func _input(event):
	if event is InputEventScreenDrag:
		if touchInsideJoyStick:
			position.x = position.x + event.relative.x
			position.y = position.y + event.relative.y
			if position.length() > maxLength:
				var angle = position.angle()
				position.x = cos(angle) * maxLength
				position.y = sin(angle) * maxLength
			emit_signal("joystick_moved", position)
			#print("Inside")
		#print("Input!")
	
	if event is InputEventScreenTouch:
		if !event.pressed:
			position.x = 0
			position.y = 0
			emit_signal("joystick_released")
		if event.pressed:
			var world_pos = event.position + Vector2(-(get_viewport_rect().size.x)/2, -get_viewport_rect().size.y/2)
			touchInsideJoyStick = (world_pos - global_position).length() <= radiusJoyStick
			
# Temp bad function for a hard coded fix #
func setIgnoreTouch():
	ignoreTouch = !ignoreTouch
