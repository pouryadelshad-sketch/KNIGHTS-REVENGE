extends CharacterBody2D

@export var speed = 60.0
var direction = 1 # 1 is Right, -1 is Left

@onready var raycastright = $raycastright
@onready var raycastleft = $raycastleft

func _physics_process(_delta: float) -> void:
	# 1. Apply movement
	velocity.x = speed * direction
	
	# 2. Logic: If moving Right and hit something, go Left
	if direction == 1 and raycastright.is_colliding():
		direction = -1
		
	# 3. Logic: If moving Left and hit something, go Right
	elif direction == -1 and raycastleft.is_colliding():
		direction = 1
	
	# 4. Standard Physics Movement
	move_and_slide()
