extends Control

signal continue_pressed

func _ready() -> void:
	$ContinueButton.pressed.connect(func(): continue_pressed.emit())
