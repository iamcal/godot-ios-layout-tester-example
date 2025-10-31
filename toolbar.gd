extends Node2D

func _ready() -> void:
	get_viewport().size_changed.connect(on_resize)

func on_resize():
	pass

func _draw() -> void:
	draw_rect(Rect2(100,100, 500, 50), Color.PINK)
