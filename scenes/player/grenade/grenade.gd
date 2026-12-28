extends RigidBody2D

class_name Grenade

@export var strenght := 100
@export var damage := 0
@export var time_to_explode := 0.0

@onready var audio_player := $AudioStreamPlayer2D
@onready var explosion := $Explosion
@onready var sprite := $Sprite2D
@onready var explosion_collision := $Area2D/CollisionShape2D


func _ready():
	if time_to_explode != 0:
		$Timer.wait_time = time_to_explode
		$Timer.start()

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
	audio_player.play()
	freeze = true
	global_rotation = 0
	explosion.show()
	explosion.play("default")
	sprite.hide()
	explosion_collision.disabled = false

func _on_timer_timeout() -> void:
	explode()


func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
