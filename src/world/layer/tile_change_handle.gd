class_name TileChangeHandle
extends Node

var layers: Array[Node2D] = []
var player: Node
var current_layer := 0


func setup(new_layers: Array[Node2D], new_player: Node) -> void:
	layers = new_layers
	player = new_player
	current_layer = 0
	player.layer_change.connect(_layer_change)
	update_layers()


func _layer_change(direction: int) -> void:
	var target := current_layer + direction
	if can_change(target):
		current_layer = target
		update_layers()


func can_change(layer: int) -> bool:
	
	return layer >= 0 and layer < layers.size()


func update_layers() -> void:
	for i in layers.size():
		_set_layer_active(layers[i], i == current_layer)


func _set_layer_active(layer: Node2D, active: bool) -> void:
	layer.visible = active
	for shape in layer.find_children("*", "CollisionShape2D", true, false):
		shape.set_deferred("disabled", not active)
	for poly in layer.find_children("*", "CollisionPolygon2D", true, false):
		poly.set_deferred("disabled", not active)
	for map in layer.find_children("*", "TileMapLayer", true, false):
		map.set_deferred("enabled", active)
