extends Area2D

@export_multiline var sign_message: String = "Hello, Knight!"
# We scale the Marker, NOT the label
@onready var label_container: Marker2D = $labelCONTAINER
@onready var label: Label = $labelCONTAINER/Label


func _ready() -> void:
	label.text = sign_message
	label_container.scale = Vector2.ZERO 
	label_container.visible = false
	
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		label_container.visible = true
		var tween = create_tween()
		# Change 0.5 to whatever size looks good to you!
		var target_size = Vector2(0.8, 0.8) 
		tween.tween_property(label_container, "scale", target_size, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		var tween = create_tween()
		tween.tween_property(label_container, "scale", Vector2.ZERO, 0.2)
		await tween.finished
		label_container.visible = false
