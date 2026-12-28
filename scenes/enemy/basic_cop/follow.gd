extends State

@export var distance_to_follow := 0
@export var enemy : Enemy
@onready var raycast : RayCast2D = $"../../RayCast2D"

var raycast_position

var direction : float

func _enter(params):
	raycast_position = $"../../RayCast2D".position.x
	pass
	
func _exit():
	pass
	
func _update(_delta: float):
	var distance = enemy.global_position.distance_to(enemy.player.global_position)
	if distance > distance_to_follow:
		$"..".change_state("wandering", {"direction" : direction})
	pass
func _physics_update(delta: float):
	
	if enemy.player == null:
		return
	
	if not raycast.is_colliding() and enemy.is_on_floor():
		enemy.velocity.y = -1 * enemy.JUMP_VELOCITY
	# Add the gravity.
	if not enemy.is_on_floor():
		enemy.velocity += enemy.get_gravity() * delta
	
	var is_left = false
	print(enemy.global_position.x < enemy.player.global_position.x)
	if enemy.global_position.x < enemy.player.global_position.x:
		is_left = true
		raycast.position.x = raycast_position
	
	else:
		is_left = false
		raycast.position.x = -raycast_position
		#enemy.turn_right()
	
	direction = move_toward(1.0 if is_left else -1.0,0, 0.01)
	
	enemy.change_animation(direction)
	if direction:
		enemy.velocity.x = direction * enemy.SPEED
	else:
		enemy.velocity.x = move_toward(enemy.velocity.x, 0, enemy.SPEED)
	
	if enemy.turret_mode:
		enemy.velocity.x = 0
	
	enemy.move_and_slide()
	
