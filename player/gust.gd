extends Area2D

@export var speed := 260.0
@export var lifetime := 0.35
@export var force := 160.0

var dir := 1.0

@onready var leaves: CPUParticles2D = $Leaves


func _ready() -> void:
	leaves.direction.x = -dir
	leaves.emitting = true


func _physics_process(delta: float) -> void:
	position.x += dir * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		finish()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
	for pass_width: float in [4.0, 2.0]:
		var color := Color("434b63") if pass_width > 2.0 else Color("e2f7f5")
		draw_arc(Vector2(-3, 0), 6.0, -1.2, 1.2, 8, color, pass_width)
		draw_arc(Vector2(-9, 0), 6.0, -0.9, 0.9, 8, color, pass_width)


# Leaves the last few leaves behind to finish falling.
func finish() -> void:
	if is_queued_for_deletion():
		return
	leaves.emitting = false
	leaves.reparent.call_deferred(get_parent())
	get_tree().create_timer(leaves.lifetime, false).timeout.connect(leaves.queue_free)
	queue_free.call_deferred()
	set_physics_process(false)
	hide()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("push"):
		body.push(dir, force)
	finish()
