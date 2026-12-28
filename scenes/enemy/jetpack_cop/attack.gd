extends State

@onready var timer := $Timer
@export var enemy : CharacterBody2D

var target : CharacterBody2D

func _enter(params):
	target = params
	timer.start()
	
func _exit():
	timer.stop()
	
func _physics_update(delta: float):
	# Add the gravity.
	#enemy.change_animation(0.0)
	if enemy.is_on_floor():
		enemy.velocity.x = move_toward(enemy.velocity.x, 0, 7)
	if not enemy.is_on_floor():
		enemy.velocity += enemy.get_gravity() * delta
	

	enemy.move_and_slide()

func _on_timer_timeout() -> void:
	var direction = enemy.global_position.direction_to(target.global_position).normalized()
	var projectile := enemy.projectile_scene.instantiate() as Node2D
	projectile.launch(enemy.global_position, direction)
	get_tree().root.add_child(projectile)
