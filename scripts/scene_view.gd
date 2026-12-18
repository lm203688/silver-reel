extends Control
## Procedural story stage: an art-deco picture-house vignette with paper-cut portraits.

const Data = preload("res://scripts/data.gd")

var left_id := "evelyn"
var right_id := "victor"
var active_speaker := ""
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func set_cast(left: String, right: String, speaker: String = "") -> void:
	left_id = left
	right_id = right
	active_speaker = speaker
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 2.0 or h < 2.0:
		return
	var ch: Dictionary = Data.chapter(chapter_index)
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	draw_rect(Rect2(0, 0, w, h), Color(0.035, 0.045, 0.065, 0.98))
	_room(w, h, tint, accent)
	# Vignette bands.
	draw_rect(Rect2(0, 0, w, h * 0.13), Color(0.012, 0.018, 0.03, 0.48))
	draw_rect(Rect2(0, h * 0.66, w, h * 0.34), Color(0.018, 0.026, 0.04, 0.38))
	# Portraits.
	var s := clampf(h / 138.0, 0.82, 1.12)
	if left_id == right_id:
		_draw_portrait(Vector2(w * 0.24, h * 0.38), s, left_id, active_speaker == left_id, accent)
	else:
		var lc := Vector2(w * 0.20, h * 0.38)
		var rc := Vector2(w * 0.80, h * 0.38)
		if active_speaker == left_id:
			_spot(lc, s, Color(accent.r, accent.g, accent.b, 0.12))
		elif active_speaker == right_id:
			_spot(rc, s, Color(accent.r, accent.g, accent.b, 0.12))
		_draw_portrait(lc, s, left_id, active_speaker == left_id, accent)
		_draw_portrait(rc, s, right_id, active_speaker == right_id, accent)
		if active_speaker == left_id:
			draw_rect(Rect2(w * 0.60, 0, w * 0.40, h * 0.78), Color(0.018, 0.026, 0.042, 0.36))
		elif active_speaker == right_id:
			draw_rect(Rect2(0, 0, w * 0.40, h * 0.78), Color(0.018, 0.026, 0.042, 0.36))
	# Frame lines.
	draw_line(Vector2(0, h - 1.0), Vector2(w, h - 1.0), Color(accent.r, accent.g, accent.b, 0.55), 1.0)
	draw_line(Vector2(0, 0), Vector2(w, 0), Color(accent.r, accent.g, accent.b, 0.40), 1.0)
	if high_contrast:
		draw_rect(Rect2(0, 0, w, h), Color(0.92, 0.85, 0.65, 0.75), false, 1.5)


func _room(w: float, h: float, tint: Color, accent: Color) -> void:
	var wall_top := h * 0.06
	var wall_bot := h * 0.74
	for i in range(10):
		var t := float(i) / 9.0
		var c := Color(tint.r * 0.13 + 0.025, tint.g * 0.11 + 0.022, tint.b * 0.10 + 0.030).lerp(
			Color(tint.r * 0.30 + 0.035, tint.g * 0.24 + 0.030, tint.b * 0.20 + 0.038), t)
		draw_rect(Rect2(0, lerpf(wall_top, wall_bot, t), w, (wall_bot - wall_top) / 9.0 + 1.0), c)
	# Art-deco sunburst rays behind the centre screen.
	var hub := Vector2(w * 0.5, h * 0.36)
	for i in range(11):
		var ang := PI + float(i) / 10.0 * PI
		var d := Vector2(cos(ang), sin(ang))
		draw_line(hub + d * 44.0, hub + d * 95.0, Color(accent.r, accent.g, accent.b, 0.10), 1.4)
	# Silver screen in the centre.
	var sx := w * 0.31
	var sy := h * 0.15
	var sw := w * 0.38
	var sh := h * 0.34
	for i in range(7):
		var t2 := float(i) / 6.0
		var c2 := Color(0.10, 0.13, 0.19).lerp(Color(0.27, 0.33, 0.44), t2)
		draw_rect(Rect2(sx, sy + sh * t2, sw, sh / 6.0 + 1.0), c2)
	draw_rect(Rect2(sx, sy, sw, sh), Color(0.72, 0.58, 0.34, 0.90), false, 2.0)
	draw_rect(Rect2(sx + 4, sy + 4, sw - 8, sh - 8), Color(0.86, 0.82, 0.72, 0.16), false, 1.0)
	# Tiny frame cuts of light on the screen.
	for k in range(6):
		var fx := sx + sw * (0.14 + k * 0.125)
		draw_rect(Rect2(fx, sy + sh * 0.34, sw * 0.065, sh * 0.32), Color(1.0, 0.93, 0.74, 0.35 + 0.05 * sin(anim_time * 1.4 + k)))
	# Projector beam drifting from the upper left.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.08, h * 0.10), Vector2(w * 0.13, h * 0.08),
		Vector2(sx + sw * 0.86, sy + sh * 0.86), Vector2(sx + sw * 0.58, sy + sh * 0.92),
	]), Color(1.0, 0.94, 0.76, 0.045))
	# Heavy velvet curtains at both sides.
	for side in [0, 1]:
		var cx := -w * 0.01 if side == 0 else w * 0.83
		for k in range(7):
			var ccol := Color(0.22 - k * 0.014, 0.06, 0.085, 0.96)
			draw_rect(Rect2(cx + k * w * 0.026, wall_top, w * 0.028, h * 0.62), ccol)
		# Swag at the top.
		var tie := Vector2(cx + w * 0.09, wall_top + 7)
		draw_line(Vector2(cx, wall_top), tie, Color(0.68, 0.50, 0.26, 0.85), 2.0)
		draw_line(Vector2(cx + w * 0.18, wall_top), tie, Color(0.68, 0.50, 0.26, 0.85), 2.0)
		draw_circle(tie, 3.0, Color(0.82, 0.66, 0.34, 0.92))
	# Proscenium arch top.
	draw_rect(Rect2(0, wall_top, w, 3.0), Color(0.58, 0.44, 0.22, 0.82))
	# Hanging deco lamp.
	var lamp_c := Vector2(w * 0.50, h * 0.12)
	draw_line(Vector2(w * 0.50, 0), lamp_c, Color(0.34, 0.26, 0.14), 1.8)
	draw_circle(lamp_c, 26.0, Color(accent.r, accent.g, accent.b, 0.055))
	draw_colored_polygon(PackedVector2Array([
		lamp_c + Vector2(-11, 2), lamp_c + Vector2(11, 2), lamp_c + Vector2(5, -9), lamp_c + Vector2(-5, -9),
	]), Color(0.80, 0.62, 0.34, 0.95))
	draw_circle(lamp_c + Vector2(0, 3), 3.4, Color(1.0, 0.89, 0.64, 0.96))
	# Audition seats silhouette in the lower band.
	draw_rect(Rect2(0, wall_bot, w, h * 0.26), Color(0.032, 0.040, 0.052, 0.98))
	draw_rect(Rect2(0, wall_bot, w, 2.0), Color(0.44, 0.33, 0.18, 0.8))
	for k in range(7):
		var ax := w * (0.06 + k * 0.142)
		_ellipse(Vector2(ax, wall_bot + h * 0.065), w * 0.052, h * 0.038, Color(0.17, 0.055, 0.070, 0.95))
		draw_rect(Rect2(ax - w * 0.045, wall_bot + h * 0.060, w * 0.09, h * 0.045), Color(0.14, 0.045, 0.058, 0.95))
	# Gold aisle line and a small strip of film curling across the foreground.
	draw_line(Vector2(w * 0.34, h * 0.92), Vector2(w * 0.66, h * 0.92), Color(0.64, 0.50, 0.26, 0.78), 5.0)
	for k in range(9):
		var fx2 := w * (0.36 + k * 0.033)
		draw_rect(Rect2(fx2, h * 0.915, w * 0.018, h * 0.012), Color(0.07, 0.08, 0.10, 0.95))


func _spot(center: Vector2, s: float, col: Color) -> void:
	draw_circle(center + Vector2(0, 10 * s), 44.0 * s, col)


func _ellipse(center: Vector2, rx: float, ry: float, col: Color, n: int = 22) -> void:
	var pts := PackedVector2Array()
	for i in range(n):
		var a := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _draw_portrait(center: Vector2, s: float, character_id: String, active: bool, accent: Color) -> void:
	if not Data.CHARACTERS.has(character_id):
		return
	var ch: Dictionary = Data.CHARACTERS[character_id]
	var coat: Color = ch["coat"]
	var skin: Color = ch["skin"]
	var hair: Color = ch["hair"]
	var rim := accent if active else Color(0.40, 0.46, 0.44, 0.45)
	# Shoulders / coat.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-30, 48) * s, center + Vector2(-24, 26) * s,
		center + Vector2(-11, 17) * s, center + Vector2(11, 17) * s,
		center + Vector2(24, 26) * s, center + Vector2(30, 48) * s,
	]), coat)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-11, 18) * s, center + Vector2(0, 30) * s,
		center + Vector2(11, 18) * s, center + Vector2(5, 16) * s,
		center + Vector2(-5, 16) * s,
	]), coat.lightened(0.16))
	draw_rect(Rect2(center.x - 6.0 * s, center.y + 9.0 * s, 12.0 * s, 12.0 * s), skin.darkened(0.12))
	_ellipse(center + Vector2(0, -4.0 * s), 15.5 * s, 19.0 * s, skin)
	if character_id == "evelyn":
		# Wavy bob and a small gold usherette's cap.
		_ellipse(center + Vector2(0, -14.0 * s), 17.5 * s, 12.0 * s, hair)
		draw_line(center + Vector2(-15, -6) * s, center + Vector2(-12, 12) * s, hair, 6.0 * s, true)
		draw_line(center + Vector2(15, -6) * s, center + Vector2(12, 12) * s, hair, 6.0 * s, true)
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-12, -24) * s, center + Vector2(0, -31) * s,
			center + Vector2(12, -24) * s, center + Vector2(0, -20) * s,
		]), Color(0.74, 0.56, 0.26))
		draw_circle(center + Vector2(0, -25) * s, 2.0 * s, Color(1.0, 0.88, 0.58))
	elif character_id == "victor":
		# Grey hair, flat cap and neat moustache.
		_ellipse(center + Vector2(0, -14.0 * s), 17.0 * s, 11.0 * s, hair)
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-19, -20) * s, center + Vector2(0, -32) * s,
			center + Vector2(19, -20) * s, center + Vector2(0, -18) * s,
		]), Color(0.16, 0.26, 0.27))
		draw_rect(Rect2(center.x - 22.0 * s, center.y - 21.0 * s, 44.0 * s, 3.4 * s), Color(0.10, 0.18, 0.19))
		draw_line(center + Vector2(-7, 10) * s, center + Vector2(-2, 8) * s, hair.darkened(0.1), 2.0 * s, true)
		draw_line(center + Vector2(7, 10) * s, center + Vector2(2, 8) * s, hair.darkened(0.1), 2.0 * s, true)
	elif character_id == "vivienne":
		# Silver-blonde waved bob, beauty mark and a pearl-drop earring.
		_ellipse(center + Vector2(0, -14.0 * s), 18.0 * s, 12.0 * s, hair)
		draw_line(center + Vector2(-16, -7) * s, center + Vector2(-13, 10) * s, hair, 6.0 * s, true)
		draw_line(center + Vector2(16, -7) * s, center + Vector2(13, 10) * s, hair, 6.0 * s, true)
		draw_circle(center + Vector2(-16, 11) * s, 2.2 * s, Color(0.96, 0.98, 1.0))
		draw_circle(center + Vector2(-6.8, 1.2) * s, 0.9 * s, Color(0.24, 0.16, 0.15))
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-8, 18) * s, center + Vector2(0, 24) * s,
			center + Vector2(8, 18) * s, center + Vector2(4, 30) * s,
			center + Vector2(-4, 30) * s,
		]), Color(0.78, 0.86, 0.98, 0.9))
	else:
		# Preston: slicked dark hair, red pocket square, thin moustache.
		_ellipse(center + Vector2(0, -15.0 * s), 16.5 * s, 11.0 * s, hair)
		draw_line(center + Vector2(-12, -8) * s, center + Vector2(-15, 3) * s, hair, 5.5 * s, true)
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(11, 20) * s, center + Vector2(20, 23) * s,
			center + Vector2(19, 29) * s, center + Vector2(11, 26) * s,
		]), Color(0.82, 0.22, 0.24))
		draw_line(center + Vector2(-6, 10) * s, center + Vector2(-1, 9) * s, hair, 1.6 * s, true)
		draw_line(center + Vector2(6, 10) * s, center + Vector2(1, 9) * s, hair, 1.6 * s, true)
	# Face marks: eyes, brows, nose line, mouth.
	draw_circle(center + Vector2(-5.5, -3.0) * s, 1.5 * s, Color(0.14, 0.11, 0.10))
	draw_circle(center + Vector2(5.5, -3.0) * s, 1.5 * s, Color(0.14, 0.11, 0.10))
	draw_line(center + Vector2(-8.0, -7.0) * s, center + Vector2(-3.5, -7.6) * s, hair.darkened(0.15), 1.2 * s, true)
	draw_line(center + Vector2(8.0, -7.0) * s, center + Vector2(3.5, -7.6) * s, hair.darkened(0.15), 1.2 * s, true)
	draw_line(center + Vector2(0, -1.5) * s, center + Vector2(-1.2, 4.5) * s, skin.darkened(0.28), 1.1 * s, true)
	if character_id == "vivienne":
		draw_line(center + Vector2(-4.5, 8.8) * s, center + Vector2(0, 10.2) * s, Color(0.66, 0.22, 0.24), 1.5 * s, true)
		draw_line(center + Vector2(0, 10.2) * s, center + Vector2(4.5, 8.8) * s, Color(0.66, 0.22, 0.24), 1.5 * s, true)
	else:
		draw_line(center + Vector2(-4.0, 9.0) * s, center + Vector2(4.0, 9.0) * s, Color(0.36, 0.19, 0.17), 1.4 * s, true)
	# Active accent rim.
	draw_arc(center + Vector2(0, 2.0 * s), 38.0 * s, PI * 1.08, PI * 1.92, 18, Color(rim.r, rim.g, rim.b, 0.85 if active else 0.35), 2.0 if active else 1.2, true)
	if high_contrast:
		draw_arc(center + Vector2(0, 2.0 * s), 39.0 * s, 0, TAU, 28, Color(0.96, 0.90, 0.70, 0.8), 1.2, true)