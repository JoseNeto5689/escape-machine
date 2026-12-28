extends RigidBody2D

@export var strenght := 100
@export var damage := 0

func launch(spawn: Vector2, direction: Vector2):
	apply_central_impulse(Vector2(direction.x * strenght, direction.y * strenght))
	global_position = spawn

func _physics_process(_delta: float) -> void:
	if contact_monitor:
		for collision in get_colliding_bodies():
			if collision.has_method("hit"):
				contact_monitor = false
				explode()
			

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("hit"):
		body.hit(damage)

func explode():
	$AudioStreamPlayer2D.play()
	freeze = true
	global_rotation = 0
	$AnimatedSprite2D.show()
	$AnimatedSprite2D.play("default")
	$Sprite2D.hide()
	$Area2D/CollisionShape2D.disabled = false

func _on_timer_timeout() -> void:
	explode()


func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
