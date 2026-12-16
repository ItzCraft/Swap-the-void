extends Node

@export var player_scene: PackedScene
@export var hub_scene: PackedScene

@onready var generator: LevelGenerator = $LevelGenerator

var current: Node
var remaining := 0


func _ready() -> void:
	Events.collectible_picked.connect(_on_collectible_picked)
	Events.collect_all.connect(_on_collect_all)
	GameState.new_run()
	start_level()


func start_level() -> void:
	_clear_current()

	var level := generator.generate(GameState.level, GameState.run_seed)
	add_child(level)
	current = level

	remaining = get_tree().get_nodes_in_group("collectible").size()

	var player := player_scene.instantiate()
	level.add_child(player)
	player.global_position = level.spawn_position

	var handler := TileChangeHandle.new()
	level.add_child(handler)  # freed together with the level
	handler.setup(level.layer_nodes, player)


func _on_collectible_picked() -> void:
	remaining -= 1
	print(remaining)
	if remaining <= 0:
		_show_hub.call_deferred()  # deferred because we're inside a physics callback

# DEBUG function to insta collect all collectibles
func _on_collect_all() -> void:
	remaining = 1
	Events.collectible_picked.emit()

func _show_hub() -> void:
	_clear_current()
	var hub := hub_scene.instantiate()
	add_child(hub)
	current = hub
	hub.continue_pressed.connect(_on_continue)


func _on_continue() -> void:
	GameState.level += 1
	start_level()


func _clear_current() -> void:
	if current:
		remove_child(current)
		current.queue_free()
		current = null
