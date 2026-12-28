extends Control


func _on_button_pressed() -> void:
	call_deferred("go_to_game")

func go_to_game():
	get_tree().change_scene_to_file("res://main.tscn")
