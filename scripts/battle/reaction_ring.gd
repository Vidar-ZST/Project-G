class_name ReactionRing
extends Node2D
## The circle that closes in on a target. Press dodge while it is inside the
## band. A thin band means the attack is hard to dodge.

const INNER := 24.0
const OUTER := 95.0

var time_left := 1.0
var duration := 1.0
var window := 0.1
var pressed := false
var good := false
## Shows the key to press, until the player has dodged once.
var show_key := false


func _process(_delta: float) -> void:
	queue_redraw()


func _radius(time: float) -> float:
	return INNER + (OUTER - INNER) * clampf(time / duration, 0.0, 1.0)


func _draw() -> void:
	var ink := Color("171022")
	var edge := _radius(window)
	var middle := (INNER + edge) / 2.0
	var band := maxf(3.0, edge - INNER)
	var color := Color("ffd166")
	if pressed:
		color = Color("5fd38d") if good else Color("ff5a5f")
	draw_arc(Vector2.ZERO, middle, 0, TAU, 48, Color(ink, 0.8), band + 4.0)
	draw_arc(Vector2.ZERO, middle, 0, TAU, 48, Color(color, 0.75), band)
	# After a press the circle stays where it was, so a miss shows how far off it was.
	draw_arc(Vector2.ZERO, _radius(time_left), 0, TAU, 48, ink, 5.0)
	draw_arc(Vector2.ZERO, _radius(time_left), 0, TAU, 48, color if pressed else Color("f4ecdc"), 2.5)
	if show_key and not pressed:
		var font := ThemeDB.fallback_font
		draw_rect(Rect2(-30, -126, 60, 22), Color("f4ecdc"))
		draw_string(font, Vector2(-30, -110), "SPACE", HORIZONTAL_ALIGNMENT_CENTER, 60, 14, ink)
