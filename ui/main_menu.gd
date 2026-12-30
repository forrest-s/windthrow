extends Control

const TouchControls := preload("res://ui/touch_controls.gd")


func _ready() -> void:
	$Keys.visible = not TouchControls.using_touch
	$Play.pressed.connect(Game.start)
	$Play.grab_focus()
