extends Node2D

@onready var timer := $Timer

func release():
	var tween = create_tween()
	tween.tween_property(self, "position:x", position.x - 2000, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	timer.start()


func _on_timer_timeout() -> void:
	queue_free()
