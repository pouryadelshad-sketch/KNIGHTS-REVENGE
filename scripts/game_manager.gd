extends Node

var wheat_count = 0
var collected_wheatbags = []
var respawn_point: Vector2 = Vector2.ZERO

signal wheat_updated(new_amount)
func reset_wheat():
	wheat_count = 0
	collected_wheatbags.clear() # Clears the list of IDs so Level 2 bags work
	wheat_updated.emit(wheat_count)
	print("GameManager: Wheat reset for new level.")

func add_wheat(bag_id: String):
	# Only add wheat if this bag hasn't been collected before
	if not collected_wheatbags.has(bag_id):
		wheat_count += 1
		collected_wheatbags.append(bag_id) # Save this bag's ID
		wheat_updated.emit(wheat_count)
		print("Wheat collected! Total: ", wheat_count)
