extends CharacterBody2D

class_name Enemy

@export var JUMP_VELOCITY := 0 
@export var SPEED := 0 

@export var life := 0

@onready var states := $StateMachine as StateMachine
@export var projectile_scene : PackedScene
@export var player: CharacterBody2D

@export var turret_mode := false

@onready var animated_sprite := $AnimatedSprite2D
@onready var aim_ray := $RayCast2D

func set_player(new_player: CharacterBody2D):
	player = new_player
	
func set_turret_mode():
	turret_mode = true

func hit(damage: int):
	life -= damage
	if life <= 0:
		die()
		
func die():
	queue_free()

func turn_right():
	animated_sprite.flip_h = false
	aim_ray.position.x = -1 * aim_ray.position.x

func turn_left():
	animated_sprite.flip_h = true
	aim_ray.position.x = -1 * aim_ray.position.x
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if states.get_current_state() == "follow" or states.get_current_state() == "wandering":
		states.change_state("attack", body)


func _on_area_2d_body_exited(_body: Node2D) -> void:
	if states.get_current_state() == "attack":
		states.change_state("follow", null)

func change_animation(direction : float):
	if direction == 0.0:
		animated_sprite.play("idle")
	elif direction > 0:
		animated_sprite.play("walking_gun")
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.play("walking_gun")
		animated_sprite.flip_h = true
		
func change_animation2(direction : float):
	if direction == 0.0:
		animated_sprite.play("idle")
	elif direction > 0:
		animated_sprite.play("idle")
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.play("idle")
		animated_sprite.flip_h = true
