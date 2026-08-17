extends CanvasLayer

@onready var hearts = [
	$HBoxContainer/Heart1, 
	$HBoxContainer/Heart2, 
	$HBoxContainer/Heart3
]

func _ready():
	# Find the player and connect to their signal
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_player_health_changed)
		# Initialize the HUD with full health
		_on_player_health_changed(player.current_health)

func _on_player_health_changed(new_health: int):
	# Loop through our hearts array
	for i in range(hearts.size()):
		# If the current index is less than our health, show the heart
		if i < new_health:
			hearts[i].visible = true
		else:
			hearts[i].visible = false
