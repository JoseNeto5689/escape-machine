extends Node2D

@export var speed := 0
@export var damage := 1

var direction := Vector2.ZERO

func launch(spawn: Vector2, new_direction: Vector2):
	direction = new_direction
	rotation_degrees = rad_to_deg(new_direction.angle())
	global_position = spawn
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_timer_timeout() -> void:
	queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("hit"):
		body.hit(damage)
		queue_free()
