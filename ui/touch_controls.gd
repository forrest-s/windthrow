extends CanvasLayer

# Static, so the choice survives the level reloading.
static var using_touch := DisplayServer.is_touchscreen_available()

@onready var rotate_message: Control = $RotateMessage


func _ready() -> void:
	set_using_touch(using_touch)
	get_window().size_changed.connect(update_rotate_message)
	update_rotate_message()


# Laptops can have both, so follow whichever the player used last.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		set_using_touch(true)
	elif event is InputEventKey and event.pressed:
		set_using_touch(false)


func set_using_touch(value: bool) -> void:
	using_touch = value
	visible = value
	get_tree().set_group("key_hints", "visible", not value)


func update_rotate_message() -> void:
	var window_size := get_window().size
	rotate_message.visible = window_size.y > window_size.x
