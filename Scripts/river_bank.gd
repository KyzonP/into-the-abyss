extends Area2D

@export var dontSpawn = false

@export var noBridge = false

var enemy = preload("res://Prefabs/enemy.tscn")
var fuel = preload("res://Prefabs/fuel_tank.tscn")

func _ready():
	self.connect("body_entered", Callable(get_parent(), "endGame"))
	
	if !dontSpawn:
		setupLevel()
		
	if noBridge:
		$Bridge.queue_free()
		
func setupLevel():
	for i in get_children():
		if i.is_in_group("Spawn"):
			spawnObject(i.position)
	
func spawnObject(pos):
	if (Nedact.spawnOdds()):
		if (Nedact.fuelOdds()):
			var fuel = fuel.instantiate()
			add_child(fuel)
			fuel.position = pos
		else:
			var enemy = enemy.instantiate()
			add_child(enemy)
			enemy.position = pos
			enemy.startPos = pos

func reset():
	for i in get_children():
		if i.is_in_group("Enemy"):
			i.reset()
