extends Node2D

@export var level_size := Vector2i(1440, 180)
@export var camera_speed := 6.0


func _ready() -> void:
	var cam: Camera2D = $Player/Camera2D
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = level_size.x
	cam.limit_bottom = level_size.y
	cam.position_smoothing_speed = camera_speed
	cam.reset_smoothing()
