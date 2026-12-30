extends Area2D

@export var speed := 260.0
@export var lifetime := 0.35
@export var force := 160.0

var dir := 1.0


func _physics_process(delta: float) -> void:
	position.x += dir * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("push"):
		body.push(dir, force)
	queue_free()
