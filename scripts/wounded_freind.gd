extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var label: Label = $Sprite2D/Label

# --- DIALOGUE AUDIO REFERENCE ---
@onready var dialogue_sound: AudioStreamPlayer2D = $DialogueSound


var target_scale: Vector2
var interaction_happened = false

func _ready() -> void:
	target_scale = sprite_2d.scale
	sprite_2d.visible = false
	sprite_2d.scale = Vector2.ZERO

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not interaction_happened:
		start_final_moment()
		
func start_final_moment() -> void:
	interaction_happened = true
	
	# 1. SETUP: Prepare for the effects
	sprite_2d.scale = Vector2.ZERO      
	label.visible_ratio = 0.0        
	label.text = "The Reaper was here..... \nhe killed everyone...\nplease avange us.... freind."
	sprite_2d.visible = true           
	
	# 2. THE POP: Make the box grow
	var tween = create_tween().set_parallel(false)
	tween.tween_property(sprite_2d, "scale", target_scale, 0.5)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# Start the voice clip playing
	dialogue_sound.play()
	
	# 3. THE TYPEWRITER: Write the text letter-by-letter (Takes 2.0 seconds)
	tween.tween_property(label, "visible_ratio", 1.0, 2.0)
	
	# --- THE FIX ---
	# This injects a command directly into the timeline. The split-second 
	# the 2-second typewriter property finishes, it calls stop() on your audio!
	tween.tween_callback(dialogue_sound.stop)
	
	# 4. WAIT: Let the player read the finished text
	await get_tree().create_timer(5.0).timeout
	
	# 5. THE FADE OUT: Make the box pop back down before he dies
	var fade_tween = create_tween()
	fade_tween.tween_property(sprite_2d, "scale", Vector2.ZERO, 0.3)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	await fade_tween.finished
	sprite_2d.visible = false
	
	# 6. DEATH: The final breath
	animated_sprite_2d.play("death")
