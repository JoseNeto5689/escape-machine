extends CharacterBody2D


@export var SPEED = 300.0
@export var JUMP_VELOCITY = 400.0
@onready var state_machine := $StateMachine
@export var life := 0
@export var projectile_scene : PackedScene

func hit(damage: int):
	life -= damage
	if life <= 0:
		die()
		
func die():
	queue_free()


func _on_area_2d_body_entered(_body: Node2D) -> void:
	if state_machine.get_current_state() == "flying":
		state_machine.change_state("follow", null)
		motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
		$AnimatedSprite2D2.hide()

func _on_area_2d_body_exited(body: Node2D) -> void:
	pass # Replace with function body.


#func _on_area_2d_2_body_entered(body: Node2D) -> void:
	#if state_machine.get_current_state() == "follow":
		#state_machine.change_state("attack", body)
#
#
#func _on_area_2d_2_body_exited(body: Node2D) -> void:
	#if state_machine.get_current_state() == "attack":
		#state_machine.change_state("follow", 1)
