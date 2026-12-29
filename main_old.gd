extends Node2D
@onready var canvas_modulate := $CanvasModulate

@onready var enemy_spawn_1 := $EnemySpawn
@onready var enemy_spawn_2 := $EnemySpawn2
@onready var enemy_spawn_3 := $EnemySpawn3
@onready var enemy_spawn_4 := $EnemySpawn4
@onready var enemy_spawn_5 := $EnemySpawn5
@onready var enemy_spawn_6 := $EnemySpawn6

@onready var enemies := $Enemies

var current_wagon = 0

func _ready() -> void:
	$Player.died.connect(game_over)
	$TrainSpeed.died.connect(game_over)
	$TrainConnection2.concluded.connect($TrainSpeed.increase_speed)
	$TrainConnection3.concluded.connect($TrainSpeed.increase_speed)
	$TrainConnection4.concluded.connect($TrainSpeed.increase_speed)
	$TrainConnection4.concluded.connect(activate_arena)
	$Boss.win.connect(win_game)

func game_over():
	call_deferred("change_scene")
	
func activate_arena(_increase_speed):
	$StaticBody2D4/CollisionShape2D.disabled = false
	$StaticBody2D3/CollisionShape2D.disabled = false

func win_game():
	call_deferred("change_scene2")
	
func change_scene2():
	screen_fade()
	for item in get_tree().root.get_children():
		if item is CharacterBody2D:
			item.queue_free()
	await get_tree().create_timer(2).timeout
	get_tree().change_scene_to_file("res://scenes/ui/win.tscn")
	
func change_scene():
	screen_fade()
	for item in get_tree().root.get_children():
		if item is CharacterBody2D:
			item.queue_free()
	await get_tree().create_timer(2).timeout
	get_tree().change_scene_to_file("res://scenes/ui/game_over.tscn")
	
func screen_fade():
	var tween = create_tween()
	
	canvas_modulate.color = Color(1, 1, 1, 1)
	
	tween.tween_property(
		canvas_modulate,
		"color",
		Color(0.0, 0.0, 0.0, 1),
		1 
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)





func _on_timer_timeout() -> void:
	if $Wagon3 != null and $Wagon2 != null and $Wagon1 != null:
		if current_wagon == 1:
			enemy_spawn_3.spawn_enemy()
			enemy_spawn_4.spawn_enemy()
		if current_wagon == 2:
			enemy_spawn_2.spawn_enemy()
			enemy_spawn_5.spawn_enemy()
		if current_wagon == 3:
			enemy_spawn_3.spawn_enemy()
			enemy_spawn_4.spawn_enemy()
	if $Wagon3 == null and $Wagon2 != null and $Wagon1 != null:
		if current_wagon == 1:
			enemy_spawn_3.spawn_enemy()
			enemy_spawn_4.spawn_enemy()
			enemy_spawn_2.spawn_enemy()
		if current_wagon == 2:
			enemy_spawn_2.spawn_enemy()
			enemy_spawn_3.spawn_enemy()
			enemy_spawn_1.spawn_enemy()
	if $Wagon3 == null and $Wagon2 == null and $Wagon1 != null:
		if current_wagon == 1:
			enemy_spawn_1.spawn_enemy()
			enemy_spawn_2.spawn_enemy()

func _on_area_2d_body_entered(body: Node2D) -> void:
	current_wagon = 1


func _on_area_2d_2_body_entered(body: Node2D) -> void:
	current_wagon = 2

func _on_area_2d_3_body_entered(body: Node2D) -> void:
	current_wagon = 3


func _on_wagon_1_tree_exited() -> void:
	$Boss.spawn()


func _on_area_2d_4_body_entered(body: Node2D) -> void:
	change_scene()
