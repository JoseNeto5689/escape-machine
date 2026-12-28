extends Node2D

@export var train_speed : TrainSpeed

func interaction_started(player: Node2D, pressed: bool):
	if pressed:
		$AudioStreamPlayer2D.play()
		train_speed.reset()
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_signal("interact"):
		body.interact.connect(interaction_started)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.interact.is_connected(interaction_started):
		body.interact.disconnect(interaction_started)
