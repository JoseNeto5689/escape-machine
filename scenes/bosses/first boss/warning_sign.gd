extends AnimatedSprite2D

func _process(_delta):
	var offset_y = get_viewport().get_visible_rect().size.y / 1.6
	var camera := get_viewport().get_camera_2d()

	if camera:
		global_position.y = camera.get_screen_center_position().y - offset_y
