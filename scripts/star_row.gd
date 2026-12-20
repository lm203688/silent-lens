extends Control

# Vector stars so score display never depends on a font glyph.

var stars: int = 0
var max_stars: int = 3
var star_size: float = 20.0
var gap: float = 6.0
var filled_color: Color = Color("#d9a441")
var empty_color: Color = Color("#c8beb0")
var outline_color: Color = Color("#232329")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_stars(value: int, maximum: int = 3, pixel_size: float = 20.0, fill: Color = Color("#d9a441"), empty: Color = Color("#c8beb0"), outline: Color = Color("#232329")) -> void:
	stars = clampi(value, 0, maximum)
	max_stars = maximum
	star_size = pixel_size
	filled_color = fill
	empty_color = empty
	outline_color = outline
	custom_minimum_size = Vector2((star_size * 2.0 + gap) * maximum, star_size * 2.0 + 4.0)
	queue_redraw()


func _draw() -> void:
	var total_w := (star_size * 2.0 + gap) * max_stars - gap
	var x0 := (size.x - total_w) * 0.5
	var cy := size.y * 0.5
	for i in range(max_stars):
		var c := Vector2(x0 + star_size + i * (star_size * 2.0 + gap), cy)
		var pts := _star_points(c, star_size * 0.92, star_size * 0.43)
		if i < stars:
			draw_colored_polygon(pts, filled_color)
			draw_polyline(_closed(pts), outline_color, 1.2, true)
		else:
			draw_colored_polygon(pts, Color(empty_color, 0.35))
			draw_polyline(_closed(pts), empty_color, 1.4, true)


func _star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(10):
		var ang := -PI * 0.5 + float(i) * PI / 5.0
		var r := outer if i % 2 == 0 else inner
		pts.append(center + Vector2(cos(ang), sin(ang)) * r)
	return pts


func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p)
	out.append(pts[0])
	return out