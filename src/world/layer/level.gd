class_name Level
extends Node2D

var spawn_position := Vector2.ZERO
var layer_nodes: Array[Node2D] = []

func setup_layers(count: int) -> void:
	var root := Node2D.new()
	root.name = "Layers"
	add_child(root)
	for i in count:
		var layer := Node2D.new()
		layer.name = "Layer%d" % (i + 1)
		root.add_child(layer)
		layer_nodes.append(layer)
