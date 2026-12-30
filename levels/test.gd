extends "res://levels/level.gd"

const TILE := 18


func _physics_process(_delta: float) -> void:
	if $Player.position.y > level_size.y + 40:
		$Player.die()


# One square per tile, for judging jump and slide distances.
func _draw() -> void:
	var color := Color(1, 1, 1, 0.06)
	for x in range(0, level_size.x + 1, TILE):
		draw_line(Vector2(x, 0), Vector2(x, level_size.y), color)
	for y in range(0, level_size.y + 1, TILE):
		draw_line(Vector2(0, y), Vector2(level_size.x, y), color)
