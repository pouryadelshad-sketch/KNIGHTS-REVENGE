extends Node2D
@onready var shroom_anim_sprite: AnimatedSprite2D = %ShroomAnimSprite
@onready var colision_kills: CollisionShape2D = %ColisionKills


var is_attacking = false

func _ready() -> void:
	colision_kills.set_deferred("disabled", true)
	if not shroom_anim_sprite.frame_changed.is_connected(_on_shroom_anim_sprite_animation_changed):
		shroom_anim_sprite.frame_changed.connect(_on_shroom_anim_sprite_animation_changed)
	

func _on_trigger_body_entered(body: Node2D) -> void:
	# 2. Check if the player stepped into the ambush zone
	if (body.is_in_group("player") or body.name == "player") and not is_attacking:
		is_attacking = true
		print("BadShroom triggered! Starting attack animation...")
		# Play the attack animation
		shroom_anim_sprite.play("attack")
		colision_kills.set_deferred("disabled", false) 
		print("TEST: Killzone forced ON!")
	

func _on_shroom_anim_sprite_animation_changed() -> void:
	# Safety check: If the signal fires before nodes are fully ready, skip it
	if shroom_anim_sprite == null or colision_kills == null:
		return
		
	if shroom_anim_sprite.animation == "attack":
		var current_frame = shroom_anim_sprite.frame
		
		# Slams down on frame 6 -> Activate damage
		if current_frame == 6:
			colision_kills.set_deferred("disabled", false)
			print("Killzone ACTIVE!")
			
		# Lift back up on frame 7 -> Deactivate damage
		elif current_frame == 7:
			colision_kills.set_deferred("disabled", true)
			print("Killzone INACTIVE!")
	


func _on_shroom_anim_sprite_animation_finished() -> void:
	# Loop back to idle once the attack sequence is done
	if shroom_anim_sprite.animation == "attack":
		shroom_anim_sprite.play("idle")
		colision_kills.set_deferred("disabled", true) # Safety double-check
		is_attacking = false
