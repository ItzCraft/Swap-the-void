class_name Player
extends CharacterBody2D

@onready var sprite := $AnimatedSprite2D

signal layer_change(id: int)

var speed: float = 1000
var DEBUG: bool = true

func _ready() -> void:
	pass
	
func _physics_process(delta: float) -> void:
	calcalate_velocity()
	
func _process(delta: float) -> void:
	change_layer()
	if Input.is_action_just_pressed("g"):
		Events.collect_all.emit(GameState.level)
	
	
	
func calcalate_velocity():
	var direction: Vector2 = Vector2(Input.get_axis("a", "d"), Input.get_axis("w", "s")).normalized()
	velocity = direction * speed * get_tile_speed() * Math.round_place(0.71*log(GameState.upgrades["speed_level"]+1), 3)
	get_animation(direction, sprite)
	move_and_slide()

func get_animation(direction: Vector2, sprite: AnimatedSprite2D) -> void:
		match direction:
			Vector2.ZERO:
				sprite.play("idle")
			Vector2.UP:
				pass # play upward animation
			Vector2.DOWN:
				pass # play downward animation
			Vector2.RIGHT:
				pass # play right animation
			Vector2.LEFT:
				pass # play left animation
	
func change_layer():
	if Input.is_action_just_pressed("e"):
		print("changed to next layer")
		layer_change.emit(1)
	if Input.is_action_just_pressed("q"):
		print("changed to previous layer")
		layer_change.emit(-1)
	
func get_tile_speed() -> float:
	var layers := get_tree().get_nodes_in_group("tile_map_1")
	for layer: TileMapLayer in layers:
		if not layer.is_visible_in_tree():
			continue
		var cell := layer.local_to_map(layer.to_local(global_position))
		var data: TileData = layer.get_cell_tile_data(cell)
		if data:
			var tile_speed = data.get_custom_data("icek")
			if tile_speed != null and tile_speed > 0.0:
				return tile_speed
	return 1.0
