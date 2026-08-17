extends Area2D
@export var bag_id: String = ""

# 1. Grab a reference to your new audio player node
@onready var collect_sound: AudioStreamPlayer = $CollectSound

func _ready() -> void:
	# If the manager says this bag was already taken, disappear!
	if GameManager.collected_wheatbags.has(bag_id):
		queue_free()
		
func _on_body_entered(body: Node2D) -> void:
	# Double-check to make sure it hasn't been added yet (prevents double-click bugs)
	if not GameManager.collected_wheatbags.has(bag_id):
		# 2. Tell the manager to add the point immediately
		GameManager.add_wheat(bag_id)
		
		# 3. --- THE SOUND FIX TRAP ---
		monitoring = false # Turn off hitboxes so you can't collect it again
		visible = false    # Make the wheatbag sprite disappear visually right away
		
		collect_sound.play()         # Play the audio file
		await collect_sound.finished # Pause the script execution until the sound ends
		
		queue_free() # Now safely vaporize the node completely from the level map
