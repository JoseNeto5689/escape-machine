extends Node2D

signal concluded

@onready var timer := $Timer
@onready var progress_bar := $TextureProgressBar

@export var platform : Node2D
@export var connected_plataform : Node2D

func _on_timer_timeout() -> void:
	concluded.emit(200)
	timer_pause()
	platform.release()
	queue_free()

func _process(_delta: float) -> void:
	progress_bar.value = get_percentage()

func get_percentage():
	if timer.is_stopped():
		return 0
	return abs(int(100-(timer.time_left/timer.wait_time)*100))

func interaction_started(_player: Node2D, pressed: bool):
	if pressed:
		timer_start()
	elif not pressed:
		timer_pause()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_signal("interact") and platform != null and connected_plataform == null:
		body.interact.connect(interaction_started)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.interact.is_connected(interaction_started):
		body.interact.disconnect(interaction_started)
	timer_stop()
	
	
	
func timer_pause():
	timer.paused = true
	
func timer_start():
	if timer.paused == true and timer.is_stopped():
		timer.paused = false
		timer.start()
	elif timer.paused == true:
			timer.paused = false
	else:
		timer.start()
	
func timer_stop():
	timer.stop()
