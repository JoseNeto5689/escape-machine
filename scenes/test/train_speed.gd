extends Node

@onready var player: Player = $"../Player"
@onready var hud: HUD = $"../Player".hud
@onready var timer: Timer = $Timer

@export var max_speed := 100.0
@export var acceleration := 30.0
@export var deceleration := 0.5
@export var whistle_penalty := 15.0

@export var min_pressure := 25.0
@export var max_pressure := 75.0

var speed := 50.0
var target_speed := 50.0
var pressure := 50.0

signal game_over


func _ready() -> void:
	player.get_charcoal()
	player.remove_charcoal()

	timer.one_shot = true


func _process(delta: float) -> void:
	# Velocidade diminui naturalmente.
	target_speed = maxf(target_speed - deceleration * delta, 0.0)

	# Velocidade real acompanha a velocidade desejada.
	speed = move_toward(speed, target_speed, acceleration * delta)

	# Pressao acompanha a velocidade.
	pressure = speed

	hud.update_pression_gauge(pressure)

	check_pressure()


func check_pressure() -> void:
	if pressure < min_pressure or pressure > max_pressure:
		if timer.is_stopped():
			timer.start()
	else:
		if not timer.is_stopped():
			timer.stop()


func _on_whistle_wistle_used() -> void:
	# Reduz gradualmente a velocidade desejada.
	target_speed = maxf(target_speed - whistle_penalty, 0.0)


func _on_boiler_concluded() -> void:
	if player.has_charcoal:
		# Aumenta gradualmente a velocidade desejada.
		target_speed = minf(target_speed + acceleration, max_speed)

		player.remove_charcoal()


func _on_charcoal_concluded() -> void:
	if not player.has_charcoal:
		player.get_charcoal()


func _on_timer_timeout() -> void:
	game_over.emit()
	print("Game over")
