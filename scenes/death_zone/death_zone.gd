extends Node2D

signal death

func _on_area_2d_body_entered(body: Node2D) -> void:
	print("Voce morreu")
	death.emit()
