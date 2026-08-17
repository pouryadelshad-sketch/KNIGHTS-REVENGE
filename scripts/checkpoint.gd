extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var cpsound: AudioStreamPlayer = $CPSOUND

var is_activated = false

func _ready():
	animated_sprite_2d.play("idle")

func _on_body_entered(body: Node2D) -> void:
	# Check first before doing anything!
	if body.is_in_group("player") and not is_activated:
		activate_checkpoint()

func activate_checkpoint():
	is_activated = true
	
	# THE FIX: Moved here so it only fires the exact moment the checkpoint turns on!
	cpsound.play()
	
	# Save this flag's position to the GameManager
	GameManager.respawn_point = global_position
	
	# Start the blowing animation!
	animated_sprite_2d.play("blowing")
	print("Checkpoint reached! Knight will respawn here.")
