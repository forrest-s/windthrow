extends CharacterBody2D

@export var friction := 300.0
@export var gravity := 900.0


func push(dir: float, force: float) -> void:
	velocity.x = dir * force


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	move_and_slide()
