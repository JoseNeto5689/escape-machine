extends Node2D



func _process(delta: float) -> void:
	if get_global_mouse_position().x < global_position.x:
		$Sprite2D.flip_v = true
	else:
		$Sprite2D.flip_v = false
	look_at(get_global_mouse_position())
