extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _on_trigger_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "player":
		print("Mushroom sees the Knight! Sending love.")
		animated_sprite_2d.play("love")


func _on_trigger_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "player":
		print("Knight left. Back to idle.")
		# Smoothly go back to idling when the player walks away
		animated_sprite_2d.play("idle")
