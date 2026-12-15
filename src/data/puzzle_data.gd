class_name PuzzleData
extends Resource

@export var layers: Array[PackedScene] = []
@export_range(1,10) var difficulty: int = 1
@export var min_level := 1
@export var weight := 2.0
