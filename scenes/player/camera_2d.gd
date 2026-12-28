extends Camera2D

@export var shake_intensity: float = 1.0
@export var start_shake := false

var shake_timer: float = 0.0
var original_offset: Vector2

func _ready():
	original_offset = offset
	#start_shaking()

func start_shaking():
	start_shake = true
	
func stop_shaking():
	start_shake = false

func _process(delta):
	return
	var strength = shake_intensity
	
	offset = original_offset + Vector2(
		randf_range(-strength, strength),
		randf_range(-strength, strength)
	)
