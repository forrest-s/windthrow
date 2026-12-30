@tool
extends Area2D

const HEIGHT := 12.0
const COLOR := Color(0.72, 0.25, 0.38)

@export var width := 18.0:
	set(value):
		width = value
		update_size()


func _ready() -> void:
	update_size()


# The hitbox is a little smaller than the art, so near misses are safe.
func update_size() -> void:
	if not is_node_ready():
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width - 6.0, HEIGHT - 4.0)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position.y = -shape.size.y / 2.0
	queue_redraw()


func _draw() -> void:
	var count := maxi(1, roundi(width / 6.0))
	var step := width / count
	for i in count:
		var x := -width / 2.0 + i * step
		draw_colored_polygon([Vector2(x, 0), Vector2(x + step / 2.0, -HEIGHT), Vector2(x + step, 0)], COLOR)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
