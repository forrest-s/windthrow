extends CharacterBody2D

const READY_COLOR := Color(0.75, 0.95, 1.0)
const SPENT_COLOR := Color(0.4, 0.45, 0.55)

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

@onready var placeholder: ColorRect = $Placeholder


func _process(_delta: float) -> void:
	placeholder.color = READY_COLOR if has_gust else SPENT_COLOR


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
