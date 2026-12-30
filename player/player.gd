extends CharacterBody2D

const SPENT_COLOR := Color(0.74, 0.8, 0.92)

# Hits register a frame or two late, often after the player has already landed,
# so a fall or slam still counts as a stomp for this long afterwards.
const FALL_GRACE := 0.05
const SLAM_GRACE := 0.1

@export_group("Run")
@export var speed := 120.0
@export var accel := 900.0
@export var friction := 1100.0

@export_group("Jump")
@export var gravity := 900.0
@export var fall_multiplier := 1.4
@export var max_fall := 400.0
@export var jump_velocity := -300.0
@export var jump_cut := 0.45
@export var coyote_time := 0.1
@export var buffer_time := 0.1
@export var bounce_velocity := -250.0

@export_group("Gust")
@export var gust_scene: PackedScene
@export var dash_speed := 300.0
@export var dash_time := 0.15
@export var gust_cooldown := 0.25

@export_group("Slam")
@export var slam_speed := 450.0
@export var slam_windup := 0.08
@export var slam_gust_time := 0.15

var facing := 1.0
var has_gust := true
var coyote := 0.0
var buffer := 0.0
var dash_left := 0.0
var cooldown_left := 0.0
var slamming := false
var windup_left := 0.0
var fall_grace := 0.0
var slam_grace := 0.0

var was_on_floor := true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var leaves: CPUParticles2D = $Leaves


func _process(delta: float) -> void:
	sprite.scale = sprite.scale.lerp(Vector2.ONE, 1.0 - exp(-12.0 * delta))
	update_animation()


func update_animation() -> void:
	sprite.flip_h = facing < 0.0
	sprite.modulate = Color.WHITE if has_gust else SPENT_COLOR
	leaves.emitting = is_dashing() or slamming
	leaves.direction = Vector2.UP if slamming else Vector2(-facing, 0.0)

	if is_dashing():
		sprite.play("dash")
		sprite.scale = Vector2(1.15, 0.9)
	elif slamming:
		sprite.play("slam")
		sprite.scale = Vector2(0.8, 1.25)
	elif not is_on_floor():
		sprite.play("jump" if velocity.y < 0.0 else "fall")
		if was_on_floor and velocity.y < 0.0:
			sprite.scale = Vector2(0.8, 1.2)
	else:
		sprite.play("run" if absf(velocity.x) > 5.0 else "idle")
		if not was_on_floor:
			sprite.scale = Vector2(1.2, 0.8)
	was_on_floor = is_on_floor()


func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0 and not is_dashing():
		facing = signf(dir)

	cooldown_left -= delta
	fall_grace = FALL_GRACE if velocity.y > 0.0 else fall_grace - delta
	slam_grace = SLAM_GRACE if slamming else slam_grace - delta
	if is_on_floor():
		coyote = coyote_time
		# Not while dashing, or a dash off a ledge would leave a second one for the air.
		if not is_dashing() and not slamming:
			has_gust = true
	else:
		coyote -= delta

	if Input.is_action_just_pressed("jump"):
		buffer = buffer_time
	else:
		buffer -= delta

	if can_use_gust():
		if Input.is_action_just_pressed("dash"):
			spend_gust()
			dash_left = dash_time
		elif Input.is_action_just_pressed("throw") and gust_scene:
			spend_gust()
			throw_gust(facing)
		elif Input.is_action_just_pressed("slam") and not is_on_floor():
			spend_gust()
			slamming = true
			windup_left = slam_windup

	if is_dashing():
		dash_left -= delta
		velocity = Vector2(facing * dash_speed, 0.0)
		move_and_slide()
		if is_on_wall():
			dash_left = 0.0
		if not is_dashing():
			velocity.x = facing * speed
		return

	if slamming:
		windup_left -= delta
		velocity = Vector2(0.0, 0.0 if windup_left > 0.0 else slam_speed)
		move_and_slide()
		if is_on_floor():
			land_slam()
		return

	if not is_on_floor():
		var g := gravity * (fall_multiplier if velocity.y > 0.0 else 1.0)
		velocity.y = minf(velocity.y + g * delta, max_fall)

	if buffer > 0.0 and coyote > 0.0:
		velocity.y = jump_velocity
		buffer = 0.0
		coyote = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut

	var rate := accel if dir != 0.0 else friction
	velocity.x = move_toward(velocity.x, dir * speed, rate * delta)
	move_and_slide()


func is_dashing() -> bool:
	return dash_left > 0.0


func can_use_gust() -> bool:
	return has_gust and cooldown_left <= 0.0 and not is_dashing() and not slamming


func spend_gust() -> void:
	has_gust = false
	cooldown_left = gust_cooldown


func throw_gust(dir: float) -> Node2D:
	var gust: Node2D = gust_scene.instantiate()
	gust.dir = dir
	gust.position = position
	get_parent().add_child(gust)
	return gust


func land_slam() -> void:
	slamming = false
	if gust_scene:
		for dir: float in [-1.0, 1.0]:
			throw_gust(dir).lifetime = slam_gust_time


func is_slam_hit() -> bool:
	return slamming or slam_grace > 0.0


func is_falling_hit() -> bool:
	return velocity.y > 0.0 or fall_grace > 0.0


# Called when an enemy is stomped. A slam carries on down instead of bouncing.
func bounce() -> void:
	if not is_slam_hit():
		velocity.y = bounce_velocity
	has_gust = true


func die() -> void:
	get_tree().reload_current_scene.call_deferred()
