extends CanvasLayer
@onready var death_screen: ColorRect = %DeathScreen
func _ready():
	# Start hidden
	visible = false
	death_screen.modulate.a = 0.0

func play_fade_in():
	visible = true
	var tween = create_tween()
	
	# We use 'my_box' here so it's impossible to confuse it 
	# with the class name 'ColorRect'
	tween.tween_property(death_screen, "modulate:a", 1.0, 1.0)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func hide_screen():
	visible = false
	death_screen.modulate.a = 0.0
