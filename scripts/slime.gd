extends Node2D
const SPEED= 60
var direction= 1
@export var health: int= 2
@onready var raycastright: RayCast2D = $raycastright
@onready var raycastleft: RayCast2D = $raycastleft
@onready var animatedsprite: AnimatedSprite2D = $AnimatedSprite2D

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
	# You can play a "Death" animation here later!
	queue_free() # Removes the enemy from the game

func _process(delta: float) -> void:
	if raycastright.is_colliding():
		direction= -1
		animatedsprite.flip_h= true
	if raycastleft.is_colliding():
		direction= 1
		animatedsprite.flip_h= false
	
	position.x +=direction*SPEED * delta 
