extends Control

# Echoes: Silent Lens — release UI.
# A single-scene, fully offline photographic puzzle. All screens are built in code.

const Data = preload("res://scripts/data.gd")
const LensState = preload("res://scripts/lens_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")
const SceneArt = preload("res://scripts/scene_art.gd")
const TitleArt = preload("res://scripts/title_art.gd")
const StarRow = preload("res://scripts/star_row.gd")

const FONT_REG = preload("res://assets/fonts/Lato-Regular.ttf")
const FONT_BOLD = preload("res://assets/fonts/Lato-Bold.ttf")
const FONT_SEMI = preload("res://assets/fonts/Lato-Semibold.ttf")
const FONT_ITALIC = preload("res://assets/fonts/Lato-Italic.ttf")
const FOCUS_SHORT := ["TRIANGLE\nBRICK", "CIRCLE\nOCHRE", "SQUARE\nCOBALT"]
const VERSION_LINE := "Version 1.0 · Release build"

var meta
var state = LensState.new()
var current_screen: String = "title"
var studio_mode: String = "normal"
var card_chapter: int = 0
var card_next_index: int = 0
var daily_stars_last: int = 0
var daily_assignment_last: int = 0
var _audio_player: AudioStreamPlayer
var _bg: ColorRect
var _screen_root: Control
var _overlay_root: Control

# Screen node references (rebuilt per screen; kept for input/tests/capture).
var _start_btn: Button
var _daily_btn: Button
var _album_btn: Button
var _settings_btn: Button
var _chapter_open_btn: Button
var _back_btn: Button
var _lens_buttons: Array = []
var _focus_buttons: Array = []
var _moment_prev: Button
var _moment_next: Button
var _moment_center: Button
var _capture_btn: Button
var _tips_btn: Button
var _reset_frame_btn: Button
var _retake_btn: Button
var _keep_btn: Button
var _review_title: Label
var _review_note: Label
var _review_summary: Label
var _review_checks: Array = []
var _review_star_row
var _album_grid: Control
var _album_back_btn: Button
var _settings_back_btn: Button
var _ending_album_btn: Button
var _ending_title_btn: Button
var _ending_title_label: Label
var _ending_body_label: Label
var _ending_stars_label: Label
var _art
var _brief_title: Label
var _brief_meta: Label
var _brief_body: Label
var _lip_label: Label
var _top_label: Label
var _top_stars: Label
var _modal_close_btn: Button
var _modal_primary_btn: Button
var _modal_secondary_btn: Button
var _modal_title: Label
var _modal_body: Label
var _settings_toggle_buttons: Array = []
var _title_daily_label: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var save_path: String = OS.get_environment("SILENT_LENS_SAVE")
	if save_path.is_empty():
		save_path = MetaState.DEFAULT_PATH
	meta = MetaState.new(save_path)
	state.setup(0)
	_build_base()
	_show_title()


func _build_base() -> void:
	_bg = ColorRect.new()
	_bg.color = _c_bg()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_screen_root = Control.new()
	_screen_root.name = "ScreenRoot"
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen_root)
	_overlay_root = Control.new()
	_overlay_root.name = "OverlayRoot"
	_overlay_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_root)
	_audio_player = AudioStreamPlayer.new()
	_audio_player.name = "Cue"
	add_child(_audio_player)


func _clear_children(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _rebuild_ui() -> void:
	var keep_screen := current_screen
	var keep_mode := studio_mode
	_clear_children(self)
	_build_base()
	match keep_screen:
		"studio":
			_open_studio(state.assignment_index, keep_mode)
		"chapter":
			_show_chapter_card(card_chapter, card_next_index)
		"album":
			_show_album()
		"settings":
			_show_settings()
		"ending":
			_show_ending()
		"daily_done":
			_show_daily_done(daily_stars_last, daily_assignment_last)
		_:
			_show_title()


# ---------------------------------------------------------------------------
# Colors / style helpers
# ---------------------------------------------------------------------------

func _hc() -> bool:
	return bool(meta.settings.get("high_contrast", false))


func _c_bg() -> Color:
	return Color("#0b0f19") if _hc() else Color("#f4efe6")


func _c_card() -> Color:
	return Color("#141b2c") if _hc() else Color("#fffaf1")


func _c_ink() -> Color:
	return Color("#f8fafc") if _hc() else Color("#232329")


func _c_muted() -> Color:
	return Color("#cbd5e1") if _hc() else Color("#6f675e")


func _c_accent() -> Color:
	return Color("#facc15") if _hc() else Color("#2e5eaa")


func _c_warm() -> Color:
	return Color("#fb923c") if _hc() else Color("#c8553d")


func _c_ochre() -> Color:
	return Color("#facc15") if _hc() else Color("#d9a441")


func _c_line() -> Color:
	return Color("#475569") if _hc() else Color("#d8cec0")


func _c_pass() -> Color:
	return Color("#4ade80") if _hc() else Color("#247a5a")


func _c_miss() -> Color:
	return Color("#fb7185") if _hc() else Color("#c8553d")


func _c_inverse_text() -> Color:
	return Color("#111827") if _hc() else Color("#ffffff")


func _sb(bg: Color, border: Color = Color.TRANSPARENT, width: int = 0, radius: int = 8, pad: float = 0.0, pad_v: float = -1.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = width
	s.border_width_right = width
	s.border_width_top = width
	s.border_width_bottom = width
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	var pv: float = pad if pad_v < 0.0 else pad_v
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pv
	s.content_margin_bottom = pv
	return s


func _label(text: String, size: int, color: Color, font: Font = FONT_REG, wrap: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _button(text: String, size: int = 11, primary: bool = false, min_h: float = 42.0, font: Font = FONT_BOLD) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", size)
	if primary:
		var bg := _c_accent()
		var fg := _c_inverse_text()
		_style_button(b, bg, fg, _c_warm() if not _hc() else Color("#fde047"), Color.TRANSPARENT, 0, 10)
	else:
		_style_button(b, _c_card(), _c_ink(), _c_line(), _c_line(), 1, 10)
	return b


func _style_button(b: Button, bg: Color, fg: Color, hover_bg: Color, border: Color, border_w: int, radius: int = 10) -> void:
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	var n := _sb(bg, border, border_w, radius, 10, 6)
	var h := _sb(hover_bg, border, border_w, radius, 10, 6)
	var p := _sb(hover_bg.darkened(0.08), border, border_w, radius, 10, 6)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", n)
	b.add_theme_stylebox_override("disabled", _sb(Color(bg, 0.4), border, border_w, radius, 10, 6))


func _panel_style(card: bool = true, radius: int = 10) -> StyleBoxFlat:
	return _sb(_c_card() if card else _c_bg(), _c_line(), 1, radius, 10, 8)


func _spacer(expand: bool = true, min_h: float = 0.0) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.custom_minimum_size = Vector2(0, min_h)
	return c


func _play_cue(cue_name: String) -> void:
	if not bool(meta.settings.get("sound", true)):
		return
	if _audio_player == null:
		return
	var path := "res://assets/audio/%s.wav" % cue_name
	if not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if stream != null:
		_audio_player.stream = stream
		_audio_player.play()


func _full_rect(node: Control) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


# ---------------------------------------------------------------------------
# Title
# ---------------------------------------------------------------------------

func _show_title() -> void:
	current_screen = "title"
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var art = TitleArt.new()
	art.high_contrast = _hc()
	art.animate = not bool(meta.settings.get("reduce_motion", false))
	_full_rect(art)
	_screen_root.add_child(art)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 18)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	margin.add_child(root)
	root.add_child(_label("E C H O E S   /   A  P H O T O G R A P H I C  S E R I E S", 9, _c_accent(), FONT_BOLD, false))
	root.add_child(_label("SILENT", 44, _c_ink(), FONT_BOLD, false))
	var lens_lbl := _label("LENS", 44, _c_ink(), FONT_BOLD, false)
	lens_lbl.add_theme_constant_override("line_spacing", -4)
	root.add_child(lens_lbl)
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(46, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = _c_warm()
	root.add_child(rule)
	root.add_child(_label("Frame what words can't say.", 16, _c_ink(), FONT_SEMI, false))
	var blurb := _label("36 photo briefs across one city. Drag, focus, wait for the moment, and press the shutter. No sound required.", 11, _c_muted(), FONT_REG, true)
	blurb.custom_minimum_size = Vector2(176, 0)
	blurb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(blurb)
	root.add_child(_spacer(true))
	var menu_panel := PanelContainer.new()
	menu_panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 14, 12, 12))
	root.add_child(menu_panel)
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 7)
	menu_panel.add_child(menu)
	var has_prog: bool = meta.progress is Dictionary and meta.progress.has("assignment_index")
	var start_text := "START THE BRIEFS"
	if has_prog:
		var idx := clampi(int(meta.progress.get("assignment_index", 0)), 0, Data.total_assignments() - 1)
		start_text = "CONTINUE  ·  %02d / 36" % (idx + 1)
	_start_btn = _button(start_text, 12, true, 46.0)
	_start_btn.pressed.connect(_on_start_pressed)
	menu.add_child(_start_btn)
	var day_key := _today_key()
	_title_daily_label = "DAILY PROMPT"
	if meta.daily_done_on(day_key):
		_title_daily_label = "DAILY PROMPT  ·  FILED TODAY"
	_daily_btn = _button(_title_daily_label, 11, false, 40.0)
	_daily_btn.pressed.connect(_on_daily_pressed)
	menu.add_child(_daily_btn)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	menu.add_child(row)
	_album_btn = _button("CONTACT SHEET\n%d / 36" % meta.completed_count(), 9, false, 44.0)
	_album_btn.pressed.connect(_show_album)
	row.add_child(_album_btn)
	_settings_btn = _button("SETTINGS", 9, false, 44.0)
	_settings_btn.pressed.connect(_show_settings)
	row.add_child(_settings_btn)
	menu.add_child(_label("OFFLINE  ·  NO CAMERA ACCESS  ·  NO ADS  ·  NO ACCOUNTS", 8, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))


# ---------------------------------------------------------------------------
# Chapter card
# ---------------------------------------------------------------------------

func _show_chapter_card(chapter_idx: int, next_index: int) -> void:
	current_screen = "chapter"
	card_chapter = chapter_idx
	card_next_index = next_index
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var ch: Dictionary = Data.CHAPTERS[chapter_idx]
	var bg := ColorRect.new()
	bg.color = _c_bg()
	_full_rect(bg)
	_screen_root.add_child(bg)
	var band := ColorRect.new()
	band.color = ch["color"] if not _hc() else _c_accent()
	band.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	band.custom_minimum_size = Vector2(10, 0)
	band.offset_right = 10
	_screen_root.add_child(band)
	var ghost := _label("%02d" % (chapter_idx + 1), 150, Color(ch["color"] if not _hc() else _c_accent(), 0.13), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT)
	ghost.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ghost.offset_left = -340
	ghost.offset_top = -190
	ghost.offset_right = -16
	ghost.offset_bottom = 20
	ghost.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_screen_root.add_child(ghost)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 24)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	margin.add_child(root)
	_back_btn = _button("‹  TITLE", 9, false, 32.0)
	_back_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_back_btn.custom_minimum_size = Vector2(82, 32)
	_back_btn.pressed.connect(_show_title)
	root.add_child(_back_btn)
	root.add_child(_spacer(false, 26))
	var range_indices := Data.chapter_range(chapter_idx)
	var first_n := int(range_indices[0]) + 1
	var last_n := int(range_indices[-1]) + 1
	root.add_child(_label("CHAPTER %s OF VI  ·  BRIEFS %02d-%02d" % [str(ch["numeral"]), first_n, last_n], 10, _c_accent(), FONT_BOLD, false))
	var numeral := _label("%02d" % (chapter_idx + 1), 58, ch["color"] if not _hc() else _c_accent(), FONT_BOLD, false)
	numeral.add_theme_constant_override("line_spacing", -10)
	root.add_child(numeral)
	root.add_child(_label(str(ch["title"]), 29, _c_ink(), FONT_BOLD, true))
	root.add_child(_label(str(ch["client"]).to_upper(), 10, _c_muted(), FONT_BOLD, false))
	var rule := ColorRect.new()
	rule.color = ch["color"] if not _hc() else _c_accent()
	rule.custom_minimum_size = Vector2(52, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(rule)
	root.add_child(_label("“" + str(ch["quote"]) + "”", 15, _c_ink(), FONT_ITALIC, true))
	root.add_child(_label(str(ch["summary"]), 12, _c_muted(), FONT_REG, true))
	root.add_child(_spacer(true))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(true, 12))
	root.add_child(card)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	card.add_child(inner)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 18)
	inner.add_child(stats)
	var c1 := VBoxContainer.new()
	c1.add_theme_constant_override("separation", 1)
	stats.add_child(c1)
	c1.add_child(_label("BRIEFS IN CHAPTER", 8, _c_muted(), FONT_BOLD))
	c1.add_child(_label("6", 22, _c_ink(), FONT_BOLD))
	var c2 := VBoxContainer.new()
	c2.add_theme_constant_override("separation", 1)
	stats.add_child(c2)
	c2.add_child(_label("LENS CHOICES", 8, _c_muted(), FONT_BOLD))
	c2.add_child(_label("35 · 50 · 85", 22, _c_ink(), FONT_BOLD))
	var c3 := VBoxContainer.new()
	c3.add_theme_constant_override("separation", 1)
	stats.add_child(c3)
	c3.add_child(_label("STARS EARNED", 8, _c_muted(), FONT_BOLD))
	c3.add_child(_label("%d / %d" % [meta.total_stars(), Data.total_stars()], 22, _c_ink(), FONT_BOLD))
	_chapter_open_btn = _button("OPEN THE BRIEF  ·  %02d" % (next_index + 1), 12, true, 46.0)
	_chapter_open_btn.pressed.connect(func(): _open_studio(next_index, "normal"))
	inner.add_child(_chapter_open_btn)


# ---------------------------------------------------------------------------
# Studio
# ---------------------------------------------------------------------------

func _open_studio(index: int, mode: String = "normal") -> void:
	current_screen = "studio"
	studio_mode = mode
	state.setup(index)
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var bg := ColorRect.new()
	bg.color = _c_bg()
	_full_rect(bg)
	_screen_root.add_child(bg)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 8)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 5)
	margin.add_child(root)
	# Top bar
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)
	_back_btn = _button("‹", 18, false, 32.0)
	_back_btn.custom_minimum_size = Vector2(36, 32)
	_back_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_back_btn.pressed.connect(_on_studio_back)
	top.add_child(_back_btn)
	var top_text := VBoxContainer.new()
	top_text.add_theme_constant_override("separation", -1)
	top_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_text)
	_top_label = _label("", 8, _c_muted(), FONT_BOLD)
	top_text.add_child(_top_label)
	_top_stars = _label("", 8, _c_accent(), FONT_BOLD)
	top.add_child(_top_stars)
	# Brief card
	var brief_panel := PanelContainer.new()
	brief_panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 10, 10, 6))
	root.add_child(brief_panel)
	var brief_box := VBoxContainer.new()
	brief_box.add_theme_constant_override("separation", 2)
	brief_panel.add_child(brief_box)
	_brief_title = _label("", 13, _c_ink(), FONT_BOLD)
	brief_box.add_child(_brief_title)
	_brief_meta = _label("", 8, _c_muted(), FONT_BOLD)
	brief_box.add_child(_brief_meta)
	_brief_body = _label("", 11, _c_ink(), FONT_REG, true)
	brief_box.add_child(_brief_body)
	_lip_label = _label("", 10, _c_accent(), FONT_ITALIC, true)
	brief_box.add_child(_lip_label)
	# Viewfinder
	_art = SceneArt.new()
	_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_art.custom_minimum_size = Vector2(0, 190)
	_art.bind_state(state)
	_art.set_visual_options(_hc(), bool(meta.settings.get("reduce_motion", false)))
	_art.frame_changed.connect(_on_frame_changed)
	root.add_child(_art)
	# Controls panel
	var controls := PanelContainer.new()
	controls.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 12, 8, 6))
	root.add_child(controls)
	var cbox := VBoxContainer.new()
	cbox.add_theme_constant_override("separation", 4)
	controls.add_child(cbox)
	# Lens row
	var lens_row := HBoxContainer.new()
	lens_row.add_theme_constant_override("separation", 5)
	cbox.add_child(lens_row)
	var lens_lbl := _label("LENS", 8, _c_muted(), FONT_BOLD)
	lens_lbl.custom_minimum_size = Vector2(38, 0)
	lens_row.add_child(lens_lbl)
	_lens_buttons = []
	for i in range(Data.FOCALS.size()):
		var b := Button.new()
		b.text = "%dmm" % Data.FOCALS[i]
		b.custom_minimum_size = Vector2(0, 27)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", FONT_BOLD)
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(func(): _on_lens_pressed(i))
		lens_row.add_child(b)
		_lens_buttons.append(b)
	# Focus row
	var focus_row := HBoxContainer.new()
	focus_row.add_theme_constant_override("separation", 5)
	cbox.add_child(focus_row)
	var focus_lbl := _label("FOCUS", 8, _c_muted(), FONT_BOLD)
	focus_lbl.custom_minimum_size = Vector2(38, 0)
	focus_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	focus_row.add_child(focus_lbl)
	_focus_buttons = []
	for i in range(3):
		var fb := Button.new()
		fb.text = FOCUS_SHORT[i]
		fb.custom_minimum_size = Vector2(0, 35)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.focus_mode = Control.FOCUS_NONE
		fb.add_theme_font_override("font", FONT_BOLD)
		fb.add_theme_font_size_override("font_size", 8)
		fb.pressed.connect(func(): _on_focus_pressed(i))
		focus_row.add_child(fb)
		_focus_buttons.append(fb)
	# Moment row
	var moment_row := HBoxContainer.new()
	moment_row.add_theme_constant_override("separation", 5)
	cbox.add_child(moment_row)
	var moment_lbl := _label("MOMENT", 8, _c_muted(), FONT_BOLD)
	moment_lbl.custom_minimum_size = Vector2(52, 0)
	moment_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	moment_row.add_child(moment_lbl)
	_moment_prev = Button.new()
	_moment_prev.text = "‹"
	_moment_prev.custom_minimum_size = Vector2(30, 28)
	_moment_prev.focus_mode = Control.FOCUS_NONE
	_moment_prev.add_theme_font_override("font", FONT_BOLD)
	_moment_prev.add_theme_font_size_override("font_size", 15)
	_style_button(_moment_prev, _c_card(), _c_ink(), _c_line(), _c_line(), 1, 7)
	_moment_prev.pressed.connect(func(): _on_moment_step(-1))
	moment_row.add_child(_moment_prev)
	_moment_center = Button.new()
	_moment_center.text = ""
	_moment_center.custom_minimum_size = Vector2(0, 28)
	_moment_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_moment_center.focus_mode = Control.FOCUS_NONE
	_moment_center.add_theme_font_override("font", FONT_BOLD)
	_moment_center.add_theme_font_size_override("font_size", 9)
	_style_button(_moment_center, _c_card(), _c_ink(), _c_line(), _c_line(), 1, 7)
	_moment_center.pressed.connect(func(): _on_moment_step(1))
	moment_row.add_child(_moment_center)
	_moment_next = Button.new()
	_moment_next.text = "›"
	_moment_next.custom_minimum_size = Vector2(30, 28)
	_moment_next.focus_mode = Control.FOCUS_NONE
	_moment_next.add_theme_font_override("font", FONT_BOLD)
	_moment_next.add_theme_font_size_override("font_size", 15)
	_style_button(_moment_next, _c_card(), _c_ink(), _c_line(), _c_line(), 1, 7)
	_moment_next.pressed.connect(func(): _on_moment_step(1))
	moment_row.add_child(_moment_next)
	# Bottom bar
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	bottom.custom_minimum_size = Vector2(0, 44)
	root.add_child(bottom)
	_tips_btn = _button("TIPS", 8, false, 36.0)
	_tips_btn.custom_minimum_size = Vector2(60, 36)
	_tips_btn.pressed.connect(_show_tips_modal)
	bottom.add_child(_tips_btn)
	bottom.add_child(_spacer(true, 0))
	_capture_btn = _button("CAPTURE", 11, true, 44.0)
	_capture_btn.custom_minimum_size = Vector2(112, 44)
	_capture_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_capture_btn.add_theme_font_override("font", FONT_BOLD)
	_capture_btn.add_theme_font_size_override("font_size", 11)
	var cap_sb := _sb(_c_warm(), _c_ink() if _hc() else Color("#8f3927"), 2, 22, 12, 6)
	_capture_btn.add_theme_stylebox_override("normal", cap_sb)
	_capture_btn.add_theme_stylebox_override("hover", _sb(_c_warm().lightened(0.08), _c_ink() if _hc() else Color("#8f3927"), 2, 22, 12, 6))
	_capture_btn.add_theme_stylebox_override("pressed", _sb(_c_warm().darkened(0.08), _c_ink() if _hc() else Color("#8f3927"), 2, 22, 12, 6))
	_capture_btn.add_theme_stylebox_override("focus", cap_sb)
	_capture_btn.add_theme_color_override("font_color", Color.WHITE)
	_capture_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	_capture_btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	_capture_btn.pressed.connect(_on_capture)
	bottom.add_child(_capture_btn)
	bottom.add_child(_spacer(true, 0))
	_reset_frame_btn = _button("RESET", 8, false, 36.0)
	_reset_frame_btn.custom_minimum_size = Vector2(60, 36)
	_reset_frame_btn.pressed.connect(_on_reset_frame)
	bottom.add_child(_reset_frame_btn)
	_sync_studio_ui()


func _sync_studio_ui() -> void:
	if state.assignment.is_empty():
		return
	var a: Dictionary = state.assignment
	var ch: Dictionary = Data.CHAPTERS[int(a["chapter"])]
	_top_label.text = "%02d / 36  ·  CHAPTER %s  ·  %s" % [state.assignment_index + 1, str(ch["numeral"]), str(ch["title"]).to_upper()] if studio_mode == "normal" else "DAILY PROMPT  ·  %02d / 36" % (state.assignment_index + 1)
	_top_stars.text = "STARS %d / %d" % [meta.total_stars(), Data.total_stars()]
	_brief_title.text = str(a["title"])
	_brief_meta.text = ("%s  ·  %s" % [str(a["client"]), str(a["place"])]).to_upper()
	_brief_body.text = str(a["brief"])
	if str(a["lip"]).is_empty():
		_lip_label.visible = false
	else:
		_lip_label.visible = true
		_lip_label.text = "LIPS: “" + str(a["lip"]) + "”"
	# Lens buttons
	for i in range(_lens_buttons.size()):
		var b: Button = _lens_buttons[i]
		var selected: bool = state.focal_idx == i
		if selected:
			_style_button(b, _c_accent(), _c_inverse_text(), _c_accent().lightened(0.08), _c_accent(), 2, 8)
		else:
			_style_button(b, _c_card(), _c_ink(), _c_line(), _c_line(), 1, 8)
	# Focus buttons
	for i in range(_focus_buttons.size()):
		var fb: Button = _focus_buttons[i]
		var c: Color = Data.CANDIDATE_COLORS[i]
		if state.focus_idx == i:
			_style_button(fb, c, Color.WHITE, c.lightened(0.08), _c_ink() if _hc() else c.darkened(0.22), 2, 8)
		else:
			_style_button(fb, _c_card(), _c_ink(), _c_line(), c, 2, 8)
	# Moment button
	_moment_center.text = str(a["moments"][state.moment_idx]).to_upper() + "  ·  %d/3" % (state.moment_idx + 1)
	if _art != null:
		_art.queue_redraw()


func _on_frame_changed() -> void:
	pass


func _on_lens_pressed(index: int) -> void:
	if state.phase != "framing":
		return
	state.set_focal(index)
	_play_cue("focus")
	_sync_studio_ui()


func _on_focus_pressed(index: int) -> void:
	if state.phase != "framing":
		return
	state.set_focus(index)
	_play_cue("select")
	_sync_studio_ui()


func _on_moment_step(step: int) -> void:
	if state.phase != "framing":
		return
	state.set_moment(posmod(state.moment_idx + step, 3))
	_play_cue("select")
	_sync_studio_ui()


func _on_reset_frame() -> void:
	if state.phase != "framing":
		return
	state.set_frame_center(Vector2(0.5, 0.5))
	_play_cue("select")
	_sync_studio_ui()


func _on_studio_back() -> void:
	if studio_mode == "normal":
		_save_progress_snapshot()
		meta.save_file()
	_show_title()


func _on_capture() -> void:
	if state.phase != "framing":
		return
	var result: Dictionary = state.shoot()
	_play_cue("shutter")
	_show_review(result)


func _save_progress_snapshot() -> void:
	if state.finished:
		meta.clear_progress()
	else:
		meta.set_progress(state.snapshot())


# ---------------------------------------------------------------------------
# Review overlay
# ---------------------------------------------------------------------------

func _show_review(result: Dictionary) -> void:
	_clear_children(_overlay_root)
	var a: Dictionary = state.assignment
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.68)
	_full_rect(veil)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_root.add_child(veil)
	var center := CenterContainer.new()
	_full_rect(center)
	_overlay_root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 2, 16, 14, 12))
	var vw: float = get_viewport_rect().size.x
	panel.custom_minimum_size = Vector2(clampf(vw - 28.0, 280.0, 430.0), 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	var top := HBoxContainer.new()
	box.add_child(top)
	top.add_child(_label("CONTACT SHEET  ·  TAKE %d" % int(result.get("attempt", 1)), 9, _c_accent(), FONT_BOLD))
	top.add_child(_spacer(true, 0))
	top.add_child(_label("%02d / 36" % (state.assignment_index + 1), 9, _c_muted(), FONT_BOLD))
	_review_title = _label(str(a["title"]), 22, _c_ink(), FONT_BOLD, true)
	box.add_child(_review_title)
	box.add_child(_label(str(a["place"]).to_upper(), 9, _c_muted(), FONT_BOLD))
	_review_star_row = StarRow.new()
	_review_star_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_review_star_row)
	_review_star_row.set_stars(int(result.get("stars", 1)), 3, 22.0, _c_ochre(), _c_line(), _c_ink())
	_review_summary = _label(state.summary_text(result), 11, _c_ink(), FONT_SEMI, true)
	box.add_child(_review_summary)
	var checks_panel := PanelContainer.new()
	checks_panel.add_theme_stylebox_override("panel", _sb(_c_bg(), _c_line(), 1, 9, 9, 7))
	box.add_child(checks_panel)
	var checks_box := VBoxContainer.new()
	checks_box.add_theme_constant_override("separation", 5)
	checks_panel.add_child(checks_box)
	_review_checks = []
	for item in Data.check_copy(a, result):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 7)
		checks_box.add_child(row)
		var ok: bool = bool(item["ok"])
		var badge := _label("PASS" if ok else "MISS", 8, _c_pass() if ok else _c_miss(), FONT_BOLD)
		badge.custom_minimum_size = Vector2(30, 0)
		row.add_child(badge)
		var text_col := VBoxContainer.new()
		text_col.add_theme_constant_override("separation", -1)
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text_col)
		text_col.add_child(_label(str(item["label"]), 9, _c_ink(), FONT_BOLD))
		if not ok:
			text_col.add_child(_label(str(item["hint"]), 9, _c_muted(), FONT_REG, true))
		_review_checks.append({"row": row, "label": badge, "ok": ok})
	var note_panel := PanelContainer.new()
	note_panel.add_theme_stylebox_override("panel", _sb(_c_bg(), _c_ochre(), 1, 9, 9, 7))
	box.add_child(note_panel)
	var note_box := VBoxContainer.new()
	note_box.add_theme_constant_override("separation", 2)
	note_panel.add_child(note_box)
	note_box.add_child(_label("DIRECTOR'S NOTE", 8, _c_ochre(), FONT_BOLD))
	_review_note = _label(str(a["note"]), 10, _c_ink(), FONT_ITALIC, true)
	note_box.add_child(_review_note)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	_retake_btn = _button("RETAKE", 10, false, 42.0)
	_retake_btn.pressed.connect(_on_retake_pressed)
	buttons.add_child(_retake_btn)
	var keep_text := "KEEP SHOT"
	if studio_mode == "daily":
		keep_text = "KEEP DAILY SHOT"
	elif state.assignment_index >= Data.total_assignments() - 1:
		keep_text = "FILE THE LAST FRAME"
	elif Data.is_chapter_end(state.assignment_index):
		keep_text = "KEEP · NEXT CHAPTER"
	else:
		keep_text = "KEEP · NEXT BRIEF"
	_keep_btn = _button(keep_text, 10, true, 42.0)
	_keep_btn.pressed.connect(_on_keep_shot)
	buttons.add_child(_keep_btn)


func _on_retake_pressed() -> void:
	state.retake()
	_clear_children(_overlay_root)
	_sync_studio_ui()


func _on_keep_shot() -> void:
	if state.last_result.is_empty():
		return
	var result: Dictionary = state.last_result
	var stars := int(result.get("stars", 1))
	var a: Dictionary = state.assignment
	var id := str(a["id"])
	meta.record_star(id, stars)
	if studio_mode == "daily":
		meta.record_daily(_today_key(), state.assignment_index, stars)
		meta.save_file()
		daily_stars_last = stars
		daily_assignment_last = state.assignment_index
		_clear_children(_overlay_root)
		_show_daily_done(stars, state.assignment_index)
		return
	var old_index: int = state.assignment_index
	if old_index >= Data.total_assignments() - 1:
		meta.clear_progress()
		meta.save_file()
		state.finished = true
		_clear_children(_overlay_root)
		_play_cue("complete")
		_show_ending()
		return
	var chapter_break := Data.is_chapter_end(old_index)
	var outcome: String = state.advance()
	meta.set_progress(state.snapshot())
	meta.save_file()
	_clear_children(_overlay_root)
	if chapter_break:
		_play_cue("advance")
		_show_chapter_card(int(Data.assignment_at(state.assignment_index)["chapter"]), state.assignment_index)
	else:
		_play_cue("advance")
		_open_studio(state.assignment_index, "normal")


# ---------------------------------------------------------------------------
# Album / contact sheet
# ---------------------------------------------------------------------------

func _short(text: String, limit: int = 15) -> String:
	if text.length() <= limit:
		return text
	return text.substr(0, limit - 1).strip_edges() + "…"


func _star_text(n: int) -> String:
	var out := ""
	for i in range(3):
		out += "★" if i < n else "☆"
	return out


func _show_album() -> void:
	current_screen = "album"
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var bg := ColorRect.new()
	bg.color = _c_bg()
	_full_rect(bg)
	_screen_root.add_child(bg)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	root.add_child(header)
	_album_back_btn = _button("‹", 18, false, 32.0)
	_album_back_btn.custom_minimum_size = Vector2(36, 32)
	_album_back_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_album_back_btn.pressed.connect(_show_title)
	header.add_child(_album_back_btn)
	var title_col := VBoxContainer.new()
	title_col.add_theme_constant_override("separation", -1)
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_col)
	title_col.add_child(_label("CONTACT SHEET", 20, _c_ink(), FONT_BOLD))
	title_col.add_child(_label("SIX CHAPTERS  ·  THIRTY-SIX FRAMES", 8, _c_muted(), FONT_BOLD))
	var totals := VBoxContainer.new()
	totals.add_theme_constant_override("separation", -1)
	header.add_child(totals)
	totals.add_child(_label("%d / 36" % meta.completed_count(), 16, _c_accent(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT))
	totals.add_child(_label("%d / %d STARS" % [meta.total_stars(), Data.total_stars()], 8, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inner)
	for ch_idx in range(Data.CHAPTERS.size()):
		var ch: Dictionary = Data.CHAPTERS[ch_idx]
		var ch_head := HBoxContainer.new()
		ch_head.add_theme_constant_override("separation", 6)
		var chip := ColorRect.new()
		chip.color = ch["color"] if not _hc() else _c_accent()
		chip.custom_minimum_size = Vector2(8, 16)
		ch_head.add_child(chip)
		ch_head.add_child(_label("CHAPTER %s  ·  %s" % [str(ch["numeral"]), str(ch["title"]).to_upper()], 9, _c_muted(), FONT_BOLD))
		inner.add_child(ch_head)
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 7)
		grid.add_theme_constant_override("v_separation", 7)
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inner.add_child(grid)
		for idx in Data.chapter_range(ch_idx):
			var a: Dictionary = Data.assignment_at(idx)
			var best: int = meta.best_for(str(a["id"]))
			var b := Button.new()
			b.custom_minimum_size = Vector2(0, 72)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.focus_mode = Control.FOCUS_NONE
			b.add_theme_font_override("font", FONT_BOLD)
			b.add_theme_font_size_override("font_size", 8)
			if best > 0:
				b.text = "%02d  ·  %s\n%s" % [idx + 1, _star_text(best), _short(str(a["title"]), 16)]
				_style_button(b, _c_card(), _c_ink(), _c_line(), ch["color"] if not _hc() else _c_accent(), 2, 9)
			else:
				b.text = "%02d\n— LOCKED —" % (idx + 1)
				_style_button(b, Color(_c_card(), 0.55), _c_muted(), _c_line(), _c_line(), 1, 9)
			b.pressed.connect(func(): _show_album_detail(idx))
			grid.add_child(b)
		inner.add_child(_spacer(false, 4))
	if _album_grid == null:
		pass
	# Keep a direct reference to the last grid for tests/capture; all 36 buttons live under inner.
	_album_grid = inner


func _show_album_detail(index: int) -> void:
	var a: Dictionary = Data.assignment_at(index)
	var best: int = meta.best_for(str(a["id"]))
	_clear_children(_overlay_root)
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.62)
	_full_rect(veil)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_root.add_child(veil)
	var center := CenterContainer.new()
	_full_rect(center)
	_overlay_root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 2, 14, 14, 12))
	panel.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x - 32.0, 280.0, 420.0), 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	box.add_child(_label("FRAME %02d / 36  ·  %s" % [index + 1, str(Data.CHAPTERS[int(a["chapter"])]["title"]).to_upper()], 9, _c_accent(), FONT_BOLD))
	box.add_child(_label(str(a["title"]), 22, _c_ink(), FONT_BOLD, true))
	box.add_child(_label(str(a["place"]).to_upper(), 9, _c_muted(), FONT_BOLD))
	if best > 0:
		var sr = StarRow.new()
		sr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(sr)
		sr.set_stars(best, 3, 19.0, _c_ochre(), _c_line(), _c_ink())
		box.add_child(_label("“" + str(a["caption"]) + "”", 15, _c_ink(), FONT_ITALIC, true))
		box.add_child(_label("BRIEF", 8, _c_muted(), FONT_BOLD))
		box.add_child(_label(str(a["brief"]), 10, _c_ink(), FONT_REG, true))
		box.add_child(_label("DIRECTOR'S NOTE", 8, _c_muted(), FONT_BOLD))
		box.add_child(_label(str(a["note"]), 10, _c_ink(), FONT_ITALIC, true))
	else:
		box.add_child(_label("This frame is still blank.", 15, _c_ink(), FONT_SEMI, true))
		box.add_child(_label("Visit brief %02d to take it. Every first shot earns at least one star." % (index + 1), 10, _c_muted(), FONT_REG, true))
	_modal_close_btn = _button("CLOSE", 10, true, 40.0)
	_modal_close_btn.pressed.connect(_clear_overlay)
	box.add_child(_modal_close_btn)


# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------

func _show_settings() -> void:
	current_screen = "settings"
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var bg := ColorRect.new()
	bg.color = _c_bg()
	_full_rect(bg)
	_screen_root.add_child(bg)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	root.add_child(header)
	_settings_back_btn = _button("‹", 18, false, 32.0)
	_settings_back_btn.custom_minimum_size = Vector2(36, 32)
	_settings_back_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_settings_back_btn.pressed.connect(_show_title)
	header.add_child(_settings_back_btn)
	var hcol := VBoxContainer.new()
	hcol.add_theme_constant_override("separation", -1)
	hcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(hcol)
	hcol.add_child(_label("SETTINGS", 20, _c_ink(), FONT_BOLD))
	hcol.add_child(_label("THE GALLERY, YOUR WAY", 8, _c_muted(), FONT_BOLD))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 9)
	scroll.add_child(inner)
	_settings_toggle_buttons = []
	var toggles := [
		["sound", "SOUND", "Short shutter and focus cues. Game is fully playable muted."],
		["high_contrast", "HIGH CONTRAST", "Dark gallery, bold borders, brighter frame and labels."],
		["reduce_motion", "REDUCE MOTION", "Stops the slow scan line and title iris drift."],
	]
	for item in toggles:
		var key: String = item[0]
		var on: bool = bool(meta.settings.get(key, false))
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _panel_style(true, 10))
		inner.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		panel.add_child(row)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		col.add_child(_label(str(item[1]), 11, _c_ink(), FONT_BOLD))
		col.add_child(_label(str(item[2]), 9, _c_muted(), FONT_REG, true))
		var tb := _button("ON" if on else "OFF", 10, on, 36.0)
		tb.custom_minimum_size = Vector2(70, 36)
		tb.size_flags_horizontal = Control.SIZE_SHRINK_END
		tb.pressed.connect(func(): _on_toggle_setting(key))
		row.add_child(tb)
		_settings_toggle_buttons.append(tb)
	var about := PanelContainer.new()
	about.add_theme_stylebox_override("panel", _panel_style(true, 10))
	inner.add_child(about)
	var abox := VBoxContainer.new()
	abox.add_theme_constant_override("separation", 5)
	about.add_child(abox)
	abox.add_child(_label("ABOUT", 9, _c_accent(), FONT_BOLD))
	abox.add_child(_label("Echoes: Silent Lens", 14, _c_ink(), FONT_BOLD))
	abox.add_child(_label(VERSION_LINE, 9, _c_muted(), FONT_BOLD))
	abox.add_child(_label("Based on the novel “The Silent Lens” in the Solitude in Company series. © 2026", 10, _c_ink(), FONT_ITALIC, true))
	abox.add_child(_label("All scenes are fictional illustrations drawn in-engine. The game never opens the camera, never connects to the network, and collects no data. Every progress file stays on this device.", 10, _c_muted(), FONT_REG, true))
	abox.add_child(_label("Made for iPhone and iPad. English only. Paid up front; no ads, no in-app purchases, no subscriptions.", 10, _c_muted(), FONT_REG, true))
	var reset_btn := _button("RESET ALL PROGRESS", 10, false, 40.0)
	_style_button(reset_btn, _c_card(), _c_warm(), _c_line(), _c_warm(), 1, 10)
	reset_btn.pressed.connect(_show_reset_confirm)
	inner.add_child(reset_btn)


func _on_toggle_setting(key: String) -> void:
	meta.set_setting(key, not bool(meta.settings.get(key, false)))
	meta.save_file()
	if key == "sound" and bool(meta.settings.get("sound", true)):
		_play_cue("select")
	_rebuild_ui()


func _show_reset_confirm() -> void:
	_clear_children(_overlay_root)
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.62)
	_full_rect(veil)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_root.add_child(veil)
	var center := CenterContainer.new()
	_full_rect(center)
	_overlay_root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 2, 14, 14, 12))
	panel.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x - 40.0, 270.0, 400.0), 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	_modal_title = _label("Reset everything?", 20, _c_ink(), FONT_BOLD, true)
	box.add_child(_modal_title)
	_modal_body = _label("All 36 frames, stars and saved progress will be cleared. Settings stay as they are. This cannot be undone.", 11, _c_muted(), FONT_REG, true)
	box.add_child(_modal_body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	_modal_secondary_btn = _button("CANCEL", 10, false, 40.0)
	_modal_secondary_btn.pressed.connect(_clear_overlay)
	row.add_child(_modal_secondary_btn)
	_modal_primary_btn = _button("RESET", 10, true, 40.0)
	_modal_primary_btn.pressed.connect(_on_confirm_reset)
	row.add_child(_modal_primary_btn)


func _on_confirm_reset() -> void:
	meta.reset_progress()
	meta.save_file()
	_clear_children(_overlay_root)
	_show_title()


func _show_tips_modal() -> void:
	_clear_children(_overlay_root)
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.62)
	_full_rect(veil)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_root.add_child(veil)
	var center := CenterContainer.new()
	_full_rect(center)
	_overlay_root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 2, 14, 14, 12))
	panel.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x - 36.0, 278.0, 420.0), 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	_modal_title = _label("How to take the frame", 19, _c_ink(), FONT_BOLD, true)
	box.add_child(_modal_title)
	var lines := [
		"1  READ THE BRIEF. The color-and-shape tag names your subject. The lens and gesture clues are in the same card.",
		"2  DRAG THE VIEWFINDER. Center it on the matching figure in the live view. Use RESET to recenter.",
		"3  PICK A LENS. 35mm is wide, 50mm is medium, 85mm is a tight portrait.",
		"4  CHOOSE FOCUS. Tap the candidate tag that matches the brief.",
		"5  PICK A MOMENT. Step through the three gesture beats and choose the one the brief describes.",
		"6  PRESS CAPTURE. Every shot earns at least one star. RETAKE as often as you like; only your best take is kept.",
	]
	for line in lines:
		box.add_child(_label(line, 10, _c_ink(), FONT_REG, true))
	_modal_close_btn = _button("GOT IT", 10, true, 40.0)
	_modal_close_btn.pressed.connect(_clear_overlay)
	box.add_child(_modal_close_btn)


func _clear_overlay() -> void:
	_clear_children(_overlay_root)


# ---------------------------------------------------------------------------
# Endings / daily done
# ---------------------------------------------------------------------------

func _master_count() -> int:
	var n := 0
	for i in range(Data.total_assignments()):
		if meta.best_for(str(Data.assignment_at(i)["id"])) >= 3:
			n += 1
	return n


func _show_ending() -> void:
	current_screen = "ending"
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var bg := ColorRect.new()
	bg.color = Color("#1f2a44") if not _hc() else _c_bg()
	_full_rect(bg)
	_screen_root.add_child(bg)
	var glow := ColorRect.new()
	glow.color = Color("#2e5eaa") if not _hc() else _c_accent()
	glow.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	glow.custom_minimum_size = Vector2(160, 6)
	glow.offset_left = -160
	glow.offset_bottom = 6
	_screen_root.add_child(glow)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_bottom", 24)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	var ink: Color = _c_ink() if _hc() else Color("#fff8ec")
	var muted: Color = _c_muted() if _hc() else Color("#cdd6e6")
	var accent: Color = _c_accent() if _hc() else Color("#f0b45a")
	root.add_child(_label("ALL 36 BRIEFS FILED", 10, accent, FONT_BOLD))
	_ending_title_label = _label("THE CITY\nSAW YOU BACK", 36, ink, FONT_BOLD, true)
	root.add_child(_ending_title_label)
	var rule := ColorRect.new()
	rule.color = accent
	rule.custom_minimum_size = Vector2(54, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(rule)
	_ending_body_label = _label("The gallery is full. Every empty chair, every lifted hand, every quiet window has a frame. Nadia's last show has one picture nobody commissioned: yours.", 13, muted, FONT_REG, true)
	root.add_child(_ending_body_label)
	root.add_child(_spacer(true))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _sb(_c_card() if _hc() else Color("#f8f1e4"), Color(accent, 0.5), 1, 14, 14, 13))
	root.add_child(card)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 18)
	card.add_child(stats)
	var c1 := VBoxContainer.new()
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(c1)
	c1.add_child(_label("FRAMES FILED", 8, _c_muted() if _hc() else Color("#6f675e"), FONT_BOLD))
	c1.add_child(_label("%d / 36" % meta.completed_count(), 22, _c_ink() if _hc() else Color("#232329"), FONT_BOLD))
	var c2 := VBoxContainer.new()
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(c2)
	c2.add_child(_label("MASTER FRAMES", 8, _c_muted() if _hc() else Color("#6f675e"), FONT_BOLD))
	c2.add_child(_label("%d / 36" % _master_count(), 22, _c_ink() if _hc() else Color("#232329"), FONT_BOLD))
	var c3 := VBoxContainer.new()
	c3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(c3)
	c3.add_child(_label("TOTAL STARS", 8, _c_muted() if _hc() else Color("#6f675e"), FONT_BOLD))
	_ending_stars_label = _label("%d / 108" % meta.total_stars(), 22, _c_ink() if _hc() else Color("#232329"), FONT_BOLD)
	c3.add_child(_ending_stars_label)
	var sr = StarRow.new()
	sr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root.add_child(sr)
	var overall := 3 if meta.total_stars() >= 100 else (2 if meta.total_stars() >= 70 else 1)
	sr.set_stars(overall, 3, 22.0, _c_ochre() if _hc() else Color("#f0b45a"), Color(muted, 0.45), Color("#ffffff") if not _hc() else _c_ink())
	root.add_child(_spacer(false, 6))
	_ending_album_btn = _button("OPEN CONTACT SHEET", 11, true, 46.0)
	_ending_album_btn.pressed.connect(_show_album)
	root.add_child(_ending_album_btn)
	_ending_title_btn = _button("BACK TO TITLE", 11, false, 42.0)
	_style_button(_ending_title_btn, Color("#ffffff") if not _hc() else _c_card(), _c_ink() if _hc() else Color("#232329"), Color("#f2eadc") if not _hc() else _c_line(), Color(accent, 0.4), 1, 10)
	_ending_title_btn.pressed.connect(_show_title)
	root.add_child(_ending_title_btn)


func _show_daily_done(stars: int, assignment_index: int) -> void:
	current_screen = "daily_done"
	daily_stars_last = stars
	daily_assignment_last = assignment_index
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	var a: Dictionary = Data.assignment_at(assignment_index)
	var bg := ColorRect.new()
	bg.color = _c_bg()
	_full_rect(bg)
	_screen_root.add_child(bg)
	var margin := MarginContainer.new()
	_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 26)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	root.add_child(_label("DAILY PROMPT  ·  FILED TODAY", 10, _c_accent(), FONT_BOLD))
	root.add_child(_label("ONE SHOT\nA DAY", 34, _c_ink(), FONT_BOLD, true))
	var rule := ColorRect.new()
	rule.color = _c_warm()
	rule.custom_minimum_size = Vector2(48, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(rule)
	root.add_child(_label(str(a["title"]), 24, _c_ink(), FONT_BOLD, true))
	root.add_child(_label("“" + str(a["caption"]) + "”", 14, _c_muted(), FONT_ITALIC, true))
	var sr = StarRow.new()
	sr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root.add_child(sr)
	sr.set_stars(stars, 3, 24.0, _c_ochre(), _c_line(), _c_ink())
	root.add_child(_label(str(a["note"]), 11, _c_ink(), FONT_REG, true))
	root.add_child(_spacer(true))
	_ending_album_btn = _button("OPEN CONTACT SHEET", 11, true, 44.0)
	_ending_album_btn.pressed.connect(_show_album)
	root.add_child(_ending_album_btn)
	_ending_title_btn = _button("BACK TO TITLE", 11, false, 42.0)
	_ending_title_btn.pressed.connect(_show_title)
	root.add_child(_ending_title_btn)


# ---------------------------------------------------------------------------
# Navigation / daily helpers
# ---------------------------------------------------------------------------

func _today_key() -> String:
	return Time.get_date_string_from_system()


func _on_start_pressed() -> void:
	if meta.progress is Dictionary and meta.progress.has("assignment_index"):
		state.restore(meta.progress)
		_open_studio(state.assignment_index, "normal")
		return
	state.setup(0)
	_show_chapter_card(0, 0)


func _on_daily_pressed() -> void:
	var day_key := _today_key()
	var idx: int = Data.daily_index(day_key)
	if meta.daily_done_on(day_key):
		# Allow a replay for a better daily stamp, starting from the same seed.
		idx = clampi(int(meta.daily.get("assignment_index", idx)), 0, Data.total_assignments() - 1)
	_open_studio(idx, "daily")