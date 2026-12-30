extends Control


func _ready() -> void:
	$PlayAgain.pressed.connect(Game.start)
	# Wait a moment so a last tap of Space doesn't restart the game.
	await get_tree().create_timer(0.6).timeout
	$PlayAgain.grab_focus()
