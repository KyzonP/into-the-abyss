extends RichTextLabel

var waitTime = 0.0
@export var waitTimeMax = 0.0
@export var minA = 0.0



func _physics_process(delta):
	if waitTime < waitTimeMax:
		waitTime += delta
	else:
		if self.modulate.a > minA:
			self.modulate.a -= delta
		elif self.modulate.a < minA:
			self.modulate.a = minA
			
func reset():
	waitTime = 0
	self.modulate.a = 1
