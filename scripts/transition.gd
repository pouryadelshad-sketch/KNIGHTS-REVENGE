extends CanvasLayer

@onready var rect = $ColorRect

func _ready():
	# Make sure it's invisible when the game starts
	rect.modulate.a = 0.0

func fade_to_scene(target_scene: String):
	# 1. FADE OUT (Stay in Level 1)
	var tween = create_tween()
	# Set the transition to "Ease In Out" so it looks smoother
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(rect, "modulate:a", 1.0, 0.6)
	
	# Wait for the black screen to fully cover Level 1
	await tween.finished
	
	# 2. SWITCH SCENE (While the screen is black)
	get_tree().change_scene_to_file(target_scene)
	
	# Small delay to let Level 2 load quietly behind the black curtain
	await get_tree().create_timer(0.2).timeout
	
	# 3. FADE IN (Now in Level 2)
	var tween_in = create_tween()
	tween_in.tween_property(rect, "modulate:a", 0.0, 0.6)
