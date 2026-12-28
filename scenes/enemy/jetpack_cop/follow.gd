extends State

@export var enemy : CharacterBody2D
@onready var raycast : RayCast2D = $"../../RayCast2D"
var start_direction := 1.0
var slow_start = false

func _enter(params):
	if params:
		slow_start = true
	
	
func _exit():
	pass
	
func _update(_delta: float):
	pass
func _physics_update(delta: float):
	
	if not raycast.is_colliding() and enemy.is_on_floor():
		enemy.velocity.y = -1 * enemy.JUMP_VELOCITY
	# Add the gravity.
	if not enemy.is_on_floor():
		enemy.velocity += enemy.get_gravity() * delta
	
	var direction := 0.0
	if slow_start:
		direction = move_toward(start_direction, 0, 0.005)
	else:
		direction = start_direction
		
	$"../../AnimatedSprite2D".play("walking")
	if direction:
		enemy.velocity.x = direction * enemy.SPEED
	else:
		enemy.velocity.x = move_toward(enemy.velocity.x, 0, enemy.SPEED)

	enemy.move_and_slide()
	
