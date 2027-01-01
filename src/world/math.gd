class_name Math
extends Node

static func round_place(num: float, places: float = 3) -> float:
	return (round(num*pow(10,places))/pow(10,places))
