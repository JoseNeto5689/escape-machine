extends Node2D

signal concluded

@onready var timer := $Timer
@onready var progress_bar := $TextureProgressBar
@onready var dialog : Dialog = $Dialog

func _on_timer_timeout() -> void:
	dialog.show_notification("You get one charcoal", 2)
	concluded.emit()
	timer_pause()
	
func _process(_delta: float) -> void:
	progress_bar.value = get_percentage()

func get_percentage():
	if timer.is_stopped():
		return 0
	return abs(int(100-(timer.time_left/timer.wait_time)*100))

func interaction_started(player: Node2D, pressed: bool):
	if not player.has_charcoal:
		if pressed:
			timer_start()
		elif not pressed:
			timer_pause()


func _on_area_2d_body_entered(body: Node2D) -> void:

	if body.has_signal("interact"):
		body.interact.connect(interaction_started)
		concluded.connect(body.get_charcoal)

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.interact.is_connected(interaction_started):
		body.interact.disconnect(interaction_started)
		concluded.disconnect(body.get_charcoal)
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
