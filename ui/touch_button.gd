extends TouchScreenButton

@export var label := ""
@export var radius := 18.0


func _ready() -> void:
	pressed.connect(queue_redraw)
	released.connect(queue_redraw)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1, 1, 1, 0.5 if is_pressed() else 0.22))
	draw_string(ThemeDB.fallback_font, Vector2(-radius, 3), label,
			HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 8)
