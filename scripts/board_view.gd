extends Control
## Procedural hidden-object scene: six illustrated picture-house rooms,
## ten concealed objects, and a five-object target tray.

signal scene_tapped(nx: float, ny: float)

const Data = preload("res://scripts/data.gd")
const ReelRules = preload("res://scripts/reel_state.gd")
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")
const FONT_SERIF = preload("res://assets/fonts/DejaVuSerif.ttf")

var state = null
var hint_index := -1
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var flash_index := -1
var flash_time := 0.0
var wrong_nx := -1.0
var wrong_ny := -1.0
var wrong_time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	custom_minimum_size = Vector2(200, 200)


func _process(delta: float) -> void:
	var dirty := false
	if flash_time > 0.0:
		flash_time = maxf(0.0, flash_time - delta)
		if flash_time <= 0.0:
			flash_index = -1
		dirty = true
	if wrong_time > 0.0:
		wrong_time = maxf(0.0, wrong_time - delta)
		dirty = true
	if reduce_motion:
		if dirty:
			queue_redraw()
		return
	anim_time += delta
	queue_redraw()


func scene_rect() -> Rect2:
	return Rect2(0.0, 0.0, size.x, size.y * 0.80)


func tray_rect() -> Rect2:
	return Rect2(0.0, size.y * 0.80, size.x, size.y * 0.20)


func flash_found(index: int) -> void:
	flash_index = index
	flash_time = 0.52


func show_miss(nx: float, ny: float) -> void:
	wrong_nx = nx
	wrong_ny = ny
	wrong_time = 0.34


func _gui_input(event: InputEvent) -> void:
	if state == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var r := scene_rect()
			if r.has_point(mb.position):
				var nx := (mb.position.x - r.position.x) / maxf(r.size.x, 1.0)
				var ny := (mb.position.y - r.position.y) / maxf(r.size.y, 1.0)
				scene_tapped.emit(nx, ny)
				accept_event()


func _draw_round(rect: Rect2, bg: Color, border: Color, bw: float, radius: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(int(round(bw)))
	sb.set_corner_radius_all(int(round(radius)))
	sb.anti_aliasing = true
	draw_style_box(sb, rect)


func _ellipse(center: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0, n: int = 20) -> void:
	var pts := PackedVector2Array()
	for i in range(n):
		var a := TAU * float(i) / float(n)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	draw_colored_polygon(pts, col)


func _vgrad(rect: Rect2, top: Color, bottom: Color, steps: int = 10) -> void:
	for i in range(steps):
		var t := float(i) / float(maxi(steps - 1, 1))
		var c := top.lerp(bottom, t)
		draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y * float(i) / float(steps), rect.size.x, rect.size.y / float(steps) + 1.0), c)


func _rot_rect_poly(center: Vector2, w: float, h: float, angle: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for p in [Vector2(-w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5), Vector2(w * 0.5, h * 0.5), Vector2(-w * 0.5, h * 0.5)]:
		pts.append(center + p.rotated(angle))
	return pts


func _draw() -> void:
	if size.x < 2.0 or size.y < 2.0 or state == null:
		return
	var ch: Dictionary = state.current_chapter()
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	var sr := scene_rect()
	_draw_room(state.chapter_index, sr, tint, accent)
	# Hidden objects.
	for i in range(state.objects.size()):
		var ob: Dictionary = state.objects[i]
		if bool(ob["found"]):
			continue
		var p := Vector2(sr.position.x + float(ob["x"]) * sr.size.x, sr.position.y + float(ob["y"]) * sr.size.y)
		var s := sr.size.x * 0.056 * float(ob["scale"])
		_draw_kind(str(ob["kind"]), p + Vector2(1.2, 1.8), s, float(ob["rot"]), Color(0, 0, 0, 0.35), 1.0)
		_draw_kind(str(ob["kind"]), p, s, float(ob["rot"]), _kind_color(str(ob["kind"])), 0.96)
	# Hint ring.
	if hint_index >= 0 and hint_index < state.objects.size() and not bool(state.objects[hint_index]["found"]):
		var hob: Dictionary = state.objects[hint_index]
		var hp := Vector2(sr.position.x + float(hob["x"]) * sr.size.x, sr.position.y + float(hob["y"]) * sr.size.y)
		var pulse := 0.55 + 0.35 * sin(anim_time * 5.0) if not reduce_motion else 0.8
		var rr := sr.size.x * (0.085 + 0.012 * pulse)
		draw_arc(hp, rr, 0, TAU, 32, Color(1.0, 0.88, 0.46, 0.55 + 0.35 * pulse), 2.4, true)
		draw_circle(hp, rr * 0.86, Color(1.0, 0.86, 0.45, 0.06 + 0.04 * pulse))
	# Found sparkle.
	if flash_index >= 0 and flash_index < state.objects.size() and flash_time > 0.0:
		var fob: Dictionary = state.objects[flash_index]
		var fp := Vector2(sr.position.x + float(fob["x"]) * sr.size.x, sr.position.y + float(fob["y"]) * sr.size.y)
		var a := flash_time / 0.52
		draw_arc(fp, sr.size.x * (0.075 + (1.0 - a) * 0.06), 0, TAU, 28, Color(1.0, 0.88, 0.50, 0.85 * a), 2.6, true)
		for k in range(4):
			var ang := float(k) * PI * 0.5 + 0.4
			var d1 := sr.size.x * 0.035
			var d2 := sr.size.x * (0.07 + (1.0 - a) * 0.05)
			draw_line(fp + Vector2(cos(ang), sin(ang)) * d1, fp + Vector2(cos(ang), sin(ang)) * d2, Color(1.0, 0.92, 0.64, a), 1.6, true)
	# Miss ring.
	if wrong_time > 0.0:
		var wp := Vector2(sr.position.x + wrong_nx * sr.size.x, sr.position.y + wrong_ny * sr.size.y)
		var wa := wrong_time / 0.34
		draw_arc(wp, sr.size.x * 0.06 * (1.3 - wa * 0.5), 0, TAU, 20, Color(1.0, 0.40, 0.34, 0.65 * wa), 2.0, true)
	# Border frame.
	draw_rect(sr, Color(0.72, 0.56, 0.32, 0.85), false, 1.6)
	if high_contrast:
		draw_rect(sr.grow(-1.5), Color(1.0, 0.94, 0.76, 0.9), false, 1.6)
	# Target tray.
	_draw_tray(tray_rect(), accent)


func _draw_tray(tr: Rect2, accent: Color) -> void:
	_draw_round(tr.grow(-1.0), Color(0.045, 0.055, 0.075, 0.98), Color(0.46, 0.40, 0.26, 0.95), 1.2, 6.0)
	var n: int = state.target_kinds.size()
	var gap := 4.0
	var cw := (tr.size.x - gap * float(n + 1)) / float(n)
	for i in range(n):
		var kind := str(state.target_kinds[i])
		var found: bool = state.is_kind_found(kind)
		var x := tr.position.x + gap + float(i) * (cw + gap)
		var cr := Rect2(x, tr.position.y + 5.0, cw, tr.size.y - 10.0)
		var bg := Color(0.080, 0.095, 0.115, 0.96) if not found else Color(0.055, 0.065, 0.075, 0.80)
		var border := Color(0.62, 0.50, 0.28, 0.90) if not found else Color(0.30, 0.43, 0.38, 0.85)
		_draw_round(cr, bg, border, 1.1, 5.0)
		var icon_c := Vector2(cr.position.x + cr.size.x * 0.5, cr.position.y + cr.size.y * 0.37)
		var isz := minf(cr.size.x * 0.20, cr.size.y * 0.28)
		var col := _kind_color(kind)
		if found:
			col = Color(col.r * 0.55 + 0.12, col.g * 0.55 + 0.12, col.b * 0.55 + 0.12, 0.75)
		_draw_kind(kind, icon_c, isz, 0.0, col, 1.0)
		if found:
			var cc := icon_c + Vector2(isz * 0.85, -isz * 0.75)
			draw_circle(cc, isz * 0.52, Color(0.26, 0.58, 0.46, 0.98))
			draw_line(cc + Vector2(-isz * 0.24, 0), cc + Vector2(-isz * 0.04, isz * 0.20), Color(0.96, 0.98, 0.90), 1.6, true)
			draw_line(cc + Vector2(-isz * 0.04, isz * 0.20), cc + Vector2(isz * 0.26, -isz * 0.18), Color(0.96, 0.98, 0.90), 1.6, true)
		var lbl: String = Data.object_label(kind)
		var fs := 7
		if cr.size.x < 74.0:
			fs = 6
		var tw := FONT_BOLD.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var ty := cr.position.y + cr.size.y - 7.0
		var tcol := Color(0.82, 0.78, 0.66, 0.95) if not found else Color(0.48, 0.56, 0.52, 0.80)
		draw_string(FONT_BOLD, Vector2(cr.position.x + cr.size.x * 0.5 - tw * 0.5, ty), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tcol)


func _kind_color(kind: String) -> Color:
	match kind:
		"key", "watch", "bell", "ring": return Color(0.94, 0.76, 0.40)
		"glove", "ticket", "envelope", "feather", "mask": return Color(0.95, 0.90, 0.78)
		"reel", "scissors", "glass": return Color(0.72, 0.86, 0.94)
		"hat": return Color(0.72, 0.26, 0.28)
		"comb": return Color(0.88, 0.62, 0.32)
		"rose": return Color(0.90, 0.34, 0.38)
		"bottle": return Color(0.42, 0.72, 0.64)
	return Color(0.90, 0.82, 0.66)


func _pt(pos: Vector2, x: float, y: float, rot: float, s: float) -> Vector2:
	return pos + Vector2(x, y).rotated(rot) * s


func _draw_kind(kind: String, pos: Vector2, s: float, rot: float, col: Color, alpha: float) -> void:
	var c := Color(col.r, col.g, col.b, alpha)
	var dark := Color(col.r * 0.55, col.g * 0.55, col.b * 0.55, alpha)
	match kind:
		"key":
			var ring := pos + Vector2(-0.34, 0).rotated(rot) * s
			draw_arc(ring, 0.24 * s, 0, TAU, 20, c, 0.14 * s, true)
			draw_line(_pt(pos, -0.12, 0, rot, s), _pt(pos, 0.72, 0, rot, s), c, 0.14 * s, true)
			draw_line(_pt(pos, 0.48, 0, rot, s), _pt(pos, 0.48, 0.24, rot, s), c, 0.12 * s, true)
			draw_line(_pt(pos, 0.68, 0, rot, s), _pt(pos, 0.68, 0.30, rot, s), c, 0.12 * s, true)
		"glove":
			_ellipse(pos + Vector2(0, 0.10).rotated(rot) * s, 0.34 * s, 0.40 * s, c, rot)
			for i in range(4):
				var fx := -0.22 + float(i) * 0.145
				var top := 0.72 + (0.05 if i == 1 or i == 2 else -0.06)
				draw_line(_pt(pos, fx, -0.18, rot, s), _pt(pos, fx, -top, rot, s), c, 0.12 * s, true)
			draw_line(_pt(pos, -0.26, 0.02, rot, s), _pt(pos, -0.54, -0.18, rot, s), c, 0.13 * s, true)
		"reel":
			draw_circle(pos, 0.58 * s, c)
			draw_circle(pos, 0.48 * s, Color(c.r * 0.35, c.g * 0.35, c.b * 0.35, alpha))
			for k in range(6):
				var a := float(k) * TAU / 6.0 + rot
				var d := Vector2(cos(a), sin(a))
				draw_line(pos + d * 0.14 * s, pos + d * 0.46 * s, c, 0.10 * s, true)
				draw_circle(pos + Vector2(cos(a + 0.52), sin(a + 0.52)) * 0.33 * s, 0.095 * s, c)
			draw_circle(pos, 0.12 * s, Color(0.20, 0.22, 0.24, alpha))
		"ticket":
			var pts := _rot_rect_poly(pos, 1.05 * s, 0.62 * s, rot)
			draw_colored_polygon(pts, c)
			pts.append(pts[0])
			draw_polyline(pts, dark, maxf(1.0, 0.06 * s), true)
			draw_line(_pt(pos, -0.08, -0.28, rot, s), _pt(pos, -0.08, 0.28, rot, s), dark, 0.05 * s, true)
			draw_line(_pt(pos, 0.18, -0.13, rot, s), _pt(pos, 0.40, -0.13, rot, s), dark, 0.05 * s, true)
			draw_line(_pt(pos, 0.18, 0.04, rot, s), _pt(pos, 0.36, 0.04, rot, s), dark, 0.05 * s, true)
		"glass":
			draw_colored_polygon(PackedVector2Array([_pt(pos, -0.34, -0.52, rot, s), _pt(pos, 0.34, -0.52, rot, s), _pt(pos, 0.18, -0.02, rot, s), _pt(pos, -0.18, -0.02, rot, s)]), c)
			draw_line(_pt(pos, 0, -0.02, rot, s), _pt(pos, 0, 0.48, rot, s), c, 0.11 * s, true)
			draw_line(_pt(pos, -0.26, 0.50, rot, s), _pt(pos, 0.26, 0.50, rot, s), c, 0.12 * s, true)
			draw_line(_pt(pos, -0.22, -0.37, rot, s), _pt(pos, 0.22, -0.37, rot, s), Color(1, 1, 1, 0.35 * alpha), 0.07 * s, true)
		"hat":
			_ellipse(pos + Vector2(0, 0.26).rotated(rot) * s, 0.62 * s, 0.20 * s, c, rot)
			draw_colored_polygon(PackedVector2Array([_pt(pos, -0.34, 0.22, rot, s), _pt(pos, -0.28, -0.38, rot, s), _pt(pos, 0, -0.52, rot, s), _pt(pos, 0.28, -0.38, rot, s), _pt(pos, 0.34, 0.22, rot, s)]), c)
			draw_line(_pt(pos, -0.33, 0.12, rot, s), _pt(pos, 0.33, 0.12, rot, s), dark, 0.10 * s, true)
		"mask":
			_ellipse(pos, 0.46 * s, 0.58 * s, c, rot)
			_ellipse(_pt(pos, -0.17, -0.06, rot, s), 0.105 * s, 0.065 * s, Color(0.08, 0.08, 0.12, alpha), rot)
			_ellipse(_pt(pos, 0.17, -0.06, rot, s), 0.105 * s, 0.065 * s, Color(0.08, 0.08, 0.12, alpha), rot)
			draw_arc(_pt(pos, 0, 0.22, rot, s), 0.16 * s, 0.15, PI - 0.15, 10, dark, 0.06 * s, true)
		"comb":
			draw_colored_polygon(_rot_rect_poly(_pt(pos, 0, -0.30, rot, s), 1.05 * s, 0.24 * s, rot), c)
			for k in range(7):
				var tx := -0.42 + float(k) * 0.14
				draw_line(_pt(pos, tx, -0.20, rot, s), _pt(pos, tx, 0.46 + (0.08 if k % 2 == 0 else 0.0), rot, s), c, 0.085 * s, true)
		"watch":
			draw_circle(pos, 0.48 * s, c)
			draw_circle(pos, 0.35 * s, Color(0.95, 0.93, 0.84, alpha))
			draw_line(_pt(pos, 0, 0, rot, s), _pt(pos, 0, -0.23, rot, s), dark, 0.06 * s, true)
			draw_line(_pt(pos, 0, 0, rot, s), _pt(pos, 0.16, 0.08, rot, s), dark, 0.06 * s, true)
			draw_colored_polygon(_rot_rect_poly(_pt(pos, 0, -0.58, rot, s), 0.20 * s, 0.16 * s, rot), c)
			draw_circle(pos, 0.06 * s, dark)
		"rose":
			for k in range(5):
				var a := float(k) * TAU / 5.0 + rot
				draw_circle(pos + Vector2(cos(a), sin(a)) * 0.22 * s, 0.20 * s, c)
			draw_circle(pos, 0.19 * s, c.lightened(0.16))
			draw_line(_pt(pos, 0, 0.30, rot, s), _pt(pos, 0.12, 0.72, rot, s), Color(0.28, 0.48, 0.30, alpha), 0.09 * s, true)
			_ellipse(_pt(pos, 0.26, 0.52, rot, s), 0.20 * s, 0.09 * s, Color(0.30, 0.52, 0.32, alpha), rot * 0.4 + 0.5)
		"envelope":
			var rp := _rot_rect_poly(pos, 0.95 * s, 0.64 * s, rot)
			draw_colored_polygon(rp, c)
			rp.append(rp[0])
			draw_polyline(rp, dark, maxf(1.0, 0.06 * s), true)
			draw_polyline(PackedVector2Array([_pt(pos, -0.45, -0.30, rot, s), _pt(pos, 0, 0.04, rot, s), _pt(pos, 0.45, -0.30, rot, s)]), dark, 0.06 * s, true)
			draw_circle(_pt(pos, 0, 0.06, rot, s), 0.09 * s, Color(0.76, 0.26, 0.26, alpha))
		"scissors":
			draw_line(_pt(pos, 0, 0, rot, s), _pt(pos, -0.64, -0.46, rot, s), c, 0.11 * s, true)
			draw_line(_pt(pos, 0, 0, rot, s), _pt(pos, -0.64, 0.46, rot, s), c, 0.11 * s, true)
			draw_arc(_pt(pos, 0.34, -0.28, rot, s), 0.20 * s, 0, TAU, 16, c, 0.09 * s, true)
			draw_arc(_pt(pos, 0.34, 0.28, rot, s), 0.20 * s, 0, TAU, 16, c, 0.09 * s, true)
			draw_circle(pos, 0.09 * s, c)
		"feather":
			_ellipse(_pt(pos, -0.10, 0, rot, s), 0.62 * s, 0.22 * s, c, rot - 0.55)
			draw_line(_pt(pos, 0.48, 0.34, rot, s), _pt(pos, -0.62, -0.30, rot, s), dark, 0.055 * s, true)
			for k in range(4):
				var t := 0.25 + float(k) * 0.15
				draw_line(_pt(pos, lerpf(0.48, -0.2, t), lerpf(0.34, -0.15, t), rot, s), _pt(pos, lerpf(0.40, -0.28, t), lerpf(0.20, -0.34, t), rot, s), dark, 0.04 * s, true)
		"ring":
			draw_arc(pos, 0.38 * s, 0, TAU, 24, c, 0.16 * s, true)
			draw_circle(_pt(pos, 0, -0.44, rot, s), 0.16 * s, Color(0.88, 0.96, 1.0, alpha))
			draw_circle(_pt(pos, -0.04, -0.48, rot, s), 0.06 * s, Color(1, 1, 1, alpha))
		"bell":
			draw_colored_polygon(PackedVector2Array([_pt(pos, -0.46, 0.32, rot, s), _pt(pos, -0.36, -0.16, rot, s), _pt(pos, -0.16, -0.48, rot, s), _pt(pos, 0, -0.56, rot, s), _pt(pos, 0.16, -0.48, rot, s), _pt(pos, 0.36, -0.16, rot, s), _pt(pos, 0.46, 0.32, rot, s)]), c)
			draw_line(_pt(pos, -0.50, 0.34, rot, s), _pt(pos, 0.50, 0.34, rot, s), c, 0.13 * s, true)
			draw_circle(_pt(pos, 0, 0.48, rot, s), 0.11 * s, dark)
			draw_circle(_pt(pos, 0, -0.64, rot, s), 0.09 * s, c)
		"bottle":
			draw_colored_polygon(PackedVector2Array([_pt(pos, -0.18, -0.62, rot, s), _pt(pos, 0.18, -0.62, rot, s), _pt(pos, 0.20, -0.24, rot, s), _pt(pos, 0.38, 0.10, rot, s), _pt(pos, 0.34, 0.56, rot, s), _pt(pos, -0.34, 0.56, rot, s), _pt(pos, -0.38, 0.10, rot, s), _pt(pos, -0.20, -0.24, rot, s)]), c)
			draw_line(_pt(pos, -0.17, -0.62, rot, s), _pt(pos, 0.17, -0.62, rot, s), dark, 0.12 * s, true)
			draw_line(_pt(pos, -0.32, 0.24, rot, s), _pt(pos, 0.32, 0.24, rot, s), Color(1, 1, 1, 0.25 * alpha), 0.07 * s, true)


# ------------------------------------------------------------------ room art

func _draw_room(theme: int, r: Rect2, tint: Color, accent: Color) -> void:
	match theme:
		0: _room_foyer(r, tint, accent)
		1: _room_booth(r, tint, accent)
		2: _room_dressing(r, tint, accent)
		3: _room_balcony(r, tint, accent)
		4: _room_dock(r, tint, accent)
		_: _room_screen(r, tint, accent)


func _room_foyer(r: Rect2, tint: Color, accent: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	_vgrad(Rect2(x, y, w, h * 0.62), Color(tint.r * 0.22 + 0.04, tint.g * 0.18 + 0.03, tint.b * 0.15 + 0.03), Color(tint.r * 0.48 + 0.05, tint.g * 0.34 + 0.04, tint.b * 0.26 + 0.04))
	# Wainscot.
	draw_rect(Rect2(x, y + h * 0.50, w, h * 0.12), Color(0.13, 0.09, 0.07))
	draw_line(Vector2(x, y + h * 0.50), Vector2(x + w, y + h * 0.50), Color(accent.r, accent.g, accent.b, 0.55), 1.4)
	# Checker floor in perspective.
	for row in range(3):
		var fy := y + h * (0.62 + row * 0.126)
		var fh := h * 0.126 + 1.0
		for col in range(8):
			var fw := w / 8.0
			var c := Color(0.12, 0.10, 0.10) if (row + col) % 2 == 0 else Color(0.24, 0.19, 0.16)
			draw_rect(Rect2(x + col * fw, fy, fw + 1.0, fh), c)
	# Red carpet perspective.
	draw_colored_polygon(PackedVector2Array([Vector2(x + w * 0.34, y + h * 0.62), Vector2(x + w * 0.66, y + h * 0.62), Vector2(x + w * 0.82, y + h), Vector2(x + w * 0.18, y + h)]), Color(0.36, 0.08, 0.10))
	draw_line(Vector2(x + w * 0.34, y + h * 0.62), Vector2(x + w * 0.18, y + h), Color(accent.r, accent.g, accent.b, 0.65), 1.4)
	draw_line(Vector2(x + w * 0.66, y + h * 0.62), Vector2(x + w * 0.82, y + h), Color(accent.r, accent.g, accent.b, 0.65), 1.4)
	# Arch doors.
	var dx := x + w * 0.37
	var dw := w * 0.26
	var dy := y + h * 0.15
	var dh := h * 0.47
	draw_circle(Vector2(dx + dw * 0.5, dy + 10), dw * 0.5, Color(0.045, 0.055, 0.075))
	draw_rect(Rect2(dx, dy + 10, dw, dh - 10), Color(0.045, 0.055, 0.075))
	draw_arc(Vector2(dx + dw * 0.5, dy + 10), dw * 0.5 + 2.0, PI, TAU, 24, Color(accent.r, accent.g, accent.b, 0.7), 2.0, true)
	draw_line(Vector2(dx, dy + 10), Vector2(dx, dy + dh), Color(accent.r, accent.g, accent.b, 0.7), 2.0)
	draw_line(Vector2(dx + dw, dy + 10), Vector2(dx + dw, dy + dh), Color(accent.r, accent.g, accent.b, 0.7), 2.0)
	draw_line(Vector2(dx + dw * 0.5, dy + 10), Vector2(dx + dw * 0.5, dy + dh), Color(0.36, 0.28, 0.18, 0.85), 1.6)
	draw_circle(Vector2(dx + dw * 0.42, dy + dh * 0.56), 2.2, Color(0.85, 0.70, 0.38, 0.9))
	draw_circle(Vector2(dx + dw * 0.58, dy + dh * 0.56), 2.2, Color(0.85, 0.70, 0.38, 0.9))
	# Pilasters.
	for side in [0.035, 0.905]:
		draw_rect(Rect2(x + w * side, y + h * 0.10, w * 0.06, h * 0.53), Color(0.26, 0.19, 0.15))
		draw_rect(Rect2(x + w * side - 2.0, y + h * 0.10, w * 0.06 + 4.0, 4.0), Color(accent.r, accent.g, accent.b, 0.55))
		draw_rect(Rect2(x + w * side - 2.0, y + h * 0.61, w * 0.06 + 4.0, 4.0), Color(accent.r, accent.g, accent.b, 0.55))
	# Chandelier.
	var cc := Vector2(x + w * 0.5, y + h * 0.13)
	draw_line(Vector2(cc.x, y), cc, Color(0.55, 0.42, 0.22, 0.9), 1.6)
	_ellipse(cc, w * 0.11, h * 0.045, Color(0.20, 0.14, 0.08), 0.0, 20)
	for k in range(5):
		var bx := cc.x + (float(k) - 2.0) * w * 0.047
		draw_circle(Vector2(bx, cc.y - 3), 8.0, Color(1.0, 0.82, 0.48, 0.07))
		draw_circle(Vector2(bx, cc.y - 3), 2.6, Color(1.0, 0.90, 0.62, 0.96))
	# Framed poster silhouettes on walls.
	for side in [0.16, 0.72]:
		draw_rect(Rect2(x + w * side, y + h * 0.20, w * 0.12, h * 0.20), Color(0.09, 0.075, 0.07), false, 1.4)
		draw_circle(Vector2(x + w * (side + 0.06), y + h * 0.27), 6.0, Color(accent.r, accent.g, accent.b, 0.26))


func _room_booth(r: Rect2, tint: Color, accent: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	_vgrad(Rect2(x, y, w, h), Color(0.045, 0.095, 0.095), Color(0.085, 0.155, 0.145))
	# Wall panel lines.
	for i in range(1, 6):
		draw_line(Vector2(x + w * i / 6.0, y), Vector2(x + w * i / 6.0, y + h * 0.75), Color(0.36, 0.52, 0.48, 0.09), 1.0)
	# Auditorium window on right.
	var wr := Rect2(x + w * 0.58, y + h * 0.08, w * 0.34, h * 0.34)
	draw_rect(wr, Color(0.025, 0.035, 0.055))
	draw_rect(wr, Color(accent.r, accent.g, accent.b, 0.55), false, 2.0)
	for row in range(4):
		for col in range(5):
			draw_arc(Vector2(wr.position.x + wr.size.x * (0.12 + col * 0.19), wr.position.y + wr.size.y * (0.30 + row * 0.18)), 5.0, PI, TAU, 8, Color(0.36, 0.10, 0.12, 0.9), 4.0, true)
	draw_line(Vector2(wr.position.x + wr.size.x * 0.5, wr.position.y), Vector2(wr.position.x + wr.size.x * 0.5, wr.position.y + wr.size.y), Color(0.42, 0.34, 0.20, 0.8), 1.6)
	# Projector on the left.
	var px := x + w * 0.18
	var py := y + h * 0.40
	draw_rect(Rect2(px, py - h * 0.09, w * 0.27, h * 0.23), Color(0.075, 0.085, 0.085))
	draw_rect(Rect2(px, py - h * 0.09, w * 0.27, h * 0.23), Color(0.52, 0.46, 0.32, 0.8), false, 1.8)
	draw_circle(Vector2(px + w * 0.055, py - h * 0.14), w * 0.048, Color(0.62, 0.66, 0.68, 0.95))
	draw_circle(Vector2(px + w * 0.155, py - h * 0.14), w * 0.048, Color(0.62, 0.66, 0.68, 0.95))
	draw_circle(Vector2(px + w * 0.055, py - h * 0.14), w * 0.020, Color(0.06, 0.08, 0.08))
	draw_circle(Vector2(px + w * 0.155, py - h * 0.14), w * 0.020, Color(0.06, 0.08, 0.08))
	# Lens and beam.
	draw_rect(Rect2(px + w * 0.26, py - h * 0.04, w * 0.065, h * 0.085), Color(0.14, 0.14, 0.13))
	draw_colored_polygon(PackedVector2Array([Vector2(px + w * 0.325, py - h * 0.02), Vector2(x + w, y + h * 0.10), Vector2(x + w, y + h * 0.40)]), Color(1.0, 0.92, 0.68, 0.055))
	draw_line(Vector2(px + w * 0.325, py), Vector2(x + w, y + h * 0.25), Color(1.0, 0.92, 0.68, 0.12), 3.0, true)
	# Shelf with cans upper left.
	draw_rect(Rect2(x + w * 0.05, y + h * 0.09, w * 0.38, 3.0), Color(0.48, 0.36, 0.18))
	for k in range(4):
		var cx := x + w * (0.10 + k * 0.085)
		draw_circle(Vector2(cx, y + h * 0.09 - 8), 9.0, Color(0.42, 0.46, 0.46, 0.9))
		draw_circle(Vector2(cx, y + h * 0.09 - 8), 4.0, Color(0.14, 0.18, 0.18))
	# Workbench bottom with film curls.
	draw_rect(Rect2(x, y + h * 0.68, w, h * 0.32), Color(0.07, 0.085, 0.075))
	draw_rect(Rect2(x, y + h * 0.68, w, 3.0), Color(0.48, 0.36, 0.18, 0.85))
	for k in range(3):
		var fy := y + h * (0.76 + k * 0.045)
		draw_arc(Vector2(x + w * 0.5, fy), w * 0.30, 0.2 + k * 0.4, 2.6 + k * 0.3, 22, Color(0.78, 0.72, 0.56, 0.28), 1.5, true)
	# Warm lamp.
	draw_circle(Vector2(x + w * 0.80, y + h * 0.58), 26.0, Color(1.0, 0.82, 0.45, 0.06))
	draw_circle(Vector2(x + w * 0.80, y + h * 0.58), 4.0, Color(1.0, 0.88, 0.58, 0.95))


func _room_dressing(r: Rect2, tint: Color, accent: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	_vgrad(Rect2(x, y, w, h), Color(tint.r * 0.28 + 0.05, tint.g * 0.24 + 0.04, tint.b * 0.30 + 0.05), Color(tint.r * 0.46 + 0.06, tint.g * 0.34 + 0.05, tint.b * 0.42 + 0.06))
	# Wallpaper stripes with small diamonds.
	for i in range(12):
		var sx := x + w * (float(i) + 0.5) / 12.0
		draw_line(Vector2(sx, y), Vector2(sx, y + h * 0.72), Color(0.82, 0.72, 0.88, 0.07), 2.0)
		for k in range(4):
			draw_circle(Vector2(sx, y + h * (0.10 + k * 0.16)), 1.4, Color(accent.r, accent.g, accent.b, 0.20))
	# Vanity mirror.
	var mr := Rect2(x + w * 0.29, y + h * 0.10, w * 0.42, h * 0.36)
	_vgrad(mr, Color(0.24, 0.28, 0.36), Color(0.12, 0.14, 0.20), 6)
	draw_rect(mr, Color(0.64, 0.48, 0.28, 0.95), false, 3.0)
	draw_rect(mr.grow(-4.0), Color(0.86, 0.80, 0.94, 0.18), false, 1.2)
	# Bulbs around mirror.
	var bulbs: Array = []
	for k in range(5):
		bulbs.append(Vector2(mr.position.x + mr.size.x * (0.10 + k * 0.20), mr.position.y - 5.0))
		bulbs.append(Vector2(mr.position.x + mr.size.x * (0.10 + k * 0.20), mr.position.y + mr.size.y + 5.0))
	for k in range(3):
		bulbs.append(Vector2(mr.position.x - 5.0, mr.position.y + mr.size.y * (0.20 + k * 0.30)))
		bulbs.append(Vector2(mr.position.x + mr.size.x + 5.0, mr.position.y + mr.size.y * (0.20 + k * 0.30)))
	for bp in bulbs:
		draw_circle(bp, 8.0, Color(1.0, 0.86, 0.56, 0.07))
		draw_circle(bp, 2.4, Color(1.0, 0.92, 0.70, 0.96))
	# Vanity table.
	draw_rect(Rect2(x + w * 0.24, y + h * 0.48, w * 0.52, h * 0.06), Color(0.18, 0.11, 0.09))
	draw_rect(Rect2(x + w * 0.24, y + h * 0.48, w * 0.52, 2.0), Color(0.72, 0.54, 0.28, 0.9))
	draw_rect(Rect2(x + w * 0.28, y + h * 0.54, w * 0.06, h * 0.20), Color(0.13, 0.08, 0.07))
	draw_rect(Rect2(x + w * 0.66, y + h * 0.54, w * 0.06, h * 0.20), Color(0.13, 0.08, 0.07))
	for k in range(3):
		draw_rect(Rect2(x + w * (0.39 + k * 0.055), y + h * 0.51, 16.0, 10.0), Color(0.65, 0.40, 0.48, 0.75))
	# Wardrobe right.
	draw_rect(Rect2(x + w * 0.80, y + h * 0.14, w * 0.16, h * 0.56), Color(0.11, 0.075, 0.065))
	draw_rect(Rect2(x + w * 0.80, y + h * 0.14, w * 0.16, h * 0.56), Color(0.55, 0.40, 0.22, 0.75), false, 1.6)
	draw_line(Vector2(x + w * 0.88, y + h * 0.15), Vector2(x + w * 0.88, y + h * 0.69), Color(0.48, 0.34, 0.18, 0.8), 1.4)
	draw_circle(Vector2(x + w * 0.86, y + h * 0.43), 2.2, Color(0.86, 0.70, 0.36))
	draw_circle(Vector2(x + w * 0.90, y + h * 0.43), 2.2, Color(0.86, 0.70, 0.36))
	# Folding screen left.
	for k in range(3):
		var px := x + w * (0.04 + k * 0.07)
		var ph := h * (0.50 if k != 1 else 0.54)
		draw_rect(Rect2(px, y + h * 0.70 - ph, w * 0.065, ph), Color(0.28, 0.15, 0.21, 0.98))
		draw_rect(Rect2(px, y + h * 0.70 - ph, w * 0.065, ph), Color(accent.r, accent.g, accent.b, 0.50), false, 1.2)
		for q in range(3):
			draw_circle(Vector2(px + w * 0.0325, y + h * (0.32 + q * 0.11)), 3.0, Color(0.88, 0.72, 0.56, 0.35))
	# Floor line.
	draw_rect(Rect2(x, y + h * 0.72, w, h * 0.28), Color(0.085, 0.065, 0.07))
	draw_line(Vector2(x, y + h * 0.72), Vector2(x + w, y + h * 0.72), Color(accent.r, accent.g, accent.b, 0.35), 1.4)


func _room_balcony(r: Rect2, tint: Color, accent: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	_vgrad(Rect2(x, y, w, h), Color(0.09, 0.035, 0.04), Color(0.20, 0.075, 0.08))
	# Distant silver screen glow.
	var sr := Rect2(x + w * 0.27, y + h * 0.08, w * 0.46, h * 0.30)
	draw_rect(sr, Color(0.56, 0.64, 0.74, 0.24))
	draw_rect(sr, Color(0.76, 0.82, 0.92, 0.35), false, 1.6)
	for r2 in [56.0, 34.0]:
		draw_circle(sr.get_center(), r2, Color(0.76, 0.84, 0.96, 0.03))
	# Curtains.
	for side in [0, 1]:
		var cx := x + w * 0.02 if side == 0 else x + w * 0.86
		for k in range(5):
			draw_rect(Rect2(cx + k * w * 0.026, y, w * 0.024, h * 0.70), Color(0.28 - k * 0.018, 0.055, 0.07, 0.95))
	# Balcony rail.
	var ry := y + h * 0.57
	draw_rect(Rect2(x, ry, w, 5.0), Color(0.52, 0.36, 0.16, 0.95))
	for k in range(15):
		var bx := x + w * (float(k) + 0.5) / 15.0
		draw_line(Vector2(bx, ry + 3.0), Vector2(bx, ry + h * 0.12), Color(0.42, 0.29, 0.14, 0.85), 2.0)
	# Velvet seat backs along Row H.
	for k in range(6):
		var sx := x + w * (0.06 + k * 0.158)
		var sw := w * 0.135
		_ellipse(Vector2(sx + sw * 0.5, ry - h * 0.015), sw * 0.5, h * 0.075, Color(0.36, 0.085, 0.10), 0.0, 18)
		draw_rect(Rect2(sx, ry - h * 0.018, sw, h * 0.045), Color(0.30, 0.065, 0.08))
		draw_line(Vector2(sx + 2, ry - h * 0.005), Vector2(sx + sw - 2, ry - h * 0.005), Color(accent.r, accent.g, accent.b, 0.30), 1.0)
	# Floor below.
	draw_rect(Rect2(x, y + h * 0.72, w, h * 0.28), Color(0.055, 0.03, 0.035))
	# Small wall sconces.
	for side in [0.19, 0.81]:
		var lp := Vector2(x + w * side, y + h * 0.16)
		draw_circle(lp, 18.0, Color(1.0, 0.78, 0.42, 0.06))
		draw_circle(lp, 3.4, Color(1.0, 0.86, 0.56, 0.95))
		draw_line(lp + Vector2(0, 3), lp + Vector2(0, 12), Color(0.55, 0.40, 0.20, 0.9), 2.0)


func _room_dock(r: Rect2, tint: Color, accent: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	_vgrad(Rect2(x, y, w, h), Color(0.10, 0.11, 0.075), Color(0.17, 0.16, 0.11))
	# Stacked painted flats.
	var flats := [
		[0.16, 0.32, 0.24, 0.48, -0.06, Color(0.22, 0.29, 0.36)],
		[0.33, 0.27, 0.26, 0.50, 0.04, Color(0.31, 0.25, 0.20)],
		[0.51, 0.31, 0.22, 0.46, -0.03, Color(0.23, 0.30, 0.23)],
		[0.68, 0.30, 0.25, 0.51, 0.05, Color(0.34, 0.24, 0.27)],
		[0.84, 0.38, 0.22, 0.42, -0.04, Color(0.25, 0.27, 0.32)],
	]
	for f in flats:
		var c := Vector2(x + w * float(f[0]), y + h * float(f[1]))
		var fw := w * float(f[2])
		var fh := h * float(f[3])
		var ang := float(f[4])
		var poly := _rot_rect_poly(c, fw, fh, ang)
		draw_colored_polygon(poly, f[5])
		poly.append(poly[0])
		draw_polyline(poly, Color(0.62, 0.54, 0.34, 0.45), 1.4, true)
		draw_line(c + Vector2(-fw * 0.4, -fh * 0.4).rotated(ang), c + Vector2(fw * 0.4, fh * 0.4).rotated(ang), Color(0.10, 0.10, 0.08, 0.45), 3.0, true)
		draw_circle(c + Vector2(0, -fh * 0.14).rotated(ang), minf(fw, fh) * 0.16, Color(0.92, 0.86, 0.68, 0.18))
	# Floorboards.
	draw_rect(Rect2(x, y + h * 0.70, w, h * 0.30), Color(0.105, 0.085, 0.06))
	for k in range(4):
		draw_line(Vector2(x, y + h * (0.73 + k * 0.075)), Vector2(x + w, y + h * (0.73 + k * 0.075)), Color(0.35, 0.28, 0.18, 0.45), 1.2)
	# Work lamp and cone.
	var lp := Vector2(x + w * 0.5, y + h * 0.07)
	draw_line(Vector2(lp.x, y), lp, Color(0.35, 0.28, 0.18), 1.4)
	draw_circle(lp, 20.0, Color(1.0, 0.82, 0.48, 0.08))
	draw_colored_polygon(PackedVector2Array([lp + Vector2(-8, 2), lp + Vector2(8, 2), lp + Vector2(7, 10), lp + Vector2(-7, 10)]), Color(0.72, 0.56, 0.30))
	draw_colored_polygon(PackedVector2Array([lp + Vector2(-6, 8), lp + Vector2(6, 8), Vector2(x + w * 0.64, y + h * 0.74), Vector2(x + w * 0.36, y + h * 0.74)]), Color(1.0, 0.88, 0.58, 0.045))
	# Trunk bottom right.
	draw_rect(Rect2(x + w * 0.68, y + h * 0.66, w * 0.27, h * 0.20), Color(0.24, 0.15, 0.09))
	draw_rect(Rect2(x + w * 0.68, y + h * 0.66, w * 0.27, h * 0.20), Color(0.68, 0.50, 0.26, 0.7), false, 1.6)
	draw_rect(Rect2(x + w * 0.70, y + h * 0.64, w * 0.23, h * 0.05), Color(0.30, 0.19, 0.11))
	draw_rect(Rect2(x + w * 0.80, y + h * 0.72, w * 0.03, h * 0.05), Color(0.86, 0.68, 0.34, 0.9))
	# Rope coil bottom left.
	for k in range(3):
		draw_arc(Vector2(x + w * 0.15, y + h * 0.82), 18.0 - k * 3.0, 0, TAU, 20, Color(0.58, 0.46, 0.28, 0.55), 2.0, true)


func _room_screen(r: Rect2, tint: Color, accent: Color) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	_vgrad(Rect2(x, y, w, h), Color(0.045, 0.055, 0.12), Color(0.09, 0.10, 0.21))
	# Stage curtains.
	for side in [0, 1]:
		var cx := x + w * 0.015 if side == 0 else x + w * 0.845
		for k in range(6):
			draw_rect(Rect2(cx + k * w * 0.023, y, w * 0.022, h * 0.74), Color(0.23 - k * 0.015, 0.055, 0.10, 0.96))
	# Silver screen with cut windows of light.
	var sr := Rect2(x + w * 0.13, y + h * 0.09, w * 0.74, h * 0.50)
	_vgrad(sr, Color(0.70, 0.78, 0.90), Color(0.38, 0.47, 0.64), 8)
	draw_rect(sr, Color(0.90, 0.86, 0.72, 0.55), false, 4.0)
	for k in range(9):
		var wx := sr.position.x + sr.size.x * (0.12 + (k % 3) * 0.31)
		var wy := sr.position.y + sr.size.y * (0.18 + (k / 3) * 0.30)
		draw_rect(Rect2(wx, wy, sr.size.x * 0.065, sr.size.y * 0.17), Color(1.0, 0.95, 0.76, 0.78))
		draw_circle(Vector2(wx + sr.size.x * 0.0325, wy + sr.size.y * 0.085), 16.0, Color(1.0, 0.92, 0.66, 0.12))
	# Projector beam.
	draw_colored_polygon(PackedVector2Array([Vector2(x + w * 0.02, y + h * 0.04), Vector2(x + w * 0.09, y + h * 0.03), Vector2(x + w * 0.86, y + h * 0.56), Vector2(x + w * 0.13, y + h * 0.62)]), Color(1.0, 0.96, 0.80, 0.055))
	# Stage floor.
	draw_rect(Rect2(x, y + h * 0.72, w, h * 0.28), Color(0.085, 0.065, 0.06))
	for k in range(4):
		draw_line(Vector2(x, y + h * (0.76 + k * 0.07)), Vector2(x + w, y + h * (0.76 + k * 0.07)), Color(0.46, 0.32, 0.20, 0.38), 1.2)
	# Footlights.
	for k in range(7):
		var fx := x + w * (0.10 + k * 0.133)
		draw_circle(Vector2(fx, y + h * 0.70), 9.0, Color(1.0, 0.84, 0.50, 0.06))
		draw_circle(Vector2(fx, y + h * 0.70), 2.4, Color(1.0, 0.90, 0.64, 0.95))
	# Prompt chair silhouette.
	draw_rect(Rect2(x + w * 0.77, y + h * 0.67, 5.0, h * 0.10), Color(0.05, 0.05, 0.07, 0.9))
	draw_rect(Rect2(x + w * 0.73, y + h * 0.65, w * 0.10, 4.0), Color(0.05, 0.05, 0.07, 0.9))
	draw_line(Vector2(x + w * 0.78, y + h * 0.77), Vector2(x + w * 0.76, y + h * 0.82), Color(0.05, 0.05, 0.07, 0.9), 3.0)
	draw_line(Vector2(x + w * 0.81, y + h * 0.77), Vector2(x + w * 0.83, y + h * 0.82), Color(0.05, 0.05, 0.07, 0.9), 3.0)