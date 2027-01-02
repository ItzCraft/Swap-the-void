class_name Player
extends CharacterBody2D

signal layer_change(id: int)

@onready var sprite := $AnimatedSprite2D

@export var DEBUG: bool = true

var speed: float = 1000
var health := 100:
	set(value):
		health = clampi(value, 0, 100)
	get:
		return health

var dash_speed_multiplier: float = 2.0
var dash_duration: float = 0.1
var dash_timer: float = 0.0
var dash_direction: Vector2 = Vector2.ZERO

func _ready() -> void:
	pass
	
func _physics_process(delta: float) -> void:
	calcalate_velocity(delta)
	
func _process(delta: float) -> void:
	change_layer()
	
	if Input.is_action_just_pressed("g"):
		Events.collect_all.emit(GameState.level)
		
	if health <= 0:
		Events.death.emit()
	
func calcalate_velocity(delta: float):
	var direction: Vector2 = Vector2(Input.get_axis("a", "d"), Input.get_axis("w", "s")).normalized()
	if Input.is_action_just_pressed("shift") and direction != Vector2.ZERO and dash_timer <= 0:
		dash_timer = dash_duration
		dash_direction = direction
		#sprite.play("dash")
	if dash_timer > 0:
		dash_timer -= delta
		velocity = dash_direction * speed * dash_speed_multiplier * get_tile_speed()
	else:
		velocity = direction * speed * get_tile_speed() * Math.round_place(0.71*log(GameState.upgrades["speed_level"]+1), 3)
		get_animation(direction, sprite)
	move_and_slide()

func get_animation(direction: Vector2, sprite: AnimatedSprite2D) -> void:
		match direction:
			Vector2.ZERO:
				sprite.play("idle")
			Vector2.UP:
				pass
				#sprite.play('up')
			Vector2.DOWN:
				pass
				#sprite.play("down")
			Vector2.RIGHT:
				pass
				#sprite.flip_h = false
				#sprite.play('right')
			Vector2.LEFT:
				pass
				#sprite.flip_h = true
				#sprite.play('right')
	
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
