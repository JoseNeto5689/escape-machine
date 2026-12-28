extends State

@export var enemy : CharacterBody2D

func _enter(params):
	pass
	
func _exit():
	pass
	
func _update(_delta: float):
	pass
	
func _physics_update(_delta: float):
	var direction := 1.0
	if direction:
		enemy.velocity.x = direction * enemy.SPEED
	else:
		enemy.velocity.x = move_toward(enemy.velocity.x, 0, enemy.SPEED)

	enemy.move_and_slide()
