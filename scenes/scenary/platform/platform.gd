@tool
extends Node2D

class_name Platform

@export var collision : CollisionShape2D
@onready var mesh := $MeshInstance2D

func _ready() -> void:
	if collision != null:
		mesh.scale.x = collision.shape.size.x
		mesh.scale.y = collision.shape.size.y

func _process(_delta: float) -> void:
	if Engine.is_editor_hint() and collision != null:
		mesh.scale.x = collision.shape.size.x
		mesh.scale.y = collision.shape.size.y

func release():
	var tween = create_tween()
	tween.tween_property(self, "position:x", position.x - 600, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.finished.connect(on_animation_concluded)
	
func on_animation_concluded():
	queue_free()
