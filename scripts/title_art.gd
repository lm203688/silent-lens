extends Control

# Original title-page artwork: a geometric camera iris over a warm gallery wall.

var high_contrast: bool = false
var _t: float = 0.0
var animate: bool = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	if not animate or not is_visible_in_tree():
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 4.0 or h < 4.0:
		return
	var ivory: Color = Color("#111827") if high_contrast else Color("#f5efe4")
	var ink: Color = Color("#f8fafc") if high_contrast else Color("#232329")
	var cobalt: Color = Color("#facc15") if high_contrast else Color("#2e5eaa")
	var ochre: Color = Color("#fb923c") if high_contrast else Color("#d9a441")
	var brick: Color = Color("#ef4444") if high_contrast else Color("#c8553d")
	draw_rect(Rect2(0, 0, w, h), ivory)
	# Warm sun wash top right.
	draw_circle(Vector2(w * 0.86, h * 0.14), w * 0.36, Color(ochre, 0.16))
	# Cobalt vertical marker and thin grid (kept narrower than the title margin on iPad).
	var strip_w: float = minf(w * 0.055, 18.0)
	draw_rect(Rect2(0, 0, strip_w, h), cobalt)
	draw_rect(Rect2(strip_w, 0, 2, h), Color(ink, 0.18))
	for i in range(5):
		var y := h * (0.13 + i * 0.18)
		draw_line(Vector2(w * 0.09, y), Vector2(w * 0.94, y), Color(ink, 0.065), 1.0)
	# Large camera iris, offset right; stays clear of title copy on the left.
	var c := Vector2(w * 0.78, h * 0.44)
	var r := w * 0.22
	draw_circle(c, r * 1.20, Color(ink, 0.06))
	draw_arc(c, r * 1.18, 0, TAU, 64, Color(ink, 0.22), 1.4)
	# Focus ticks around the barrel.
	for i in range(24):
		var ang := TAU * float(i) / 24.0 + _t * 0.03
		var outer := r * (1.27 if i % 3 == 0 else 1.23)
		var pa := c + Vector2(cos(ang), sin(ang)) * r * 1.16
		var pb := c + Vector2(cos(ang), sin(ang)) * outer
		draw_line(pa, pb, Color(ink, 0.42), 1.5)
	# Eight iris blades.
	var blade_cols := [cobalt, ochre, brick, Color("#1f6f78")]
	for i in range(8):
		var a0 := TAU * float(i) / 8.0 + _t * 0.025
		var a1 := a0 + 0.52
		var p0 := c + Vector2(cos(a0), sin(a0)) * r * 0.42
		var p1 := c + Vector2(cos(a0), sin(a0)) * r
		var p2 := c + Vector2(cos(a1), sin(a1)) * r * 0.92
		draw_colored_polygon(PackedVector2Array([p0, p1, p2]), Color(blade_cols[i % blade_cols.size()], 0.88))
		draw_line(p0, p1, ivory, 2.0, true)
		draw_line(p1, p2, ivory, 2.0, true)
	# Aperture opening.
	draw_circle(c, r * 0.34, Color("#111827") if not high_contrast else Color("#000000"))
	draw_circle(c, r * 0.23, Color("#f5efe4") if not high_contrast else Color("#facc15"))
	draw_circle(c, r * 0.14, Color("#2e5eaa") if not high_contrast else Color("#000000"))
	draw_circle(c + Vector2(r * 0.08, -r * 0.08), r * 0.035, Color("#fff7e6"))
	# Viewfinder brackets around the iris.
	var fr := Rect2(c - Vector2(r * 1.42, r * 1.28), Vector2(r * 2.84, r * 2.56))
	var line_col: Color = ochre if not high_contrast else Color("#f8fafc")
	_draw_bracket(fr.position, Vector2(1, 0), Vector2(0, 1), 30.0, line_col)
	_draw_bracket(Vector2(fr.end.x, fr.position.y), Vector2(-1, 0), Vector2(0, 1), 30.0, line_col)
	_draw_bracket(fr.end, Vector2(-1, 0), Vector2(0, -1), 30.0, line_col)
	_draw_bracket(Vector2(fr.position.x, fr.end.y), Vector2(1, 0), Vector2(0, -1), 30.0, line_col)
	# Contact-sheet strip near the bottom.
	var sy := h * 0.88
	var sw := w * 0.15
	for i in range(4):
		var sx := w * 0.12 + i * (sw + w * 0.035)
		draw_rect(Rect2(sx, sy, sw, sw * 0.72), Color("#fffdf7") if not high_contrast else Color("#e5e7eb"))
		draw_rect(Rect2(sx + 4, sy + 4, sw - 8, sw * 0.72 - 8), Color(blade_cols[i % 4], 0.82))
		draw_circle(Vector2(sx + sw * 0.5, sy + sw * 0.30), sw * 0.15, Color(ivory, 0.72))
	draw_line(Vector2(w * 0.12, sy - 8), Vector2(w * 0.88, sy - 8), Color(ink, 0.22), 1.0)


func _draw_bracket(corner: Vector2, dx: Vector2, dy: Vector2, length: float, color: Color) -> void:
	draw_line(corner, corner + dx * length, color, 4.0, true)
	draw_line(corner, corner + dy * length, color, 4.0, true)