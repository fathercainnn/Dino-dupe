extends Node

var tuktok_scene = preload("res://tuktok.tscn")
var trash_scene = preload("res://trash.tscn")
var rocks_scene = preload("res://rocks.tscn")
var ground_scene = preload("res://ground.tscn") 
var coin_scene = preload("res://wifi.tscn")
var last_obs: Node = null 
var game_running : bool
var obstacle_types: Array = [tuktok_scene, rocks_scene, trash_scene]
var obstacles: Array = []
@onready var score_label: Label = $UI/ScoreLabel
@onready var bgm = $BGM
@onready var intro_music = $IntroMusic
@onready var outro_music = $OutroMusic


@onready var intro_anim: AnimatedSprite2D = $IntroAnimatedSprite2D
@onready var outro_anim: AnimatedSprite2D = $OutroAnimatedSprite2D

const INTRO_DURATION: float = 25.0
const OUTRO_DURATION: float = 30.0


const DINO_START_POS = Vector2(0, 0)
const CAM_START_POS = Vector2(576, 324)
var score: int
var speed: float
const START_SPEED: float = 10.0
const MAX_SPEED: int = 20
var screen_size: Vector2
var ground_height: int 
var coins: Array = []
var coins_collected: int = 0
const WIN_AMOUNT: int = 10

func _ready(): 
	screen_size = get_window().size
	ground_height = $ground.get_node("Sprite2D").texture.get_height()
	$GameOver.get_node("Button").pressed.connect(new_game)

	play_intro()

func play_intro():
	game_running = false
	bgm.stop()
	intro_anim.show()
	intro_anim.play()
	score_label.hide()
	outro_anim.hide()
	$GameOver.hide()
	intro_music.play()

	await get_tree().create_timer(INTRO_DURATION).timeout

	intro_anim.hide()
	new_game()

func new_game():
	# Clear old obstacles from scene
	for obs in obstacles:
		if obs: 
			obs.queue_free()
	obstacles.clear()

	score = 0
	speed = START_SPEED
	game_running = true 
	coins_collected = 0 
	score_label.show()
	score_label.text  = "WiFi: 0/10"
	get_tree().paused = false
	$dino.position = DINO_START_POS
	$dino.velocity = Vector2.ZERO
	$Camera2D.position = CAM_START_POS
	$ground.position = Vector2.ZERO
	last_obs = null  # reset so generator starts fresh
	$GameOver.hide()
	intro_music.stop()
	bgm.play()


func _process(_delta):
	if not game_running:
		return

	# accelerate up to MAX_SPEED
	speed = min(speed + 0.005, MAX_SPEED)

	generate_obs()
	if randi() % 200 == 0: 
		generate_coin()

	$dino.position.x += speed
	$Camera2D.position.x += speed

	if $Camera2D.position.x - $ground.position.x > screen_size.x * 2:
		$ground.position.x += screen_size.x
		
	for obs in obstacles:
		if obs.position.x < ($Camera2D.position.x - screen_size.x):
			remove_obs(obs) 
			
func generate_obs():
	# Only spawn if there are no obstacles or enough distance from last one
	if obstacles.is_empty() or last_obs == null or $Camera2D.position.x - last_obs.position.x > randi_range(300, 500):
		var obs_type = obstacle_types[randi() % obstacle_types.size()]
		var obs = obs_type.instantiate()
		var sprite: Sprite2D = obs.get_node("Sprite2D")

		var obs_height = sprite.texture.get_height()
		var obs_scale = sprite.scale

		# X: ahead of camera
		var obs_x: float = $Camera2D.position.x + screen_size.x/2 + 100
		# Y: sit on ground
		var obs_y: float = $ground.position.y - (obs_height * obs_scale.y / 10) + 250

		obs.position = Vector2(obs_x, obs_y)
		add_child(obs)
		obstacles.append(obs)
		last_obs = obs
		obs.body_entered.connect(hit_obs)

func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)
	
func hit_obs(body):
	if body.name == "dino":
		game_over()
		
func game_over():
	get_tree().paused = true
	game_running = false
	bgm.stop()
	$GameOver.show()
		
func generate_coin():
	var coin = coin_scene.instantiate()

	var coin_x: float = $dino.position.x + screen_size.x/2

	var min_y = $dino.position.y - 30
	var max_y = $dino.position.y - 20
	var coin_y: float = randf_range(min_y, max_y)

	coin.position = Vector2(coin_x, coin_y)

	print("Coin spawned at:", coin.position)

	coin.connect("collected", Callable(self, "_on_coin_collected"))

	add_child(coin)
	coins.append(coin)

func _on_coin_collected():
	coins_collected += 1
	score_label.text  = "WiFi:" + str(coins_collected) +"/10"
	print("Coins collected:", coins_collected)

	if coins_collected >= WIN_AMOUNT:
		_win_game()

func _win_game():
	game_running = false
	bgm.stop()
	outro_music.play()
	score_label.hide()
	$GameOver.hide()
	get_tree().paused = false  

	outro_anim.position = $Camera2D.position  

	outro_anim.show()
	outro_anim.play()

	await get_tree().create_timer(OUTRO_DURATION).timeout

	outro_anim.hide()
	get_tree().quit()
