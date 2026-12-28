extends Node2D

@export var life := 0
@export var projectile_scene : PackedScene
@export var cop_scene : PackedScene
@export var player : CharacterBody2D
@export var enemies : Node2D

signal concluded
signal win

var bullets_shooted = 0

func hit(damage: int):
	life -= damage
	if life <= 0:
		die()
		
func die():
	var tween = create_tween()
	tween.tween_property(self, "position:y", position.y - 200, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(1).timeout
	queue_free()
	win.emit()

func get_directions(origin: Vector2, target: Vector2, projectiles_number: int, angle: float) -> Array:
	var directions: Array = []
	
	# Direção correta: do origin até o target
	var base_dir = (target - origin).normalized()
	var base_angle = base_dir.angle()
	
	if projectiles_number <= 1:
		return [base_dir]
	
	var step = angle / (projectiles_number - 1)
	var start_angle = base_angle - angle / 2.0
	
	for i in range(projectiles_number):
		var current_angle = start_angle + step * i
		var dir = Vector2.from_angle(current_angle)
		directions.append(dir)
	
	return directions
	
func spawn_cops():
	if player == null:
		return
	var cop1 = cop_scene.instantiate() as Node2D
	var cop2 = cop_scene.instantiate() as Node2D
	cop1.set_player(player)
	cop2.set_player(player)
	cop1.set_turret_mode()
	cop2.set_turret_mode()
	cop1.global_position = $CopSpawn_1.global_position
	cop2.global_position = $CopSpawn_2.global_position
	enemies.add_child(cop1)
	enemies.add_child(cop2)
	await get_tree().create_timer(0.1).timeout
	concluded.emit()

func shotgun_shoot():
	if player == null:
		return
	var directions = get_directions(global_position,player.global_position, 5, deg_to_rad(40))
	for item in directions:
		var projectile = projectile_scene.instantiate() as EnemyProjectile
		projectile.launch($ShootPoint.global_position, item)
		projectile.set_speed(300)
		get_tree().root.add_child(projectile)
	await get_tree().create_timer(0.1).timeout
	concluded.emit()

func gatling_gun(max_shots):
	if player == null:
		return
	bullets_shooted = max_shots
	$Timer.start()

func fight() -> void:
	print(2)
	while true:
		print(1)
		await get_tree().create_timer(2).timeout
		shotgun_shoot()
		await concluded
		await concluded
		await get_tree().create_timer(2).timeout
		gatling_gun(10)
		await concluded
		await get_tree().create_timer(2).timeout

func spawn():
	if get_tree() != null:
		var tween = create_tween()
		tween.tween_property(self, "position:y", position.y + 200, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await get_tree().create_timer(3).timeout
		fight()
	
func _on_timer_timeout() -> void:
	if player == null:
		return
	var projectile = projectile_scene.instantiate() as EnemyProjectile
	var direction = global_position.direction_to(player.global_position).normalized()
	projectile.launch($ShootPoint.global_position, direction)
	projectile.set_speed(250)
	get_tree().root.add_child(projectile)
	bullets_shooted -= 1
	if bullets_shooted <= 0:
		$Timer.stop()
		await get_tree().create_timer(0.1).timeout
		concluded.emit()
