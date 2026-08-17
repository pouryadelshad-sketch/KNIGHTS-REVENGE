extends AnimatedSprite2D

func _ready() -> void:
	play("trail")
	await animation_finished
	queue_free() # Deletes the dust so it doesn't lag the game
