extends Node2D

signal concluded

@onready var timer := $Timer
@onready var progress_bar := $TextureProgressBar

@export var train_speed : TrainSpeed
@export var charcoal_speed_value := 0

func _on_timer_timeout() -> void:
	concluded.emit()
	timer_pause()
	train_speed.increase_speed(charcoal_speed_value)
	
func _process(_delta: float) -> void:
	progress_bar.value = get_percentage()

func get_percentage():
	if timer.is_stopped():
		return 0
	return abs(int(100-(timer.time_left/timer.wait_time)*100))

func interaction_started(player: Node2D, pressed: bool):
	if player.has_charcoal:
		if pressed:
			timer_start()
		elif not pressed:
			timer_pause()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_signal("interact") and body.has_charcoal:
		body.interact.connect(interaction_started)
		concluded.connect(body.remove_charcoal)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.interact.is_connected(interaction_started):
		body.interact.disconnect(interaction_started)
		concluded.disconnect(body.remove_charcoal)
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
