class_name TileChangeHandle
extends Node

var layers: Array[Node2D] = []
var player: CharacterBody2D
var current_layer := 0
var switching := false


func setup(new_layers: Array[Node2D], new_player: CharacterBody2D) -> void:
	layers = new_layers
	player = new_player
	current_layer = 0
	player.layer_change.connect(_layer_change)
	_update_collision()
	_update_visuals()


func _layer_change(direction: int) -> void:
	if switching:
		return
	var target := current_layer + direction
	if not can_change(target):
		return

	# try to switch layer
	switching = true
	var previous := current_layer
	current_layer = target
	player.set_physics_process(false)  # keep the player still during the check

	_update_collision()
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame

	var pos_before := player.global_position
	if _player_stuck():
		current_layer = previous
		_update_collision()
		await get_tree().physics_frame # Wait until it finishes because we don't player to unfreeze when overlaps
		await get_tree().physics_frame
		print("Switch blocked: player would be inside a wall")
	else:
		_update_visuals() # If player not stuck, update visual state of layer change

	player.set_physics_process(true)
	await get_tree().physics_frame
	print("player moved by ", player.global_position - pos_before, " after switch") # debug for currently unknown bug
	switching = false


func can_change(layer: int) -> bool:
	return layer >= 0 and layer < layers.size()

func _player_stuck() -> bool:
	var shape_node: CollisionShape2D = null
	for child in player.get_children():
		if child is CollisionShape2D: # find player's hitbox
			shape_node = child
			break
	if shape_node == null or shape_node.shape == null:
		push_warning("Player has no direct CollisionShape2D child")
		return false

	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = shape_node.shape
	params.transform = shape_node.global_transform 
	params.margin = 0.1
	params.collision_mask = player.collision_mask
	params.exclude = [player.get_rid()] # make copy of player's hitbox and exclude player

	var hits := player.get_world_2d().direct_space_state.intersect_shape(params, 8) # check for a collision with a solid body.
	for h in hits:
		print("Blocked by: ", h["collider"].get_path())
	return not hits.is_empty()

func _update_collision() -> void:
	for i in layers.size():
		var active := i == current_layer
		for shape in layers[i].find_children("*", "CollisionShape2D", true, false):
			shape.set_deferred("disabled", not active)
		for poly in layers[i].find_children("*", "CollisionPolygon2D", true, false):
			poly.set_deferred("disabled", not active)
		for map in layers[i].find_children("*", "TileMapLayer", true, false):
			map.set_deferred("enabled", active)


func _update_visuals() -> void:
	for i in layers.size():
		layers[i].visible = (i == current_layer)
