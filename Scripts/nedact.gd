extends Node

var rng = RandomNumberGenerator.new()

var expoMod = 0.1
var level = 1

var highScore = 0

func _ready():
	load_data()
	
	rng.seed = hash("Nedact")
	
func reset():
	save_game()
	
	level = 1
	rng.seed = hash("Nedact")
	get_tree().reload_current_scene()
	
func randIncrease(x):
	var y = 0.5*(1-exp(-expoMod * x))
	
	return y
	
func spawnOdds():

	var y = 0.5 + randIncrease(level)
	
	var rand = rng.randf_range(0,1)
	
	if rand <= y:
		return true
	else:
		return false
		
func fuelOdds():
	var rand = rng.randf_range(0,20+level)
	
	if rand <=10:
		return true
	else:
		return false
		
##### SAVE FUNCTIONS #####
func save():
	var save_dict = {
		"highScore": highScore
	}
	return save_dict
	
func save_game():
	var save_game = FileAccess.open("user://intoTheAbyss.save", FileAccess.WRITE)
	
	var json_string = JSON.stringify(save())
	
	save_game.store_line(json_string)
	
func load_data():
	if not FileAccess.file_exists("user://intoTheAbyss.save"):
		return
	
	var save_game = FileAccess.open("user://intoTheAbyss.save", FileAccess.READ)
	
	while save_game.get_position() < save_game.get_length():
		var json_string = save_game.get_line()
		var json=JSON.new()
		var parse_result = json.parse(json_string)
		var node_data = json.get_data()
		
		for i in node_data.keys():
			if i=="highScore":
				highScore = node_data[i]
