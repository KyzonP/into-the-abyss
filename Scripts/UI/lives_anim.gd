extends Node2D

@export var tweenTime = 2.0

func _ready():
	pass

func runTween(sprite):
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sprite, "position:y", -330, tweenTime)
	
	await get_tree().create_timer(tweenTime/2.5).timeout
	
	$LifeUsed.play()
