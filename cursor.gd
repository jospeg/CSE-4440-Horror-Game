extends Control

@export var radius: float = 4.0
@export var thickness: float = 2.0
@export var color: Color = Color.WHITE
@export var filled: bool = false

func _draw() -> void:
	if filled:
		draw_circle(Vector2.ZERO, radius, color)
	else:
		# draw_arc with a full circle gives you a ring
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, color, thickness, true)
