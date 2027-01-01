extends CharacterBody2D

class_name Player

@export var SPEED = 0
@export var JUMP_VELOCITY = 0
@export var DASH_SPEED := 2500.0
@export var DASH_DURATION := 0.2
@export var DASH_COOLDOWN := 1.0

@export var projectile_scene : PackedScene
@export var grenade_scene : PackedScene
@export var life : float = 0.0
@export var bullets := 0
@export var grenades := 0
@export var shotgun_sprite : CompressedTexture2D
@export var rifle_sprite : CompressedTexture2D

@onready var hud : HUD = $HUD
@onready var animation := $AnimatedSprite2D
@onready var shoot_sound := $AudioStreamPlayer2D
@onready var hit_sound := $HitSound
@onready var bullet_cooldown := $BulletCoolDown
@onready var grenade_cooldown := $GrenadeCoolDown
@onready var jump_cooldown := $JumpTimer
@onready var gun_sprite := $GunPivot/Sprite2D

signal shoot(direction: Vector2, weapon_name: String,spawn: Vector2, projectile: PackedScene)
signal interact(player: Node2D, pressed: bool)
signal died

var has_charcoal = false
var can_jump = true
var can_shoot = true
var can_throw = true
var can_dash = true
var is_dashing = false

var dash_direction := 1.0
var max_life : float = 0

var weapons = ["shotgun", "rifle", "knife"]
var current_weapon_index := 0


func _ready() -> void:
	max_life = life
	max_life += 1.0

	hud.update_health_bar((life/max_life)*100)
	hud.change_weapon_ammunition(bullets)
	hud.change_grenades_quantity(grenades)



func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				change_weapon(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				change_weapon(1)
	
	
	if event.is_action_pressed("click") and bullets >= 1 and can_shoot:
		shoot_sound.play()
		bullets -= 1
		hud.change_weapon_ammunition(bullets)
		can_shoot = false
		bullet_cooldown.start()

		var mouse_position = get_global_mouse_position()
		var direction = $GunPivot/Marker2D.global_position.direction_to(mouse_position).normalized()
		
		if weapons[current_weapon_index] == "knife":
			$KnifeAttack.show()
			$KnifeAttack.play("default")
			await get_tree().create_timer(1).timeout
			$KnifeAttack.hide()
		
		shoot.emit(direction, weapons[current_weapon_index],$GunPivot/Marker2D.global_position, projectile_scene)

		if global_position.direction_to(get_global_mouse_position()).x < 0:
			change_animation(-1)
		else:
			change_animation(1)

	elif event.is_action_pressed("right_click") and grenades >= 1 and can_throw:
		grenades -= 1
		hud.change_grenades_quantity(grenades)
		can_throw = false
		grenade_cooldown.start()

		var mouse_position = get_global_mouse_position()
		var direction = global_position.direction_to(mouse_position).normalized()

		shoot.emit(direction, "grenade",global_position, grenade_scene)

		if global_position.direction_to(get_global_mouse_position()).x < 0:
			change_animation(-1)
		else:
			change_animation(1)

	elif event.is_action_pressed("dash") and can_dash:
		start_dash()

	elif event.is_action_pressed("interact"):
		interact.emit(self, true)

	elif event.is_action_released("interact"):
		interact.emit(self, false)


func _physics_process(delta: float) -> void:
	if is_dashing:
		velocity.x = dash_direction * DASH_SPEED
		velocity.y = 0
	else:
		if not is_on_floor():
			velocity += get_gravity() * delta

		if not is_on_floor() and jump_cooldown.is_stopped() and can_jump:
			jump_cooldown.start()

		if is_on_floor():
			can_jump = true

		if is_on_floor() and Input.is_action_just_pressed("down"):
			velocity.y += 2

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


func start_dash() -> void:
	can_dash = false
	is_dashing = true

	var direction = Input.get_axis("left", "right")

	if direction != 0:
		dash_direction = sign(direction)
	else:
		dash_direction = -1 if animation.flip_h else 1

	velocity.y = 0
	velocity.x = dash_direction * DASH_SPEED
	$CollisionShape2D.disabled = true
	await get_tree().create_timer(DASH_DURATION).timeout
	$CollisionShape2D.disabled = false

	is_dashing = false

	await get_tree().create_timer(DASH_COOLDOWN).timeout

	can_dash = true
	
func change_weapon(direction: int):
	current_weapon_index = wrapi(
		current_weapon_index + direction,
		0,
		weapons.size()
	)

	var weapon = weapons[current_weapon_index]
	hud.change_weapon_sprite(weapon)
	if weapon == "rifle":
		gun_sprite.show()
		gun_sprite.texture = rifle_sprite
	elif weapon == "shotgun":
		gun_sprite.show()
		gun_sprite.texture = shotgun_sprite
	elif weapon == "knife":
		gun_sprite.hide()

func jump():
	velocity.y = -JUMP_VELOCITY


func change_animation(direction : float):
	if direction == 0.0:
		animation.play("idle")
	elif direction > 0:
		animation.play("walking")
		animation.flip_h = false
		$KnifeAttack.flip_h = false
		$KnifeAttack.position.x = 57
	elif direction < 0:
		animation.play("walking")
		animation.flip_h = true
		$KnifeAttack.flip_h = true
		$KnifeAttack.position.x = -57

func get_charcoal():
	has_charcoal = true


func remove_charcoal():
	has_charcoal = false


func reset_ammo():
	bullets = 15
	grenades = 3
	hud.change_weapon_ammunition(bullets)
	hud.change_grenades_quantity(grenades)


func hit(damage: int):
	hit_sound.play()
	life -= damage

	var new_hp = life * (100/max_life)
	hud.update_health_bar(new_hp)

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


func get_ammunition():
	bullets += 20
	hud.change_weapon_ammunition(bullets)


func recover_health(cure : int):
	life += cure

	if life > max_life:
		life = max_life

	var new_life = (life/max_life) * 100
	hud.update_health_bar(new_life)
