extends AnimatableBody2D

@onready var start = $"../Start" as Marker2D
@onready var end  = $"../End" as Marker2D
@onready var sprite = $Sprite2D
@export var speed := 100
@export var vertical := false
@export var one_way := true
@export var wait_time := 0.5
var is_waiting := false
var start_pos: Vector2
var end_pos: Vector2
var target_pos: Vector2

func _ready() -> void:
	if vertical:
		sprite.rotate(PI / 2)

	start_pos = start.global_position
	end_pos = end.global_position
	target_pos = end_pos

func _physics_process(delta: float) -> void:
	if one_way:
		global_position = global_position.move_toward(target_pos, speed * delta)
	else:
		if is_waiting:
			return
			
		global_position = global_position.move_toward(target_pos, speed * delta)

		if global_position.is_equal_approx(target_pos):
			_wait_and_swap()

func _wait_and_swap() -> void:
	is_waiting = true
	if wait_time > 0:
		await get_tree().create_timer(wait_time, false, true).timeout
		
	if target_pos == end_pos:
		target_pos = start_pos
	else:
		target_pos = end_pos

	is_waiting = false
