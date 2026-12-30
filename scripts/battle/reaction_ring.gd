class_name ReactionRing
extends Node2D
## The circle that closes in on a target. When it meets the inner ring, the hit lands.

const INNER := 26.0
const OUTER := 95.0

var time_left := 1.0
var duration := 1.0
var pressed := false
var good := false


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var color := Color("f4ecdc")
	if pressed:
		color = Color("5fd38d") if good else Color("ff5a5f")
	elif time_left <= FightData.RULES["dodge_window"]:
		color = Color("ffd166")
	elif time_left <= FightData.RULES["block_window"]:
		color = Color("5aa9e6")
	draw_arc(Vector2.ZERO, INNER, 0, TAU, 40, Color("171022"), 6.0)
	draw_arc(Vector2.ZERO, INNER, 0, TAU, 40, color, 3.0)
	if not pressed:
		var radius := INNER + (OUTER - INNER) * clampf(time_left / duration, 0.0, 1.0)
		draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color("171022"), 5.0)
		draw_arc(Vector2.ZERO, radius, 0, TAU, 48, color, 2.5)
