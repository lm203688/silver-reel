extends Control
## Title emblem: a brass film reel with unspooling silver film and a few sparks.

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(116, 116)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var pulse := 1.0 + (sin(anim_time * 1.7) * 0.035 if not reduce_motion else 0.0)
	for r in [54.0, 44.0, 33.0]:
		draw_circle(c, r * pulse, Color(0.86, 0.72, 0.44, 0.02 + (54.0 - r) * 0.0015))
	# Brass outer ring and silver inner rim.
	draw_arc(c, 46.0, 0, TAU, 48, Color(0.84, 0.69, 0.40, 0.90), 2.4, true)
	draw_arc(c, 41.0, 0, TAU, 48, Color(0.86, 0.90, 0.96, 0.45), 1.2, true)
	# Reel body.
	draw_circle(c, 37.0, Color(0.20, 0.24, 0.27, 0.95))
	draw_circle(c, 31.0, Color(0.09, 0.11, 0.14, 0.98))
	# Six spokes and cut-out windows.
	for k in range(6):
		var a := float(k) * TAU / 6.0 + (anim_time * 0.06 if not reduce_motion else 0.0)
		var d := Vector2(cos(a), sin(a))
		draw_line(c + d * 8.0, c + d * 33.0, Color(0.84, 0.70, 0.42, 0.92), 3.2, true)
		var hole := c + Vector2(cos(a + 0.52), sin(a + 0.52)) * 23.0
		draw_circle(hole, 5.0, Color(0.44, 0.54, 0.64, 0.82))
		draw_arc(hole, 5.0, 0, TAU, 14, Color(0.86, 0.90, 0.96, 0.55), 1.0, true)
	draw_circle(c, 8.0, Color(0.84, 0.70, 0.42, 0.95))
	draw_circle(c, 3.2, Color(0.12, 0.10, 0.09, 0.95))
	# Unspooling strip of silver film curling out to the lower left.
	var pts := PackedVector2Array()
	for i in range(14):
		var t := float(i) / 13.0
		pts.append(c + Vector2(-34.0 - t * 34.0, 26.0 + t * 16.0 - sin(t * PI) * 12.0))
	draw_polyline(pts, Color(0.84, 0.90, 0.98, 0.78), 5.0, true)
	for i in range(3, 12, 2):
		draw_circle(pts[i], 1.3, Color(0.10, 0.12, 0.15, 0.92))
	# Small frame glint and star sparkle.
	var fr := c + Vector2(30, 22)
	draw_rect(Rect2(fr.x - 4, fr.y - 4, 8, 8), Color(1.0, 0.94, 0.80, 0.75), false, 1.2)
	var sp := c + Vector2(-32, -22)
	var tw := 0.6 + 0.3 * sin(anim_time * 2.4) if not reduce_motion else 0.7
	draw_line(sp + Vector2(-4, 0), sp + Vector2(4, 0), Color(1.0, 0.86, 0.54, tw), 1.4, true)
	draw_line(sp + Vector2(0, -4), sp + Vector2(0, 4), Color(1.0, 0.86, 0.54, tw), 1.4, true)