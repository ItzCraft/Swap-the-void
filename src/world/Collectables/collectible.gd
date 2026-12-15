class_name Collectible
extends Area2D

@export var collect_name := "Collectible"
@export var destroy_upon_collect := true

func _ready() -> void:
	add_to_group("collectible")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		Events.collectible_picked.emit()
		if destroy_upon_collect: queue_free()
