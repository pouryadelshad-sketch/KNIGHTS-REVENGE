extends Node2D

@onready var bear: AnimatedSprite2D = $bear
var ammo = preload("res://scenes/arrow.tscn")
var is_popped_up = false # Our memory variable
var can_fire = true

func _on_trigger_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and can_fire:
		fire_logic()
func fire_logic():
	can_fire = false
	
	if not is_popped_up:
		# FIRST TIME: Play the animation to rise from the ground
		bear.play("shoot")
		is_popped_up = true
		# Wait for the bear to finish rising before shooting the first arrow
		await get_tree().create_timer(0.4).timeout 
	else:
		# EVERY OTHER TIME: Don't play animation, just stay on the last frame
		# (The bear is already up, so we just shoot)
		pass 

	spawn_arrow()
	
	# Cooldown: Wait 1.5 seconds so it doesn't shoot 1000 arrows at once
	await get_tree().create_timer(1.5).timeout
	can_fire = true

func spawn_arrow():
	var a = ammo.instantiate()
	get_tree().current_scene.add_child(a)
	a.global_position = $Muzzle.global_position
	
func reset_trap():
	is_popped_up = false
	can_fire = true
	$bear.play("shoot") 
	$bear.frame = 0
	$bear.stop()
