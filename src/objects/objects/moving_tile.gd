extends AnimatableBody2D

@onready var game = owner.get_node("/root/Layer_AD11")
@onready var start = $"../Start" as Marker2D
@onready var end  = $"../End" as Marker2D
@export var speed := 100
@export var one_way := true
@export var wait_time := 0.5
var is_waiting := false
var start_pos: Vector2
var end_pos: Vector2
var target_pos: Vector2
var player: CharacterBody2D
var previous_position: Vector2

func _ready() -> void:
	start_pos = start.global_position
	end_pos = end.global_position
	target_pos = end_pos

func _physics_process(delta: float) -> void:
	if player:
		var movement = global_position - previous_position
		player.global_position += movement
	previous_position = global_position
	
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

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("player"):
		player = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
