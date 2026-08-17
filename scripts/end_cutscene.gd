extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var label: Label = $Label
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	# Start everything completely invisible so it doesn't instantly block the screen
	color_rect.color.a = 0.0
	label.modulate.a = 0.0
	label.text = ""
	
	# Start the cutscene sequence automatically when this node is spawned
	_play_victory_cinematic()

func _play_victory_cinematic() -> void:
	print("CINEMATIC: Playing final victory sequence...")
	audio_stream_player.play()
	
	# 1. FADE GAME TO BLACK (Takes 2 seconds)
	var fade_black = create_tween()
	fade_black.tween_property(color_rect, "color:a", 1.0, 2.0)
	await fade_black.finished
	
	# 2. SHOW "FRIEND AVENGED"
	label.text = "FRIEND AVENGED"
	var show_text1 = create_tween()
	show_text1.tween_property(label, "modulate:a", 1.0, 1.0) # Fade text in (1 sec)
	await show_text1.finished
	
	await get_tree().create_timer(2.5).timeout # Leave it on screen for 2.5 seconds
	
	var hide_text1 = create_tween()
	hide_text1.tween_property(label, "modulate:a", 0.0, 1.0) # Fade text out (1 sec)
	await hide_text1.finished
	
	# 3. SHOW "THE END"
	label.text = "THE END"
	var show_text2 = create_tween()
	show_text2.tween_property(label, "modulate:a", 1.0, 1.0) # Fade text in (1 sec)
	await show_text2.finished
	
	await get_tree().create_timer(3.5).timeout # Leave "THE END" on screen for 3.5 seconds
	
	# 4. RETURN TO MAIN MENU CLEANLY
	print("CINEMATIC: Sequence finished. Returning to Main Menu.")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	queue_free()
