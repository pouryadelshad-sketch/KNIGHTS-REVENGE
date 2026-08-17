extends CanvasLayer

@onready var wheat_count_label: Label = $HBoxContainer/WheatCountLabel

func _ready() -> void:
	# 1. Safety Check: Make sure the label was found
	if wheat_count_label == null:
		print("HUD ERROR: Could not find the WheatCountLabel node!")
		return

	# 2. Set the starting text (convert the number to a String)
	wheat_count_label.text = str(GameManager.wheat_count)
	
	# 3. Connect to the signal in your Global GameManager
	# This ensures the HUD updates automatically every time a wheatbag is picked up
	GameManager.wheat_updated.connect(_on_wheat_updated)

func _on_wheat_updated(new_amount: int) -> void:
	# This function runs every time the GameManager emits the 'wheat_updated' signal
	wheat_count_label.text = str(new_amount)
