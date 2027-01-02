class_name PuzzleData
extends Resource

enum BIOME_TYPE {
	DEFAULT,
	ICE,
	VOID
}

@export var layers: Array[PackedScene] = []
@export_range(1,10) var difficulty: int = 1
@export var min_level := 1
@export var weight := 2.0
@export var biome: BIOME_TYPE = BIOME_TYPE.DEFAULT
