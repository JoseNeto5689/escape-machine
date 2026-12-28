extends Node2D

@export var enemy_scene : PackedScene
@export var player : CharacterBody2D

func spawn_enemy():
	var enemy = enemy_scene.instantiate()
	if enemy.has_method("set_player"):
		enemy.set_player(player)
	enemy.global_position = global_position
	get_tree().root.add_child(enemy)
