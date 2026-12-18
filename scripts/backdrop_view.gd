extends Control
## Full-screen atmospheric backdrop: a vintage projector beam cutting through
## a dark picture house, drifting dust motes and faint film-strip perforations.

var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var tint := Color(0.50, 0.34, 0.30)
var glow := Color(0.96, 0.78, 0.48)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	# Deep theatre-night gradient.
	for i in range(24):
		var t := float(i) / 23.0
		var c := Color(0.018, 0.024, 0.038).lerp(Color(tint.r * 0.24, tint.g * 0.18, tint.b * 0.20), t * 0.82)
		draw_rect(Rect2(0, h * t, w, h / 24.0 + 1.0), c)
	# Projector beam from the upper left.
	var origin := Vector2(w * 0.06, h * 0.10)
	draw_colored_polygon(PackedVector2Array([
		origin + Vector2(-4, -3), origin + Vector2(6, 3),
		Vector2(w * 0.98, h * 0.68), Vector2(w * 0.72, h * 0.86),
	]), Color(glow.r, glow.g, glow.b, 0.048))
	draw_colored_polygon(PackedVector2Array([
		origin + Vector2(0, 0), origin + Vector2(3, 2),
		Vector2(w * 0.98, h * 0.74), Vector2(w * 0.84, h * 0.84),
	]), Color(1.0, 0.94, 0.78, 0.028))
	draw_circle(origin, 4.0, Color(1.0, 0.92, 0.72, 0.85))
	draw_circle(origin, 26.0, Color(glow.r, glow.g, glow.b, 0.05))
	# Film strip with perforations running diagonally down the side.
	for i in range(9):
		var sx := w * 0.90 + sin(float(i) * 0.6) * 8.0
		var sy := h * 0.08 + float(i) * h * 0.10
		draw_rect(Rect2(sx, sy, w * 0.052, h * 0.085), Color(0.06, 0.075, 0.10, 0.70))
		draw_rect(Rect2(sx, sy, w * 0.052, h * 0.085), Color(glow.r, glow.g, glow.b, 0.18), false, 1.0)
		for k in range(2):
			draw_rect(Rect2(sx + 4, sy + 5 + k * (h * 0.05), 2.5, 4.0), Color(1.0, 0.94, 0.78, 0.26))
			draw_rect(Rect2(sx + w * 0.052 - 6, sy + 5 + k * (h * 0.05), 2.5, 4.0), Color(1.0, 0.94, 0.78, 0.26))
	# Velvet curtain folds at the edges.
	for side in [0, 1]:
		for k in range(4):
			var cx := (k * w * 0.018) if side == 0 else (w - (k + 1) * w * 0.018)
			draw_rect(Rect2(cx, 0, w * 0.018 + 1.0, h), Color(0.10, 0.03, 0.05, 0.42 - k * 0.07))
	# Drifting dust motes inside the beam.
	for i in range(52):
		var speed_x := 7.0 + (i % 5) * 3.0
		var speed_y := 4.0 + (i % 7) * 2.4
		var dx := fmod(i * 83.0 + anim_time * speed_x, w * 0.92) + w * 0.04 if not reduce_motion else fmod(i * 83.0, w * 0.92) + w * 0.04
		var dy := fmod(i * 59.0 + anim_time * speed_y, h * 0.88) + h * 0.04 if not reduce_motion else fmod(i * 59.0, h * 0.88) + h * 0.04
		var tw := 0.22 + 0.16 * sin(anim_time * 1.3 + i) if not reduce_motion else 0.30
		draw_circle(Vector2(dx, dy), 0.9 + (i % 3) * 0.45, Color(1.0, 0.92, 0.72, tw * 0.42))
	# Faint art-deco sunburst rays behind the title area.
	var hub := Vector2(w * 0.5, h * 0.36)
	for i in range(13):
		var ang := PI + float(i) / 12.0 * PI
		var d := Vector2(cos(ang), sin(ang))
		draw_line(hub + d * 110.0, hub + d * minf(w, h) * 0.62, Color(glow.r, glow.g, glow.b, 0.03), 1.2)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.03, 0.05, 0.16))