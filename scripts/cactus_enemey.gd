extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var speed: float = 60.0
@export var health: int = 2
@export var chase_range: float = 160.0

# 1. Get the gravity setting from your project settings
var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")
var start_position: Vector2
var player: Node2D = null

func _ready() -> void:
	start_position = global_position
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	# 2. ALWAYS apply gravity every frame
	if not is_on_floor():
		velocity.y += gravity * delta

	if player:
		var distance = position.distance_to(player.position)
		
		if distance < chase_range:
			var direction = (player.position - position).normalized()
			
			# 3. ONLY change X velocity so we don't interfere with gravity
			velocity.x = direction.x * speed
			
			animated_sprite_2d.play("run")
			
			if direction.x > 0:
				$AnimatedSprite2D.flip_h = false
			elif direction.x < 0:
				$AnimatedSprite2D.flip_h = true
		else:
			# Stop horizontal movement, but let gravity keep working
			velocity.x = move_toward(velocity.x, 0, speed)
			# You might want an "idle" animation here
	
	# 4. Apply the movement
	move_and_slide()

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
	global_position = start_position
	velocity = Vector2.ZERO # Stop them from sliding when they reset
