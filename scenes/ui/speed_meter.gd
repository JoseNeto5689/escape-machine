extends AnimatedSprite2D

func change_speed_value(frame_num : int):
	frame = frame_num - 1
	
func _ready() -> void:
	change_speed_value(8)
