extends CanvasLayer


func _ready() -> void:
	$Resume.pressed.connect(toggle)
	$Restart.pressed.connect(Game.restart_level)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()


func toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		$Resume.grab_focus()
