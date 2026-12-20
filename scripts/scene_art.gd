extends Control

# Procedural "live view" scene and viewfinder overlay. Every frame is original vector art.

signal frame_changed

const Data = preload("res://scripts/data.gd")
const FONT_BOLD = preload("res://assets/fonts/Lato-Bold.ttf")
const FONT_REG = preload("res://assets/fonts/Lato-Regular.ttf")

const PALETTES := [
	{"sky": Color("#f6d9a6"), "sky2": Color("#ecbc76"), "far": Color("#cf8e59"), "mid": Color("#a9563c"), "wall": Color("#f3e6cd"), "floor": Color("#c9915a"), "accent": Color("#2e5eaa"), "ink": Color("#2b2622"), "light": Color("#fff4d8")},
	{"sky": Color("#dbe8e3"), "sky2": Color("#f4d6b2"), "far": Color("#86a49a"), "mid": Color("#b85c38"), "wall": Color("#f7ebd8"), "floor": Color("#b98155"), "accent": Color("#2e5eaa"), "ink": Color("#252728"), "light": Color("#fffaf0")},
	{"sky": Color("#f4d8b0"), "sky2": Color("#e8ad70"), "far": Color("#c47b53"), "mid": Color("#9c4b39"), "wall": Color("#f8e8cf"), "floor": Color("#b76a40"), "accent": Color("#2e5eaa"), "ink": Color("#2c2522"), "light": Color("#fff6df")},
	{"sky": Color("#314a69"), "sky2": Color("#e8a46d"), "far": Color("#4a6580"), "mid": Color("#7b4c4f"), "wall": Color("#eadbc3"), "floor": Color("#574c55"), "accent": Color("#d9a441"), "ink": Color("#1c2430"), "light": Color("#ffe8bd")},
	{"sky": Color("#c3e2dd"), "sky2": Color("#f3d49e"), "far": Color("#659493"), "mid": Color("#a85b3e"), "wall": Color("#f0e1c8"), "floor": Color("#6f8e8d"), "accent": Color("#c8553d"), "ink": Color("#203133"), "light": Color("#fff8e6")},
	{"sky": Color("#f3eee6"), "sky2": Color("#e4d6c2"), "far": Color("#bcb3a6"), "mid": Color("#4f4e58"), "wall": Color("#fbf8f2"), "floor": Color("#d7ccbb"), "accent": Color("#c8a04a"), "ink": Color("#232329"), "light": Color("#ffffff")},
]
const HC_PALETTE := {"sky": Color("#0f172a"), "sky2": Color("#1e293b"), "far": Color("#334155"), "mid": Color("#111111"), "wall": Color("#f8fafc"), "floor": Color("#cbd5e1"), "accent": Color("#facc15"), "ink": Color("#000000"), "light": Color("#ffffff")}
const SKINS := [Color("#8d5a3b"), Color("#c58f66"), Color("#e0b08a")]

var state
var high_contrast: bool = false
var reduce_motion: bool = false
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _pulse: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	set_process(true)


func bind_state(s) -> void:
	state = s
	queue_redraw()


func set_visual_options(hc: bool, rm: bool) -> void:
	high_contrast = hc
	reduce_motion = rm
	queue_redraw()


func _process(delta: float) -> void:
	if reduce_motion or not is_visible_in_tree():
		return
	_pulse += delta
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if state == null or state.phase != "framing":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_drag_offset = state.frame_center - _norm(event.position)
		else:
			_dragging = false
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		state.set_frame_center(_norm(event.position) + _drag_offset)
		frame_changed.emit()
		queue_redraw()
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_dragging = true
			_drag_offset = state.frame_center - _norm(event.position)
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_dragging = false
		accept_event()
	elif event is InputEventScreenDrag and _dragging and event.index == _touch_index:
		state.set_frame_center(_norm(event.position) + _drag_offset)
		frame_changed.emit()
		queue_redraw()
		accept_event()


func _norm(p: Vector2) -> Vector2:
	if size.x <= 0.0 or size.y <= 0.0:
		return Vector2(0.5, 0.5)
	return Vector2(p.x / size.x, p.y / size.y)


func _pt(x: float, y: float) -> Vector2:
	return Vector2(x * size.x, y * size.y)


func _r(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(x * size.x, y * size.y, w * size.x, h * size.y)


func _poly(points: Array, color: Color) -> void:
	var arr := PackedVector2Array()
	for p in points:
		arr.append(p)
	draw_colored_polygon(arr, color)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 4.0 or h <= 4.0:
		return
	if state == null or state.assignment.is_empty():
		draw_rect(Rect2(0, 0, w, h), Color("#e9e2d5"))
		return
	var a: Dictionary = state.assignment
	var ch := int(a["chapter"])
	var kind := str(a["kind"])
	var p: Dictionary = HC_PALETTE if high_contrast else PALETTES[ch]
	draw_rect(Rect2(0, 0, w, h), p["sky"])
	# Soft sky bands (kept flat and readable, not a photo filter).
	for i in range(4):
		var y0 := float(i) * 0.14 * h
		draw_rect(Rect2(0, y0, w, 0.14 * h + 1.0), Color(p["sky"]).lerp(Color(p["sky2"]), float(i) / 3.0))
	match kind:
		"rooftop": _draw_rooftop(w, h, p, ch)
		"cafe": _draw_cafe(w, h, p)
		"doorway": _draw_doorway(w, h, p)
		"market": _draw_market(w, h, p)
		"courtyard": _draw_courtyard(w, h, p)
		"balcony": _draw_balcony(w, h, p)
		"studio": _draw_studio(w, h, p)
		"bridge": _draw_bridge(w, h, p)
		_: _draw_rooftop(w, h, p, ch)
	_draw_candidates(w, h, a, p)
	_draw_viewfinder(w, h, a, p)
	_draw_live_hud(w, h, a, p)


func _draw_rooftop(w: float, h: float, p: Dictionary, ch: int) -> void:
	var sun := _pt(0.76, 0.16)
	draw_circle(sun, w * 0.095, Color(p["light"]))
	draw_circle(sun, w * 0.068, Color("#ffe1a0") if not high_contrast else Color("#fde047"))
	# distant domes and towers
	_poly([_pt(0.0, 0.48), _pt(0.12, 0.40), _pt(0.22, 0.46), _pt(0.34, 0.34), _pt(0.41, 0.46), _pt(0.55, 0.38), _pt(0.67, 0.45), _pt(0.80, 0.32), _pt(0.92, 0.43), _pt(1.0, 0.38), _pt(1.0, 0.58), _pt(0.0, 0.58)], p["far"])
	draw_circle(_pt(0.54, 0.39), w * 0.075, p["far"])
	draw_circle(_pt(0.82, 0.34), w * 0.06, p["far"])
	# roof house
	draw_rect(_r(0.0, 0.53, 1.0, 0.47), p["wall"])
	draw_rect(_r(0.0, 0.53, 1.0, 0.035), p["mid"])
	# cobalt door
	draw_rect(_r(0.08, 0.64, 0.18, 0.32), p["accent"])
	draw_arc(_pt(0.17, 0.64), w * 0.09, PI, TAU, 20, p["accent"], 2.0)
	draw_circle(_pt(0.22, 0.80), w * 0.012, p["light"])
	# laundry line and leaning cloth
	var line_a := _pt(0.34, 0.25)
	var line_b := _pt(0.86, 0.30)
	draw_line(line_a, line_b, p["ink"], 1.6, true)
	var cloths := [0.24, 0.13, 0.18]
	for i in range(3):
		var t := 0.20 + float(i) * 0.26
		var lp := line_a.lerp(line_b, t)
		var cw: float = w * float(cloths[i])
		var c: Color = [Color(p["accent"]), Color("#c8553d"), Color("#d9a441")][i]
		_poly([lp, lp + Vector2(cw, h * 0.09), lp + Vector2(cw * 0.88, h * 0.19), lp + Vector2(0.0, h * 0.10)], c)
	# water tank
	draw_rect(_r(0.76, 0.44, 0.13, 0.12), p["mid"])
	draw_rect(_r(0.785, 0.40, 0.10, 0.045), p["ink"])
	_poly([_pt(0.76, 0.44), _pt(0.825, 0.38), _pt(0.89, 0.44)], p["ink"])
	# parapet and floor band
	draw_rect(_r(0.0, 0.74, 1.0, 0.035), p["floor"])
	draw_line(_pt(0.0, 0.78), _pt(1.0, 0.78), p["ink"], 1.2)
	# a leaning line prop for chapter I assignment 3
	if int(state.assignment_index) == 2:
		draw_line(_pt(0.58, 0.93), _pt(0.72, 0.44), p["ink"], 2.0, true)


func _draw_cafe(w: float, h: float, p: Dictionary) -> void:
	draw_rect(_r(0.0, 0.20, 1.0, 0.52), p["wall"])
	# striped awning
	for i in range(9):
		var c: Color = p["accent"] if i % 2 == 0 else p["light"]
		_poly([_pt(float(i) / 9.0, 0.09), _pt(float(i + 1) / 9.0, 0.09), _pt(float(i + 1) / 9.0 + 0.03, 0.25), _pt(float(i) / 9.0 + 0.03, 0.25)], c)
	draw_rect(_r(0.0, 0.09, 1.0, 0.03), p["ink"])
	# big arched window
	draw_rect(_r(0.10, 0.34, 0.30, 0.26), p["mid"])
	draw_arc(_pt(0.25, 0.34), w * 0.15, PI, TAU, 20, p["mid"], 2.2)
	draw_rect(_r(0.135, 0.37, 0.23, 0.21), p["light"])
	draw_line(_pt(0.25, 0.25), _pt(0.25, 0.60), p["mid"], 1.4)
	draw_line(_pt(0.12, 0.48), _pt(0.38, 0.48), p["mid"], 1.4)
	# shelf with cups
	draw_rect(_r(0.58, 0.36, 0.30, 0.025), p["mid"])
	for i in range(4):
		var cx := 0.62 + float(i) * 0.07
		draw_rect(_r(cx, 0.325, 0.035, 0.035), p["accent"] if i % 2 == 0 else p["mid"])
	# floor and round table
	draw_rect(_r(0.0, 0.72, 1.0, 0.28), p["floor"])
	draw_rect(_r(0.0, 0.72, 1.0, 0.02), p["ink"])
	draw_circle(_pt(0.50, 0.77), w * 0.18, p["mid"])
	draw_circle(_pt(0.50, 0.755), w * 0.17, p["wall"])
	draw_circle(_pt(0.44, 0.74), w * 0.032, p["accent"])
	draw_circle(_pt(0.57, 0.75), w * 0.028, p["light"])
	draw_rect(_r(0.485, 0.78, 0.03, 0.16), p["ink"])
	# hanging lamps
	for lx in [0.44, 0.56]:
		draw_line(_pt(lx, 0.25), _pt(lx, 0.32), p["ink"], 1.2)
		draw_circle(_pt(lx, 0.33), w * 0.025, p["light"])


func _draw_doorway(w: float, h: float, p: Dictionary) -> void:
	draw_rect(_r(0.0, 0.0, 1.0, 0.78), p["wall"])
	draw_rect(_r(0.0, 0.78, 1.0, 0.22), p["floor"])
	# tiled lines on floor
	for i in range(3):
		draw_line(_pt(0.18 + i * 0.30, 0.78), _pt(0.10 + i * 0.34, 1.0), p["mid"], 1.0)
	# stone arch surround
	draw_rect(_r(0.27, 0.24, 0.46, 0.55), p["mid"])
	draw_arc(_pt(0.50, 0.24), w * 0.23, PI, TAU, 24, p["mid"], 2.0)
	# cobalt door
	draw_rect(_r(0.32, 0.27, 0.36, 0.52), p["accent"])
	draw_arc(_pt(0.50, 0.27), w * 0.18, PI, TAU, 24, p["accent"], 2.0)
	draw_line(_pt(0.50, 0.10), _pt(0.50, 0.79), p["ink"], 1.4)
	draw_circle(_pt(0.46, 0.56), w * 0.011, p["light"])
	draw_circle(_pt(0.54, 0.56), w * 0.011, p["light"])
	# decorative panels
	draw_rect(_r(0.355, 0.36, 0.12, 0.17), p["mid"], false, 1.2)
	draw_rect(_r(0.525, 0.36, 0.12, 0.17), p["mid"], false, 1.2)
	# step
	draw_rect(_r(0.23, 0.79, 0.54, 0.035), p["floor"])
	draw_rect(_r(0.19, 0.825, 0.62, 0.035), p["wall"])
	# hanging lamp
	draw_line(_pt(0.84, 0.0), _pt(0.84, 0.24), p["ink"], 1.3)
	draw_circle(_pt(0.84, 0.27), w * 0.048, p["light"])
	draw_circle(_pt(0.84, 0.27), w * 0.035, p["sky2"])
	# potted plant
	_poly([_pt(0.08, 0.66), _pt(0.17, 0.66), _pt(0.155, 0.79), _pt(0.095, 0.79)], p["mid"])
	for i in range(3):
		draw_line(_pt(0.125, 0.66), _pt(0.07 + i * 0.05, 0.48 + i * 0.03), p["accent"], 3.0, true)


func _draw_market(w: float, h: float, p: Dictionary) -> void:
	draw_rect(_r(0.0, 0.0, 1.0, 0.68), p["wall"])
	draw_rect(_r(0.0, 0.68, 1.0, 0.32), p["floor"])
	# side shop walls receding
	_poly([_pt(0.0, 0.16), _pt(0.17, 0.30), _pt(0.17, 0.74), _pt(0.0, 0.88)], p["mid"])
	_poly([_pt(1.0, 0.16), _pt(0.83, 0.30), _pt(0.83, 0.74), _pt(1.0, 0.88)], p["mid"])
	# awnings
	for i in range(7):
		var c: Color = p["accent"] if i % 2 == 0 else p["light"]
		_poly([_pt(0.18 + i * 0.092, 0.14), _pt(0.18 + (i + 1) * 0.092, 0.14), _pt(0.18 + (i + 1) * 0.092 - 0.03, 0.25), _pt(0.18 + i * 0.092 - 0.03, 0.25)], c)
	draw_rect(_r(0.14, 0.12, 0.72, 0.025), p["ink"])
	# hanging string lights
	for i in range(4):
		var x := 0.25 + i * 0.17
		draw_circle(_pt(x, 0.30), w * 0.018, p["light"])
		draw_circle(_pt(x + 0.055, 0.33), w * 0.015, p["sky2"])
	# crates
	for i in range(3):
		draw_rect(_r(0.08 + i * 0.10, 0.70 - i * 0.025, 0.085, 0.085), p["accent"] if i % 2 == 0 else p["mid"])
		draw_rect(_r(0.79, 0.68 + i * 0.04, 0.11, 0.07), p["mid"] if i % 2 == 0 else p["accent"])
	# stacked shallow bowls at curb
	for i in range(3):
		draw_arc(_pt(0.42 + i * 0.06, 0.82), w * 0.036, 0, PI, 12, p["ink"], 1.4)
	# shutters on upper wall
	for sx in [0.22, 0.68]:
		draw_rect(_r(sx, 0.30, 0.11, 0.16), p["accent"])
		for j in range(4):
			draw_line(_pt(sx + 0.015, 0.33 + j * 0.035), _pt(sx + 0.095, 0.33 + j * 0.035), p["light"], 0.8)


func _draw_courtyard(w: float, h: float, p: Dictionary) -> void:
	draw_rect(_r(0.0, 0.0, 1.0, 0.58), p["wall"])
	draw_rect(_r(0.0, 0.58, 1.0, 0.42), p["floor"])
	# arcade arches
	for i in range(3):
		var x := 0.08 + i * 0.31
		draw_rect(_r(x, 0.18, 0.21, 0.36), p["mid"])
		draw_arc(_pt(x + 0.105, 0.18), w * 0.105, PI, TAU, 16, p["mid"], 2.0)
		draw_rect(_r(x + 0.025, 0.21, 0.16, 0.32), p["sky2"] if i != 1 else p["accent"])
		draw_arc(_pt(x + 0.105, 0.21), w * 0.08, PI, TAU, 16, p["sky2"] if i != 1 else p["accent"], 1.8)
	# patterned floor lines
	for i in range(4):
		draw_line(_pt(0.0, 0.62 + i * 0.09), _pt(1.0, 0.62 + i * 0.09), p["mid"], 0.9)
	for i in range(5):
		draw_line(_pt(i * 0.25, 0.58), _pt(0.5 + (i - 2) * 0.35, 1.0), p["mid"], 0.9)
	# central fountain / plinth
	draw_circle(_pt(0.50, 0.76), w * 0.15, p["mid"])
	draw_circle(_pt(0.50, 0.76), w * 0.125, p["wall"])
	draw_circle(_pt(0.50, 0.76), w * 0.055, p["accent"])
	draw_rect(_r(0.48, 0.60, 0.04, 0.17), p["accent"])
	# wall papers / names
	for i in range(3):
		_poly([_pt(0.78 + i * 0.055, 0.28), _pt(0.82 + i * 0.055, 0.30), _pt(0.815 + i * 0.055, 0.42), _pt(0.775 + i * 0.055, 0.40)], p["light"])
		draw_line(_pt(0.80 + i * 0.055, 0.32), _pt(0.798 + i * 0.055, 0.39), p["ink"], 0.8)
	# palm leaves
	draw_line(_pt(0.91, 0.70), _pt(0.91, 0.46), p["ink"], 2.0)
	for i in range(4):
		draw_line(_pt(0.91, 0.46), _pt(0.84 + i * 0.045, 0.38 + (i % 2) * 0.06), p["accent"], 2.0, true)


func _draw_balcony(w: float, h: float, p: Dictionary) -> void:
	# sky and roof line
	draw_circle(_pt(0.18, 0.16), w * 0.06, p["light"])
	_poly([_pt(0.0, 0.48), _pt(0.16, 0.36), _pt(0.34, 0.44), _pt(0.55, 0.30), _pt(0.78, 0.43), _pt(1.0, 0.34), _pt(1.0, 0.58), _pt(0.0, 0.58)], p["far"])
	# building wall with window
	draw_rect(_r(0.0, 0.16, 1.0, 0.60), p["wall"])
	draw_rect(_r(0.11, 0.22, 0.34, 0.36), p["ink"])
	draw_rect(_r(0.14, 0.25, 0.265, 0.30), p["sky2"])
	draw_line(_pt(0.272, 0.25), _pt(0.272, 0.55), p["ink"], 2.0)
	draw_line(_pt(0.14, 0.40), _pt(0.405, 0.40), p["ink"], 1.4)
	# open shutter
	draw_rect(_r(0.46, 0.22, 0.10, 0.36), p["accent"])
	for j in range(5):
		draw_line(_pt(0.47, 0.27 + j * 0.055), _pt(0.55, 0.27 + j * 0.055), p["light"], 1.0)
	# iron balcony rail
	draw_rect(_r(0.0, 0.62, 1.0, 0.035), p["ink"])
	draw_rect(_r(0.0, 0.78, 1.0, 0.03), p["ink"])
	for i in range(13):
		var x := 0.04 + i * 0.078
		draw_line(_pt(x, 0.63), _pt(x, 0.80), p["ink"], 1.5)
		if i % 3 == 0:
			draw_circle(_pt(x, 0.705), w * 0.016, p["mid"])
	# pots
	draw_rect(_r(0.08, 0.76, 0.12, 0.10), p["mid"])
	draw_circle(_pt(0.14, 0.73), w * 0.06, p["accent"])
	draw_rect(_r(0.76, 0.75, 0.13, 0.11), p["mid"])
	draw_circle(_pt(0.825, 0.71), w * 0.065, p["accent"])
	# floor
	draw_rect(_r(0.0, 0.82, 1.0, 0.18), p["floor"])
	# lantern
	draw_line(_pt(0.65, 0.16), _pt(0.65, 0.26), p["ink"], 1.2)
	draw_circle(_pt(0.65, 0.30), w * 0.035, p["light"])


func _draw_studio(w: float, h: float, p: Dictionary) -> void:
	draw_rect(_r(0.0, 0.0, 1.0, 0.76), p["wall"])
	draw_rect(_r(0.0, 0.76, 1.0, 0.24), p["floor"])
	# gallery frames
	var frame_colors := [Color("#c8553d"), Color("#d9a441"), Color("#2e5eaa")]
	for i in range(3):
		var fx := 0.11 + i * 0.29
		draw_rect(_r(fx, 0.13, 0.20, 0.28), p["ink"])
		draw_rect(_r(fx + 0.018, 0.15, 0.164, 0.24), frame_colors[i])
		draw_circle(_pt(fx + 0.10, 0.24), w * 0.035, p["light"])
		_poly([_pt(fx + 0.02, 0.38), _pt(fx + 0.09, 0.29), _pt(fx + 0.18, 0.38)], p["mid"])
	# softbox
	draw_line(_pt(0.88, 0.28), _pt(0.88, 0.80), p["ink"], 2.0)
	draw_rect(_r(0.79, 0.09, 0.18, 0.22), p["ink"])
	draw_rect(_r(0.81, 0.115, 0.14, 0.17), p["light"])
	# seamless paper sweep / plinth
	draw_rect(_r(0.26, 0.70, 0.48, 0.05), p["mid"])
	draw_rect(_r(0.31, 0.63, 0.38, 0.07), p["wall"])
	# central stool / pedestal
	draw_rect(_r(0.48, 0.67, 0.04, 0.17), p["ink"])
	draw_circle(_pt(0.50, 0.67), w * 0.08, p["accent"])
	draw_circle(_pt(0.50, 0.67), w * 0.055, p["light"])
	# contact sheets on floor
	for i in range(3):
		draw_rect(_r(0.08 + i * 0.08, 0.84, 0.06, 0.09), p["light"])
		draw_rect(_r(0.085 + i * 0.08, 0.848, 0.05, 0.07), p["mid"], false, 1.0)


func _draw_bridge(w: float, h: float, p: Dictionary) -> void:
	# river
	for i in range(4):
		var c: Color = p["accent"].lerp(p["sky"], 0.35 + i * 0.13)
		draw_rect(_r(0.0, 0.55 + i * 0.11, 1.0, 0.11 + 0.01), c)
	# far bank
	_poly([_pt(0.0, 0.53), _pt(0.12, 0.44), _pt(0.22, 0.50), _pt(0.36, 0.40), _pt(0.50, 0.49), _pt(0.68, 0.39), _pt(0.82, 0.47), _pt(1.0, 0.42), _pt(1.0, 0.57), _pt(0.0, 0.57)], p["far"])
	draw_circle(_pt(0.14, 0.16), w * 0.08, p["light"])
	# bridge deck
	draw_rect(_r(0.0, 0.50, 1.0, 0.075), p["mid"])
	draw_rect(_r(0.0, 0.48, 1.0, 0.025), p["wall"])
	draw_rect(_r(0.0, 0.455, 1.0, 0.022), p["ink"])
	# bridge arches
	for i in range(3):
		var cx := 0.18 + i * 0.32
		draw_arc(_pt(cx, 0.575), w * 0.15, PI, TAU, 24, p["mid"], 5.0)
		draw_arc(_pt(cx, 0.575), w * 0.10, PI, TAU, 20, p["sky2"], 2.0)
	# rails
	for i in range(11):
		var x := 0.05 + i * 0.09
		draw_line(_pt(x, 0.46), _pt(x, 0.50), p["ink"], 1.4)
	# lamp posts
	for lx in [0.04, 0.96]:
		draw_line(_pt(lx, 0.45), _pt(lx, 0.26), p["ink"], 2.0)
		draw_circle(_pt(lx, 0.25), w * 0.035, p["light"])
	# felucca sails
	for s in [0.68, 0.82]:
		_poly([_pt(s, 0.63), _pt(s + 0.09, 0.58), _pt(s + 0.09, 0.74)], p["light"])
		_poly([_pt(s - 0.02, 0.75), _pt(s + 0.12, 0.75), _pt(s + 0.09, 0.79), _pt(s, 0.79)], p["ink"])
	# water ripples
	for i in range(5):
		draw_line(_pt(0.10 + i * 0.17, 0.83 + (i % 2) * 0.05), _pt(0.20 + i * 0.17, 0.83 + (i % 2) * 0.05), p["light"], 1.0)


func _draw_candidates(w: float, h: float, a: Dictionary, p: Dictionary) -> void:
	var positions: Array = a["positions"]
	for i in range(positions.size()):
		var pos: Vector2 = positions[i]
		var c: Color = Data.CANDIDATE_COLORS[i]
		var x := pos.x * w
		var y := pos.y * h
		var head_r := w * 0.044
		var body_top := y - h * 0.055
		var body_bot := y + h * 0.105
		# shadow
		draw_circle(Vector2(x, body_bot + 2.0), w * 0.060, Color(0, 0, 0, 0.16))
		# torso / cloak
		_poly([Vector2(x - w * 0.060, body_top), Vector2(x + w * 0.060, body_top), Vector2(x + w * 0.078, body_bot), Vector2(x - w * 0.078, body_bot)], c)
		# sash
		draw_line(Vector2(x - w * 0.05, body_top + h * 0.025), Vector2(x + w * 0.055, body_top + h * 0.075), Color(p["light"]), 2.0, true)
		# head
		draw_circle(Vector2(x, body_top - head_r * 0.95), head_r, Color(SKINS[i]))
		# hair / hat
		draw_arc(Vector2(x, body_top - head_r * 0.95), head_r * 0.95, PI, TAU, 14, Color(p["ink"]), head_r * 0.42, true)
		# shape badge above head
		var by := body_top - head_r * 2.9
		if i == 0:
			_poly([Vector2(x - w * 0.040, by + h * 0.034), Vector2(x + w * 0.040, by + h * 0.034), Vector2(x, by)], c)
			draw_polyline(PackedVector2Array([Vector2(x - w * 0.040, by + h * 0.034), Vector2(x + w * 0.040, by + h * 0.034), Vector2(x, by), Vector2(x - w * 0.040, by + h * 0.034)]), Color(p["light"]), 1.4, true)
		elif i == 1:
			draw_circle(Vector2(x, by + h * 0.018), w * 0.040, c)
			draw_arc(Vector2(x, by + h * 0.018), w * 0.040, 0, TAU, 20, Color(p["light"]), 1.4)
		else:
			draw_rect(Rect2(x - w * 0.034, by, w * 0.068, h * 0.036), c)
			draw_rect(Rect2(x - w * 0.034, by, w * 0.068, h * 0.036), Color(p["light"]), false, 1.4)


func _draw_viewfinder(w: float, h: float, a: Dictionary, p: Dictionary) -> void:
	var fr: Rect2 = state.frame_rect()
	var r := Rect2(fr.position.x * w, fr.position.y * h, fr.size.x * w, fr.size.y * h)
	var dim := Color(0, 0, 0, 0.56 if high_contrast else 0.42)
	draw_rect(Rect2(0, 0, w, r.position.y), dim)
	draw_rect(Rect2(0, r.position.y + r.size.y, w, h - r.position.y - r.size.y), dim)
	draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), dim)
	draw_rect(Rect2(r.position.x + r.size.x, r.position.y, w - r.position.x - r.size.x, r.size.y), dim)
	var line_col: Color = Color("#facc15") if high_contrast else Color("#fff7e6")
	var thick := 3.0 if high_contrast else 2.2
	draw_rect(r, line_col, false, thick)
	var corner := minf(r.size.x, r.size.y) * 0.12
	for corner_pt in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		pass
	# corner brackets
	var tl := r.position
	var tr := Vector2(r.end.x, r.position.y)
	var br := r.end
	var bl := Vector2(r.position.x, r.end.y)
	draw_line(tl, tl + Vector2(corner, 0), line_col, thick + 2.0)
	draw_line(tl, tl + Vector2(0, corner), line_col, thick + 2.0)
	draw_line(tr, tr + Vector2(-corner, 0), line_col, thick + 2.0)
	draw_line(tr, tr + Vector2(0, corner), line_col, thick + 2.0)
	draw_line(br, br + Vector2(-corner, 0), line_col, thick + 2.0)
	draw_line(br, br + Vector2(0, -corner), line_col, thick + 2.0)
	draw_line(bl, bl + Vector2(corner, 0), line_col, thick + 2.0)
	draw_line(bl, bl + Vector2(0, -corner), line_col, thick + 2.0)
	# center reticle
	var c: Vector2 = r.position + r.size * 0.5
	draw_line(c + Vector2(-8, 0), c + Vector2(8, 0), line_col, 1.2)
	draw_line(c + Vector2(0, -8), c + Vector2(0, 8), line_col, 1.2)
	draw_arc(c, 9.0, 0, TAU, 20, line_col, 1.2)
	# subtle scan line when motion is allowed
	if not reduce_motion:
		var phase := fmod(_pulse * 0.18, 1.0)
		var sy := r.position.y + phase * r.size.y
		draw_line(Vector2(r.position.x, sy), Vector2(r.end.x, sy), Color(1, 1, 1, 0.14), 1.0)
	# live HUD
	var hud_bg := Color(0, 0, 0, 0.55)
	draw_rect(Rect2(8, 8, 62, 20), hud_bg)
	draw_circle(Vector2(19, 18), 4.0, Color("#e0483e") if not state.phase == "review" else Color("#facc15"))
	draw_string(FONT_BOLD, Vector2(28, 22), "LIVE" if state.phase == "framing" else "HELD", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	draw_rect(Rect2(w - 66, 8, 58, 20), hud_bg)
	draw_string(FONT_BOLD, Vector2(w - 60, 22), str(Data.FOCALS[state.focal_idx]) + "mm", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	var moment_text: String = "MOMENT: " + str(a["moments"][state.moment_idx]).to_upper()
	var tw := minf(w - 22, float(moment_text.length()) * 5.6 + 12.0)
	draw_rect(Rect2(10, h - 28, tw, 20), hud_bg)
	draw_string(FONT_BOLD, Vector2(16, h - 14), moment_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#fff7e6") if not high_contrast else Color("#facc40"))


func _draw_live_hud(w: float, h: float, a: Dictionary, p: Dictionary) -> void:
	# Thin frame line along the bottom edge to separate the viewfinder from controls.
	draw_line(Vector2(0, h - 1), Vector2(w, h - 1), Color(0, 0, 0, 0.25), 1.0)