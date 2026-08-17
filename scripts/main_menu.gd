extends Control

@onready var start_button: Button = $ButtonContainer/StartButton
@onready var continue_button: Button = $ButtonContainer/ContinueButton
@onready var quit_button: Button = $ButtonContainer/QuitButton
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

# --- SOUND EFFECTS ---
@export var hover_sound: AudioStream
@export var click_sound: AudioStream

# --- LEVEL FILE SELECTION ---
@export_file("*.tscn") var first_level_path: String = "res://scenes/level1.tscn"

func _ready() -> void:
	print("SYSTEM: Re-aligning menu boundaries...")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	$TextureRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$ButtonContainer.mouse_filter = Control.MOUSE_FILTER_PASS
	
	# --- BULLETPROOF CODE CONNECTIONS ---
	start_button.pressed.connect(_code_forced_start)
	start_button.mouse_entered.connect(_code_forced_hover)
	
	continue_button.pressed.connect(_code_forced_continue)
	continue_button.mouse_entered.connect(_code_forced_hover)
	
	quit_button.pressed.connect(_code_forced_quit)
	quit_button.mouse_entered.connect(_code_forced_hover)

	# Check if checkpoint data exists from a previous run.
	if GameManager.respawn_point == Vector2.ZERO:
		continue_button.disabled = true
	else:
		continue_button.disabled = false

func _code_forced_start() -> void:
	if click_sound:
		play_sfx(click_sound)
		await audio_stream_player.finished 
	GameManager.respawn_point = Vector2.ZERO
	get_tree().change_scene_to_file(first_level_path)

func _code_forced_continue() -> void:
	if continue_button.disabled: return
	if click_sound:
		play_sfx(click_sound)
		await audio_stream_player.finished
	get_tree().change_scene_to_file(first_level_path)

func _code_forced_quit() -> void:
	print("SYSTEM: Quit button clicked. Closing application...")
	if click_sound:
		play_sfx(click_sound)
		await audio_stream_player.finished
	get_tree().quit()

func _code_forced_hover() -> void:
	play_sfx(hover_sound)

func play_sfx(sound: AudioStream) -> void:
	if sound:
		audio_stream_player.stream = sound
		audio_stream_player.play()

# --- THE MANUAL LASER INTERCEPT ---
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		
		# Check Start Button
		if start_button.get_global_rect().has_point(event.position):
			_code_forced_start()
			
		# Check Continue Button
		elif continue_button.get_global_rect().has_point(event.position) and not continue_button.disabled:
			_code_forced_continue()
			
		# Check Quit Button
		elif quit_button.get_global_rect().has_point(event.position):
			_code_forced_quit()
