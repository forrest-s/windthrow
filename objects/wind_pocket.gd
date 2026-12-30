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


func _process(delta: float) -> void:
	rotation += 5.0 * delta


func _draw() -> void:
	for pass_width: float in [4.0, 2.0]:
		var color := Color("434b63") if pass_width > 2.0 else Color("e2f7f5")
		for i in 3:
			var start := i * TAU / 3.0
			draw_arc(Vector2.ZERO, 11.0, start, start + 1.5, 12, color, pass_width)
			draw_arc(Vector2.ZERO, 5.0, start + 0.8, start + 2.2, 8, color, pass_width)
