extends Area2D

@export var respawn := 2.0


# Checked every frame, not just on entry, so a gust spent inside still recharges.
func _physics_process(_delta: float) -> void:
	if not visible:
		return
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and not body.has_gust:
			body.has_gust = true
			use_up()
			return


func use_up() -> void:
	hide()
	await get_tree().create_timer(respawn, false).timeout
	show()


func _draw() -> void:
	for radius: float in [11.0, 7.0, 3.0]:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU * 0.8, 16, Color(0.75, 0.95, 1.0), 1.5)
