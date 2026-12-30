@tool
extends Area2D

const HEIGHT := 12.0
const TEXTURE := preload("res://assets/thorns.png")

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
	draw_texture_rect(TEXTURE, Rect2(-width / 2.0, -HEIGHT, width, HEIGHT), true)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
