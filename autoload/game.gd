extends Node

var levels := [
	"res://levels/level_1.tscn",
	"res://levels/level_2.tscn",
	"res://levels/level_3.tscn",
	"res://levels/level_4.tscn",
	"res://levels/level_5.tscn",
]


func start() -> void:
	get_tree().change_scene_to_file(levels[0])


# Works from whichever level is open, so levels can be run on their own in the editor.
func next_level() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var next := levels.find(scene.scene_file_path) + 1
	if next < levels.size():
		get_tree().change_scene_to_file(levels[next])
	else:
		get_tree().change_scene_to_file("res://ui/end.tscn")


func restart_level() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
