extends CharacterBody2D

@export var speed := 40.0
@export var gravity := 900.0
@export var stun_time := 0.4

var dir := 1.0
var stun := 0.0

@onready var ledge: RayCast2D = $Ledge
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func push(push_dir: float, force: float) -> void:
	velocity.x = push_dir * force
	stun = stun_time


func die() -> void:
	queue_free()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	if stun > 0.0:
		stun -= delta
	else:
		if is_on_floor() and (is_on_wall() or not ledge.is_colliding()):
			dir *= -1.0
			ledge.position.x *= -1.0
			ledge.force_raycast_update()
		velocity.x = dir * speed
	move_and_slide()


func _process(_delta: float) -> void:
	sprite.flip_h = dir > 0.0
	sprite.play("shoved" if stun > 0.0 else "walk")


func _on_hitbox_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var above: bool = body.global_position.y < global_position.y
	if body.is_slam_hit() or (body.is_falling_hit() and above):
		body.bounce()
		die()
	else:
		body.die()
