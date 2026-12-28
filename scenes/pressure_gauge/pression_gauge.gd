extends Node2D

class_name PressionGauge
@onready var needle_short = $Pivot

func convert_value(value: int) -> int:
	return int((clampi(value, 0, 100) * 2.1) - 105)
	

func change_needle_short(value: int):
	var new_angle = convert_value(value)
	needle_short.rotation_degrees = new_angle
	
