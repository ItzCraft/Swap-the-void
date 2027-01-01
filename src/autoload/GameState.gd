extends Node

var level := 1
var run_seed := 0
var upgrades = {
	"speed_level" = 1,
	"timer_upgrade" = 1,
	"magnet_level" = 1,
	"swap_cooldown" = 0.25,
	"ignore_ice" = false,
	"map" = false,
	"shield" = true,
	"shield_2" = false,
	"void_shield" = false,
	"dash" = false
}

func new_run() -> void:
	level = 1
	run_seed = randi()
	upgrades = {
		"speed_level" = 1,
		"timer_upgrade" = 1,
		"magnet_level" = 1,
		"ignore_ice" = false,
		"map" = false,
		"shield" = true,
		"shield_2" = false,
		"void_shield" = false,
		"swap_cooldown" = 0.25,
		"dash" = false
	}
