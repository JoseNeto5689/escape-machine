extends CanvasLayer

class_name HUD

@onready var pression_gauge : PressionGauge = $TopLeft/PressionGauge 
@onready var hp_bar := $TopRight/TextureProgressBar
@onready var dash_bar := $TopRight/TextureProgressBar2
@onready var weapons := $BottomRight/AnimatedSprite2D
@onready var ammunition := $BottomRight/Label
@onready var grenade := $TopRight/TextureProgressBar2/Label
@onready var dialog_panel := $Dialog/Panel
@onready var dialog_label := $Dialog/Panel/MarginContainer/Label

enum WeaponSprite {
	RIFLE,
	SHOTGUN
}


func update_pression_gauge(value: float):
	# Min 0 and Max 100
	pression_gauge.change_needle_short(clampi(value, 0, 100))

func update_health_bar(value: float):
	# Min 0 and Max 100
	hp_bar.value = clampi(value, 0, 100)

func update_dash_bar(value: float):
	# Min 0 and Max 100
	dash_bar.value = clampi(value, 0, 100)

func change_weapon_sprite(weapon_name: String):
	weapons.play(weapon_name)
			

func change_weapon_ammunition_with_max(max_bullets: int, bullets: int):
	ammunition.text = str(bullets) + "/" + str(max_bullets)

func change_weapon_ammunition(bullets: int):
	ammunition.text = str(bullets)
	
func change_grenades_quantity(grenades: int):
	grenade.text = str(grenades)

func hide_text():
	dialog_panel.hide()
	
func show_text():
	dialog_panel.show()
	
func write_text(text: String, delay: float):
	dialog_label.bbcode_enabled = true
	dialog_label.text = ""

	dialog_label.append_text("[color=#00000000]" + text + "[/color]")

	for i in range(text.length()):
		dialog_label.remove_paragraph(0)
		dialog_label.append_text(
			"[color=#ffffff]" + text.substr(0, i + 1) + "[/color]" +
			"[color=#00000000]" + text.substr(i + 1) + "[/color]"
		)

		await get_tree().create_timer(delay).timeout
	
func _ready() -> void:
	write_text("Use WASD to move your character, left-click to shoot, and right-click to throw grenades at your enemies!", 0.02)
	
