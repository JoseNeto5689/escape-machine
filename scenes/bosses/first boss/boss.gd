extends Node2D

@export var projectile_scene : PackedScene
@export var grenade_scene : PackedScene
@export var player : Node2D

func shotgun_shot(pos: Vector2):
	var direction := global_position.direction_to(pos).normalized()
	var bullet_count = 5
	var spread_angle = 20.0

	for i in range(bullet_count):
		var projectile := projectile_scene.instantiate() as Node2D
		var random_angle = deg_to_rad(randf_range(-spread_angle, spread_angle))
		var random_direction = direction.rotated(random_angle).normalized()

		projectile.launch(position, random_direction)
		get_tree().root.add_child(projectile)

func grenade_shot(pos: Vector2):
	var direction := global_position.direction_to(pos).normalized()
	var grenade_count = 3
	var spread_angle = 30.0

	# Direciona a trajetória mais para cima
	direction = direction.rotated(deg_to_rad(30))

	for i in range(grenade_count):
		var grenade := grenade_scene.instantiate() as Node2D

		var random_angle = deg_to_rad(randf_range(-spread_angle, spread_angle))
		var random_direction = direction.rotated(random_angle).normalized()

		grenade.launch(global_position, random_direction)
		get_tree().root.add_child(grenade)

func get_bomb_spawns():
	var list = []
	for item : Node2D in $GrenadeSpawn.get_children():
		list.append(item)
	
	return list

func spawn_bomb(bomb_spawn: Node2D):
	bomb_spawn.get_child(0).show()
	await get_tree().create_timer(1).timeout
	bomb_spawn.get_child(0).hide()


func spawn_bombs():
	var bomb_spawns = get_bomb_spawns()
	bomb_spawns.shuffle()

	for i in range(0, bomb_spawns.size(), 3):
		var bomb = grenade_scene.instantiate() as Grenade
		bomb.time_to_explode = 1.8
		bomb.global_position = bomb_spawns[i].global_position
		bomb.global_rotation = randf_range(0.0, TAU)

		spawn_bomb(bomb_spawns[i])
		get_tree().current_scene.add_child(bomb)

		await get_tree().create_timer(randf_range(0.1, 0.8)).timeout
		


func _on_timer_timeout() -> void:
	spawn_bombs()
