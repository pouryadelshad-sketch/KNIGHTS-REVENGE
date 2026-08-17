extends CharacterBody2D

@export var speed: float = 60.0
@export var health: int = 2
@export var chase_range: float = 160.0

var start_position: Vector2
var player: Node2D = null

func _ready() -> void:
	start_position = global_position
	player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta: float) -> void:
	# 1. THE VISUAL HOVER
	# This makes the sprite bob up and down without moving the hitbox.
	$AnimatedSprite2D.position.y = sin(Time.get_ticks_msec() * 0.007) * 5.0
	
	if player:
		var distance = position.distance_to(player.position)
		
		# 2. THE CHASE LOGIC
		if distance < chase_range:
			var direction = (player.position - position).normalized()
			velocity = direction * speed
			
			# FIXING THE BUTT-FIRST PROBLEM:
			# If the Bee art faces RIGHT, these settings will keep it facing you.
			if direction.x > 0:
				$AnimatedSprite2D.flip_h = false  # Faces Right
			elif direction.x < 0:
				$AnimatedSprite2D.flip_h = true   # Faces Left
		else:
			# Stop moving if player is out of range
			velocity = Vector2.ZERO

	# 3. APPLY MOVEMENT (Must be indented inside the function!)
	move_and_slide()

# 4. THE DAMAGE SYSTEM
func take_damage(amount: int = 1) -> void:
	health -= amount
	print("Enemy hit! HP: ", health)
	
	# Visual Feedback: Flash white so the player knows it worked
	modulate = Color(5, 5, 5) 
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1) # Reset to normal
	
	if health <= 0:
		die()
func die():
	queue_free()

func reset_enemy():
	# Move back home and reset any health/state
	global_position = start_position
