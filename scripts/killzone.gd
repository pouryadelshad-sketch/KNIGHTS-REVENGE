extends Area2D

@onready var timer: Timer = $Timer
@export var is_abyss: bool = false

func _on_body_entered(body: Node2D) -> void:
# ALWAYS check if it's the player first!
	if body.is_in_group("player"):
		if is_abyss:
			body.die()
		else:
			body.take_damage()
	else:
		# If it hits anything else (like the floor), just ignore it
		return
