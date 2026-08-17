extends CharacterBody2D
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var swing_sound: AudioStreamPlayer = $SwingSound
@onready var death_sound: AudioStreamPlayer = $DeathSound
@onready var damaged_sound: AudioStreamPlayer = $DamagedSound
@onready var level_2_music: AudioStreamPlayer = $"../Level2Music"


const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const TRAIL_SCENE=preload("res://scenes/trail.tscn")
signal health_changed(new_health)

var max_health: int = 3
var current_health: int = 3
var can_take_damage: bool = true
#  a timer variable to control how many particles spawn
var trail_timer = 0.0
const TRAIL_DELAY = 0.15 # Spawn dust every 0.15 seconds

# 1. State Logic Requirement: Track if the player is dead 
var is_dead = false 

@onready var animated_sprite = $AnimatedSprite2D

func _ready() -> void:
	# --- CHECKPOINT SPAWN OVERRIDE ---
	# This runs exactly ONCE the moment the level loads up!
	if GameManager.respawn_point != Vector2.ZERO:
		print("PLAYER SYSTEM: Checkpoint detected! Teleporting to: ", GameManager.respawn_point)
		global_position = GameManager.respawn_point
	else:
		print("PLAYER SYSTEM: No checkpoint found. Spawning at default level position.")

func _physics_process(delta: float) -> void:
	
	# 2. If dead, stop all logic (No movement, no gravity)
	if is_dead:
		return

	# Add the gravity (Standard Godot 4.x method)
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		jump_sound.play()
		velocity.y = JUMP_VELOCITY

	# Get input direction
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if is_on_floor() and direction != 0:
		trail_timer += delta
		if trail_timer >= TRAIL_DELAY:
			spawn_trail()
			trail_timer = 0
	else:
				trail_timer = 0
	
	# 3. Animation Feedback: Handle Run/Idle animations 
	update_animations(direction)

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()
	
	if Input.is_action_just_pressed("attack"):
		# 2. Check if the animation is ALREADY playing (so you can't spam it)
		if not $AnimationPlayer.is_playing():
			swing_sound.play()
			$AnimationPlayer.play("attack")

	if velocity.x > 0:
		$SwordPivot.scale.x = 1
	elif velocity.x < 0:
		$SwordPivot.scale.x = -1

	if Input.is_action_just_pressed("attack"):
		if not $AnimationPlayer.is_playing():
			if not $AnimationPlayer.is_playing():
				if velocity.x > 0:
					$SwordPivot.scale.x = 1
				elif velocity.x < 0:
					$SwordPivot.scale.x = -1
					$SwordPivot/SwingHandle/SwordAnim.frame = 0
		$SwordPivot/SwingHandle/SwordAnim.play("swing")
		$AnimationPlayer.play("attack")

func spawn_trail():
	var trail = TRAIL_SCENE.instantiate()
	# Add it to the level, not the player, so it stays on the ground
	get_parent().add_child(trail)
	
	# Position it at the Knight's feet
	trail.global_position = global_position
	
	# Move the dust slightly behind the Knight
	if animated_sprite.flip_h:
		trail.global_position.x += 8
	else:
		trail.global_position.x -= 8
	
func update_animations(direction):
	# Safety check: prevents error if node isn't found
	if not animated_sprite: return 
	
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
			animated_sprite.flip_h = (direction < 0)
	else:
		animated_sprite.play("jump")
func take_damage():
	# If already dead or in i-frames, ignore damage
	if is_dead or not can_take_damage:
		return
		
	current_health -= 1
	health_changed.emit(current_health) # Tell the HUD to update
	
	if current_health <= 0:
		die()
	else:
		trigger_iframes()

func trigger_iframes():
	can_take_damage = false
	# Simple visual feedback: Make the player semi-transparent
	damaged_sound.play()
	modulate.a = 0.5 
	
	# Wait 1 second before being able to take damage again
	await get_tree().create_timer(1.0).timeout
	
	modulate.a = 1.0
	can_take_damage = true
	
func die():
	if is_dead: return
	is_dead = true
	print("DEBUG: die() function started!") # Check 1
	var death_ui = get_tree().get_first_node_in_group("death_screen")
	if death_ui:
		print("DEBUG: Found the Death Screen node!") # Check 2
		death_ui.play_fade_in()
	else:
		# If you see this, the Group name is wrong or the node isn't in the level
		print("DEBUG: Could NOT find a node in group 'death_screen'!")
	
	# 1. Start the drama!
	Engine.time_scale = 0.5 
	print("The Knight has fallen!")
	
	
	# Update HUD to zero hearts visually
	current_health = 0
	health_changed.emit(current_health)
	death_sound.play()
	animated_sprite.play("die") 
	
	# 2. Wait for the animation and a small delay
	await animated_sprite.animation_finished
	await get_tree().create_timer(1.0).timeout
	
	# 3. Check for respawn
	if GameManager.respawn_point != Vector2.ZERO:
		respawn_knight()
	else:
		# Reset time_scale before reloading, or the menu/next level will be slow!
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()

func respawn_knight():
	
	var death_ui = get_tree().get_first_node_in_group("death_screen")
	if death_ui:
		death_ui.hide_screen()
	# 4. ALWAYS reset time_scale here
	Engine.time_scale = 1.0
	
	velocity = Vector2.ZERO
	is_dead = false
	current_health = max_health
	health_changed.emit(current_health)
	
	can_take_damage = true
	modulate.a = 1.0
	
	get_tree().call_group("enemies", "reset_enemy")
	get_tree().call_group("traps", "reset_trap")
	get_tree().call_group("boss", "reset_boss")
	
	global_position = GameManager.respawn_point
	animated_sprite.play("idle")
	
	
func _on_sword_hitbox_area_entered(area: Area2D) -> void:
	var victim = area.get_parent()
# FIX: If the hitbox is nested inside the AnimatedSprite2D, look at the grandparent node!
	if not victim.has_method("take_damage") and victim.get_parent() != null:
		victim = victim.get_parent()
	if victim.has_method("take_damage"):
		victim.take_damage(1)
		print("Hit confirmed on: ", victim.name)
