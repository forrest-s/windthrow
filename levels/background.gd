extends Node2D

@export var sky_color := Color("a9bfcf")
@export var clouds_color := Color("b3c3d6")
@export var trees_color := Color(0.5, 0.68, 0.85, 0.4)
@export var hills: Texture2D
@export var hills_color := Color.WHITE
@export var tree_tiles: TileSet
@export var raining := false
@export var snowing := false


func _ready() -> void:
	$SkyLayer/Sky.color = sky_color
	$Clouds.modulate = clouds_color
	$Trees.modulate = trees_color
	if hills:
		$Clouds/Band.texture = hills
		$Clouds/Fill.modulate = hills_color
	if tree_tiles:
		$Trees/Tiles.tile_set = tree_tiles
	$RainLayer.visible = raining or snowing
	$RainLayer/Rain.emitting = raining
	$RainLayer/Snow.emitting = snowing
