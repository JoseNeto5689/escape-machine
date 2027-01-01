extends Node


func _on_player_shoot(direction: Vector2, weapon_name: String,spawn: Vector2, projectile_scene: PackedScene) -> void:
	if weapon_name == "rifle":
		var projectile := projectile_scene.instantiate() as Node2D
		projectile.launch(spawn, direction)
		add_child(projectile)
	elif weapon_name == "shotgun":
		var bullet_count = 5
		var spread_angle = 20.0

		for i in range(bullet_count):
			var projectile := projectile_scene.instantiate() as Node2D
			var random_angle = deg_to_rad(randf_range(-spread_angle, spread_angle))
			var random_direction = direction.rotated(random_angle).normalized()

			projectile.launch(spawn, random_direction)
			add_child(projectile)
	elif weapon_name == "grenade":
		var projectile := projectile_scene.instantiate() as Node2D
		projectile.launch(spawn, direction)
		add_child(projectile)
	
#func _on_player_shoot_shotgun(direction: Vector2, spawn: Vector2, projectile_scene: PackedScene) -> void:
#	var bullet_count = 5
#	var spread_angle = 20.0
#
#	for i in range(bullet_count):
#		var projectile := projectile_scene.instantiate() as Node2D
#		var random_angle = deg_to_rad(randf_range(-spread_angle, spread_angle))
#		var random_direction = direction.rotated(random_angle).normalized()
#
#		projectile.launch(spawn, random_direction)
#		add_child(projectile)
