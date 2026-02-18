extends Node2D

func _ready():
	pass

func _on_left_pressed():
	Input.action_press("move_left")


func _on_up_pressed():
	Input.action_press("move_up")


func _on_down_pressed():
	Input.action_press("move_down")


func _on_right_pressed():
	Input.action_press("move_right")


func _on_shoot_pressed():
	Input.action_press("shoot")


func _on_left_released():
	Input.action_release("move_left")


func _on_up_released():
	Input.action_release("move_up")


func _on_down_released():
	Input.action_release("move_down")


func _on_right_released():
	Input.action_release("move_right")


func _on_shoot_released():
	Input.action_release("shoot")
