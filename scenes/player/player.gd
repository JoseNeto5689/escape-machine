extends CharacterBody2D

@export var SPEED = 0
@export var JUMP_VELOCITY = 0
@export var projectile_scene : PackedScene
@export var grenade_scene : PackedScene
@export var life := 0
@export var bullets := 0
@export var grenades := 0

signal shoot(direction: Vector2, spawn: Vector2, projectile: PackedScene)
signal interact(player: Node2D, pressed: bool)
signal died

var has_charcoal = false
var can_jump = true
var can_shoot = true
var can_throw = true
var max_life = 0

func _ready() -> void:
	max_life = life
	$CanvasLayer/Panel/VBoxContainer/Label.text = str(bullets)
	$CanvasLayer/Panel2/VBoxContainer/Label.text = str(grenades)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("click") and bullets >= 1 and can_shoot:
		$AudioStreamPlayer2D.play()
		bullets -= 1
		$CanvasLayer/Panel/VBoxContainer/Label.text = str(bullets)
		can_shoot = false
		$BulletCoolDown.start()
		var mouse_position = get_global_mouse_position()
		var direction = global_position.direction_to(mouse_position).normalized()
		shoot.emit(direction, global_position, projectile_scene)
		if global_position.direction_to(get_global_mouse_position()).x < 0:
			change_animation(-1)
		else:
			change_animation(1)
		
	elif event.is_action_pressed("right_click") and grenades >= 1 and can_throw:
		grenades -= 1
		$CanvasLayer/Panel2/VBoxContainer/Label.text = str(grenades)
		can_throw = false
		$GrenadeCoolDown.start()
		var mouse_position = get_global_mouse_position()
		var direction = global_position.direction_to(mouse_position).normalized()
		shoot.emit(direction, global_position, grenade_scene)
		if global_position.direction_to(get_global_mouse_position()).x < 0:
			change_animation(-1)
		else:
			change_animation(1)
	
	elif event.is_action_pressed("interact"):
		interact.emit(self, true)
	
	elif event.is_action_released("interact"):
		interact.emit(self, false)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if not is_on_floor() and $JumpTimer.is_stopped() and can_jump == true:
		$JumpTimer.start()
		
	if is_on_floor():
		can_jump = true
		
	if is_on_floor() and Input.is_action_just_pressed("down"):
		position.y += 2

	if (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("up")) and can_jump:
		jump()

	var direction := Input.get_axis("left", "right")
	change_animation(direction)
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if direction != 0:
		if global_position.direction_to(get_global_mouse_position()).x < 0:
			change_animation(-1)
		else:
			change_animation(1)
	move_and_slide()
	
func jump():
	velocity.y = (-1*JUMP_VELOCITY)

func change_animation(direction : float):
	if direction == 0.0:
		$AnimatedSprite2D.play("idle_gun")
	elif direction > 0:
		$AnimatedSprite2D.play("walking_gun")
		$AnimatedSprite2D.flip_h = false
	elif direction < 0:
		$AnimatedSprite2D.play("walking_gun")
		$AnimatedSprite2D.flip_h = true

func get_charcoal():
	has_charcoal = true

func remove_charcoal():
	has_charcoal = false
	
func reset_ammo():
	bullets = 15
	grenades = 3
	$CanvasLayer/Panel/VBoxContainer/Label.text = str(bullets)
	$CanvasLayer/Panel2/VBoxContainer/Label.text = str(grenades)
func hit(damage: int):
	$HitSound.play()
	life -= damage
	$CanvasLayer/TextureProgressBar.value -= damage * (100/max_life)
	if life <= 0:
		die()
		
func die():
	died.emit()
	

func _on_jump_timer_timeout() -> void:
	can_jump = false


func _on_bullet_cool_down_timeout() -> void:
	can_shoot = true


func _on_grenade_cool_down_timeout() -> void:
	can_throw = true
