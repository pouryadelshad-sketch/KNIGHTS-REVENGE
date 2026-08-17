extends CharacterBody2D

@export var speed: float = 60.0
@export var health: int = 2
@export var chase_range: float = 160.0

var start_position: Vector2
var player: Node2D = null

# --- ONLY ONE AUDIO NODE ---
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D



func _ready() -> void:
	start_position = global_position
	player = get_tree().get_first_node_in_group("player")
	
	# THE DISTANCE FIX: Forces the audio to only be heard when close by!
	audio_stream_player_2d.max_distance = 300.0
	audio_stream_player_2d.attenuation = 2.0

func _physics_process(_delta: float) -> void:
	# 1. THE VISUAL HOVER
	$AnimatedSprite2D.position.y = sin(Time.get_ticks_msec() * 0.007) * 5.0
	
	if player:
		var distance = position.distance_to(player.position)
		
		# 2. THE CHASE LOGIC
		if distance < chase_range:
			var direction = (player.position - position).normalized()
			velocity = direction * speed
			
			if direction.x > 0:
				$AnimatedSprite2D.flip_h = false  # Faces Right
			elif direction.x < 0:
				$AnimatedSprite2D.flip_h = true   # Faces Left
		else:
			velocity = Vector2.ZERO

	# 3. APPLY MOVEMENT
	move_and_slide()

# 4. THE DAMAGE SYSTEM
func take_damage(amount: int = 1) -> void:
	health -= amount
	print("Enemy hit! HP: ", health)
	
	# Visual Feedback: Flash white
	modulate = Color(5, 5, 5) 
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1) # Reset to normal
	
	if health <= 0:
		die()

func die():
	print("Bee is gone!")
	
	# THE FIX: Instantly silences the buzz sound right before the node vanishes
	audio_stream_player_2d.stop()
	
	queue_free()

func reset_enemy():
	global_position = start_position
	
	# Make sure it turns back on if the level resets
	if not audio_stream_player_2d.playing:
		audio_stream_player_2d.play()
