extends State
@export var enemy : Enemy
@onready var sprite := $"../../AnimatedSprite2D"
@onready var raycast : RayCast2D = $"../../RayCast2D"

var direction := 1

func _enter(params):
	sprite.play("walking_gun")
	
	if params != null:
		print(params["direction"])
		if params["direction"] < 0:
			sprite.flip_h = false
			direction = 1
			raycast.position.x = 70
		
		elif params["direction"] > 0:
			sprite.flip_h = true
			direction = -1
			raycast.position.x = -70
	
func _exit():
	pass

func _update(_delta: float):
	pass
	
func _physics_update(delta: float):
	if not enemy.is_on_floor():
		enemy.velocity += enemy.get_gravity() * delta
	
	if not raycast.is_colliding():
		sprite.flip_h = !sprite.flip_h
		direction *= -1
		raycast.position.x *= -1
	enemy.velocity.x = direction * enemy.SPEED
	enemy.move_and_slide()
