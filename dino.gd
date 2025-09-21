extends CharacterBody2D


const Gravity : int = 4208
const JUMP_SPEED : int = -1800

func _physics_process(delta):
	velocity.y += Gravity * delta
	if is_on_floor():
		if Input.is_action_pressed("ui_accept"):
			velocity.y = JUMP_SPEED
			$jumpsound.play()
		else:
			$AnimatedSprite2D.play("run")
	else:
		$AnimatedSprite2D.play("jump")
	move_and_slide()
