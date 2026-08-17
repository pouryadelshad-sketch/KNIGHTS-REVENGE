extends Area2D
var direction = -1
var speed = 400
func _process(delta):
	position.x += speed * delta * direction


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"): body.take_damage()
	queue_free()
