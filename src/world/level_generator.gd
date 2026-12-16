class_name LevelGenerator
extends Node

@export var puzzle_pool: Array[PuzzleData] = []

var rng := RandomNumberGenerator.new()


func generate(level: int, run_seed: int) -> Level:
	rng.seed = hash([run_seed, level])  # same seed + level = same level

	var layer_count := 2
	var result := Level.new()
	result.setup_layers(layer_count)

	var cursor := Vector2.ZERO
	var used: Array[PuzzleData] = []

	for i in _puzzle_count(level):
		var data := _pick_puzzle(level, layer_count, used)
		if data == null:
			push_error("No puzzle available for level %d" % level)
			break
		used.append(data)

		# create every layer of this puzzle first, so we can read the markers
		var instances: Array[Node2D] = []
		for scene in data.layers:
			instances.append(scene.instantiate() as Node2D)

		var entry_pos := _marker_pos(instances[0], "Entry")
		var exit_pos := _marker_pos(instances[0], "Exit")
		var offset := cursor - entry_pos

		for j in instances.size():
			instances[j].position = offset
			result.layer_nodes[j].add_child(instances[j])

		if i == 0:
			result.spawn_position = cursor
		cursor = offset + exit_pos

	return result


func _puzzle_count(level: int) -> int:
	return clampi(1 + int(level / 3.0), 1, 5)  # level 1-2: one puzzle, 3-5: two, ...


func _marker_pos(layer_root: Node2D, marker_name: String) -> Vector2:
	var marker := layer_root.get_node_or_null(marker_name) as Marker2D
	return marker.position if marker else Vector2.ZERO


func _pick_puzzle(level: int, layer_count: int, used: Array[PuzzleData]) -> PuzzleData:
	var max_difficulty := 1.0 + level * 0.5

	var candidates: Array[PuzzleData] = []
	print("--- picking | level ", level, " | layers ", layer_count, " | max difficulty ", max_difficulty, " | pool size ", puzzle_pool.size())
	for p in puzzle_pool:
		print(p.resource_path, " | layers=", p.layers.size(), " | min_level=", p.min_level, " | difficulty=", p.difficulty, " | weight=", p.weight)
		if p.layers.size() == layer_count and level >= p.min_level and p.difficulty <= max_difficulty:
			candidates.append(p)

	# avoid repeating a puzzle inside one level when possible
	var fresh: Array[PuzzleData] = []
	for p in candidates:
		if not used.has(p):
			fresh.append(p)
	if not fresh.is_empty():
		candidates = fresh
	if candidates.is_empty():
		return null

	var total := 0.0
	for p in candidates:
		total += p.weight
	var roll := rng.randf() * total
	for p in candidates:
		roll -= p.weight
		if roll <= 0.0:
			return p
	return candidates.back()
