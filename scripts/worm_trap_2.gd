extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var attack_delay: float = 2.0
var is_triggered = false # Starts off false


func _on_trigger_2_body_entered(body: Node2D) -> void:
	if (body.is_in_group("player") or body.name == "player") and not is_triggered:
		is_triggered = true # Lock it forever!
		print("Worm triggered for the first and only time.")
		await get_tree().create_timer(attack_delay).timeout
		animation_player.play("attack2")
		# We don't reset is_triggered here anymore. 
		# It stays 'true' until the level is reloaded.
