extends CanvasLayer

@onready var control_root: Control = $Control
@onready var resume_button: Button = $Control/VBoxContainer/ResumeButton
@onready var main_menu_button: Button = $Control/VBoxContainer/MainMenuButton
@onready var quit_button: Button = $Control/VBoxContainer/QuitButton
@onready var volume_slider: HSlider = $Control/VBoxContainer/VolumeSlider

# Track if the player is physically holding down the volume slider
var is_dragging_slider: bool = false

func _ready() -> void:
	print("PAUSE SYSTEM: Initializing fail-safe layout controls...")
	process_mode = Node.PROCESS_MODE_ALWAYS
	control_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	control_root.visible = false
	
	# Connect the audio processor function
	volume_slider.value_changed.connect(_on_volume_slider_changed)

func _input(event: InputEvent) -> void:
	# 1. Handle Escape key toggle
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if not get_tree().paused:
			_pause_game()
		else:
			_resume_game()
		return

	# If the pause screen isn't visible, completely ignore mouse actions
	if not control_root.visible:
		return

	# 2. CRASH FIX: Mark input as handled BEFORE running functions that change scenes!
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if resume_button.get_global_rect().has_point(event.position):
			get_viewport().set_input_as_handled() 
			_resume_game()
			return
		elif main_menu_button.get_global_rect().has_point(event.position):
			get_viewport().set_input_as_handled() 
			_go_to_main_menu()
			return
		elif quit_button.get_global_rect().has_point(event.position):
			get_viewport().set_input_as_handled() 
			_quit_to_desktop()
			return

	# 3. UNBLOCKABLE SLIDER OVERRIDE: Tracks clicks and slides across the physical bar
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if volume_slider.get_global_rect().has_point(event.position):
				is_dragging_slider = true
				_calculate_manual_volume(event.position)
		else:
			is_dragging_slider = false # Stop dragging when left click is released

	elif event is InputEventMouseMotion and is_dragging_slider:
		_calculate_manual_volume(event.position)

func _calculate_manual_volume(mouse_pos: Vector2) -> void:
	var rect = volume_slider.get_global_rect()
	var local_click_x = mouse_pos.x - rect.position.x
	
	# THE FIX: Changed 'width' to 'x' because size is a Vector2 coordinate!
	var percentage = clamp(local_click_x / rect.size.x, 0.0, 1.0)
	volume_slider.value = percentage

func _pause_game() -> void:
	get_tree().paused = true
	control_root.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _resume_game() -> void:
	get_tree().paused = false
	control_root.visible = false

func _go_to_main_menu() -> void:
	get_tree().paused = false 
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _quit_to_desktop() -> void:
	get_tree().quit()

func _on_volume_slider_changed(value: float) -> void:
	var master_bus_index = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master_bus_index, linear_to_db(value))
	
	if value == 0:
		AudioServer.set_bus_mute(master_bus_index, true)
	else:
		AudioServer.set_bus_mute(master_bus_index, false)
