extends Area2D

signal collected  

func _ready():
   
	if not is_connected("body_entered", Callable(self, "_on_body_entered")):
		connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body):
	if body.name == "dino":
		$AudioStreamPlayer2D.play()
		emit_signal("collected")  
		await $AudioStreamPlayer2D.finished
		queue_free()
