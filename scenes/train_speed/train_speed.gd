extends Node
class_name TrainSpeed

@export var train_speed := 0
@export var velocity_decay := 0

@export var necessary_speed = 0
@export var necessary_speed_increase = 0

var times_speed_increased := 0

signal died

func _process(delta: float) -> void:
	if not $TimeToDie.is_stopped() and train_speed >= necessary_speed:
		$TimeToDie.stop()
		necessary_speed += necessary_speed_increase
		$SpeedCheck.start()
		$CanvasLayer/Control/AnimatedSprite2D.hide()
		

func increase_speed(increase_value):
	train_speed += increase_value
	times_speed_increased += 1
	$CanvasLayer/Control/SpeedMeter.change_speed_value(times_speed_increased)
	if times_speed_increased >= 3:
		$CanvasLayer/Control/AnimatedSprite2D2.show()
	if times_speed_increased >= 4:
		died.emit()

func reset():
	times_speed_increased = 0
	$CanvasLayer/Control/AnimatedSprite2D2.hide()


func _on_speed_check_timeout() -> void:
	if train_speed < necessary_speed:
		$CanvasLayer/Control/AnimatedSprite2D.show()
		$TimeToDie.start()
		return
	necessary_speed += necessary_speed_increase
	$SpeedCheck.start()


func _on_time_to_die_timeout() -> void:
	died.emit()
