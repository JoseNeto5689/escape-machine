extends MarginContainer
class_name Dialog

@onready var nine_patch_panel := $NinePatchRect
@onready var margin_container := $MarginContainer
@onready var rich_text: RichTextLabel = $MarginContainer/RichTextLabel

@export var max_chars_per_line := 35
@export var typing_speed := 0.01


var dialogues: Array[String] = []
var current_dialogue := 0
var is_dialogue_active := false
var is_typing := false

var typing_timer := 0.0

signal dialogue_started
signal dialogue_finished

func start_dialogue(messages: Array[String]) -> void:
	dialogue_started.emit()
	dialogues = messages
	current_dialogue = 0
	is_dialogue_active = true

	show_next_dialogue()


func show_next_dialogue() -> void:
	if current_dialogue >= dialogues.size():
		end_dialogue()
		return

	var formatted_text := break_text(dialogues[current_dialogue])

	rich_text.clear()
	rich_text.append_text(formatted_text)

	rich_text.visible_characters = 0

	is_typing = true
	typing_timer = 0.0

	current_dialogue += 1


func break_text(text: String) -> String:
	var words = text.split(" ")
	var result := ""
	var current_line := ""

	for word in words:
		if current_line.is_empty():
			current_line = word
		elif current_line.length() + word.length() + 1 <= max_chars_per_line:
			current_line += " " + word
		else:
			result += current_line + "\n"
			current_line = word

	result += current_line

	return result


func _process(delta: float) -> void:
	if is_typing:
		typing_timer += delta

		if typing_timer >= typing_speed:
			typing_timer = 0.0
			rich_text.visible_characters += 1

			if rich_text.visible_characters >= rich_text.get_total_character_count():
				is_typing = false

	if not is_dialogue_active:
		return

	if Input.is_action_just_pressed("next_dialogue"):
		if is_typing:
			rich_text.visible_characters = -1
			is_typing = false
		else:
			show_next_dialogue()


func end_dialogue() -> void:
	dialogue_finished.emit()
	is_dialogue_active = false
	is_typing = false
	hide()
	

func show_notification(message: String, duration: float) -> void:
	show()
	if is_typing:
		return

	nine_patch_panel.show()
	rich_text.show()

	rich_text.clear()
	rich_text.text = break_text(message)
	rich_text.visible_characters = 0

	is_typing = true
	typing_timer = 0.0

	# Aguarda a digitação terminar.
	while is_typing:
		await get_tree().process_frame

	# Aguarda o tempo de exibição.
	await get_tree().create_timer(duration).timeout
	
	rich_text.text = ""
	rich_text.clear()
	hide()


func _ready() -> void:
	pass
