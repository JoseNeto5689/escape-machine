extends Node2D

@export var cure := 0

func _on_area_2d_body_entered(body: Node2D) -> void:
	body.recover_health(cure)
	queue_free()
