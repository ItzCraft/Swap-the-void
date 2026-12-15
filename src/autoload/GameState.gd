extends Node

var level := 1
var run_seed := 0
var upgrades = {
	"speed_level" = 1,
	"magnet_level" = 1,
	"ignore_ice" = false,
	"map" = false,
	"swap_cooldown" = 0.25
}

func new_run() -> void:
	level = 1
	run_seed = randi()
	upgrades = {
		"speed_level" = 3,
		"magnet_level" = 1,
		"ignore_ice" = false,
		"map" = false,
		"swap_cooldown" = 0.25
	}
