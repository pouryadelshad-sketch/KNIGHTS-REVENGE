extends CharacterBody2D
@export var speed=100
@export var is_exit_boat = false # Check this for the boat at the end!
@export var wheat_needed = 3     # How many bags the Knight needs
@export_file("*.tscn") var next_level_path: String
var is_moving = false

func _physics_process(delta):
	if is_moving:
		# Set velocity to move right (forward)
		velocity.x = speed
		velocity.y= 0

		var collided = move_and_slide()
		
		# If the boat hits land/wall, stop it
		if is_on_wall():
			is_moving = false
			velocity = Vector2.ZERO

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "player":
		
		if is_exit_boat:
			# Check your GameManager's wheat_count
			if GameManager.wheat_count >= wheat_needed:
				is_moving = true
				await get_tree().create_timer(3.0).timeout
				
				# --- THE HOLY GRAIL TELEPORT FIX ---
				# Erases Level 1's right-side coordinates so Level 2 doesn't hijack the player!
				GameManager.respawn_point = Vector2.ZERO
				
				GameManager.reset_wheat()
				Transition.fade_to_scene(next_level_path)
				print("The Knight has the wheat! Sailing away...")
			else:
				var missing = wheat_needed - GameManager.wheat_count
				print("Boat won't budge. You still need ", missing, " wheat bags.")
		else:
			# If it's not the exit boat (like at the start), just go!
			is_moving = true
