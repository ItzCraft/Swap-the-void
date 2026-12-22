class_name LevelGenerator
extends Node

@export var puzzle_pool: Array[PuzzleData] = []

var rng := RandomNumberGenerator.new()
const MAX_SHARED_CELLS := 4

func generate(level: int, run_seed: int) -> Level:
	rng.seed = hash([run_seed, level])

	var layer_count := 2  # change back to "2 if level < 4 else 3" once done with testing
	var result := Level.new()
	result.setup_layers(layer_count)

	var cursor := Vector2.ZERO # world position of next puzzle's Entry (Marker2D)
	var used: Array[PuzzleData] = [] # Array of puzzles that have been used in current Level generation process
	var placed_cells := {}

	for i in _puzzle_count(level): # each iteration for amount of puzzles
		var placed := false # if true, then puzzle have been used already.
		var excluded: Array[PuzzleData] = used.duplicate() # Duplicate of used puzzles that overlap each other

		for attempt in 5: # Try 5 times to add a new puzzle, if there are no free puzzles left - break the loop.
			var data := _pick_puzzle(level, layer_count, excluded)
			if data == null:
				break

			var instances: Array[Node2D] = []
			for scene in data.layers:
				instances.append(scene.instantiate() as Node2D) # Instantiate puzzle's layers but don't add it to the root tree yet.

			var entry_pos := _marker_pos(instances[0], "Entry") #Entry node pos at Layer1
			var exits := _get_exits(instances[0])
			var exit_pos := Vector2.ZERO
			if not exits.is_empty():
				exit_pos = exits[rng.randi_range(0, exits.size() - 1)].position
			
			var offset := (cursor - entry_pos).snapped(_tile_size(instances[0])) # Moves layer by (cursor-entry_pos) to make puzzle's Entry match position of previous puzzles Exit
		
			var cells := _puzzle_cells(instances, offset)
			var shared := 0
			for key in cells:
				if placed_cells.has(key):
					shared += 1

			if shared > MAX_SHARED_CELLS:
				for inst in instances:
					inst.free() # exclude puzzles that overlap other puzzles for current instance
				excluded.append(data)
				continue

			for j in instances.size():
				instances[j].position = offset
				result.layer_nodes[j].add_child(instances[j]) # add puzzle to the root tree. 

			if i == 0:
				result.spawn_position = offset + entry_pos # Make player spawn at Layer1's Entry position.
			cursor = offset + exit_pos # Move it to Exit pos
			placed_cells.merge(cells)
			used.append(data)
			placed = true
			break

		if not placed:
			push_warning("Level %d: could only place %d of %d puzzles" % [level, i, _puzzle_count(level)])
			break

	return result


# Finds tile size of current TileMapLayer
func _tile_size(layer_root: Node2D) -> Vector2:
	for map in layer_root.find_children("*", "TileMapLayer", true, false):
		if map.tile_set != null:
			return Vector2(map.tile_set.tile_size)
	return Vector2(16, 16)
	
func _get_exits(layer_root: Node2D) -> Array[Marker2D]:
	var exits: Array[Marker2D] = []
	for child in layer_root.get_children():
		if child is Marker2D and child.name.begins_with("Exit"):
			exits.append(child)
	return exits

# Goes throught every single painted tile on TileMapLayer
func _puzzle_cells(instances: Array[Node2D], offset: Vector2) -> Dictionary:
	var cells := {}
	for inst in instances:
		for map in inst.find_children("*", "TileMapLayer", true, false):
			if map.tile_set == null:
				continue
			var ts := Vector2(map.tile_set.tile_size)
			for c in map.get_used_cells():
				var world: Vector2 = offset + map.position + (Vector2(c) + Vector2(0.5, 0.5)) * ts
				cells[Vector2i((world / ts).floor())] = true
	return cells

# Find amount of puzzles that can appear on current level
func _puzzle_count(level: int) -> int:
	return clampi(1 + int(level / 3.0), 1, 99)  # level 1-2: one puzzle, 3-5: two, ...


# Return a position of given node name, and current layer root path. Please do not use with non-Marker2D nodes.
func _marker_pos(layer_root: Node2D, marker_name: String) -> Vector2:
	var marker := layer_root.get_node_or_null(marker_name) as Marker2D
	return marker.position if marker else Vector2.ZERO


func _puzzle_rect(instances: Array[Node2D], offset: Vector2) -> Rect2:
	var rect := Rect2()
	var first := true
	for inst in instances:
		for map in inst.find_children("*", "TileMapLayer", true, false):
			if map.tile_set == null:
				continue
			var used: Rect2i = map.get_used_rect()
			if used.size == Vector2i.ZERO:
				continue
			var tile_size := Vector2(map.tile_set.tile_size)
			var r := Rect2(
				map.position + Vector2(used.position) * tile_size,
				Vector2(used.size) * tile_size)
			r.position += offset
			rect = r if first else rect.merge(r)
			first = false
	return rect

func _pick_puzzle(level: int, layer_count: int, used: Array[PuzzleData]) -> PuzzleData:
	var max_difficulty := 1.0 + level * 0.5

	var candidates: Array[PuzzleData] = []
	print("--- picking | level ", level, " | layers ", layer_count, " | max difficulty ", max_difficulty, " | pool size ", puzzle_pool.size())
	for p in puzzle_pool:
		print(p.resource_path, " | layers=", p.layers.size(), " | min_level=", p.min_level, " | difficulty=", p.difficulty, " | weight=", p.weight)
		if p.layers.size() == layer_count and level >= p.min_level and p.difficulty <= max_difficulty:
			candidates.append(p) # choose puzzles only that match requirements of layer count, min level and difficulty.

	# avoid repeating a puzzle inside one level when possible
	var fresh: Array[PuzzleData] = []
	for p in candidates:
		if not used.has(p):
			fresh.append(p) # prefer only new puzzles when possible
	if not fresh.is_empty():
		candidates = fresh
	if candidates.is_empty():
		return null # if no puzzles found, return null.

	# prefer puzzles with more "weight".
	var total := 0.0
	for p in candidates:
		total += p.weight
	var roll := rng.randf() * total
	for p in candidates:
		roll -= p.weight
		if roll <= 0.0:
			return p
	return candidates.back()
