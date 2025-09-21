extends Node

@onready var intro_anim: AnimatedSprite2D = $IntroAnimatedSprite2D

# Duration of the intro in seconds (match animation length)
const INTRO_DURATION = 5.0  

func _ready():
	# Play the animation
	intro_anim.play()
	
	# After duration, load your main game scene
	await get_tree().create_timer(INTRO_DURATION).timeout
	get_tree().change_scene_to_file("res://Game.tscn")
