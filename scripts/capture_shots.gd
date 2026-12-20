extends SceneTree

# Deterministic screenshot driver for Echoes: Silent Lens.
# Usage: SILENT_LENS_SHOT_DIR=... xvfb-run ... godot --path . --resolution 720x1280 ... -s res://scripts/capture_shots.gd -- --capture

var main
var out_dir: String = ""
var shot_count: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _run() -> void:
	out_dir = OS.get_environment("SILENT_LENS_SHOT_DIR")
	if out_dir.is_empty():
		out_dir = ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var save_path := "user://capture_silent_lens_save.json"
	var abs_save := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	OS.set_environment("SILENT_LENS_SAVE", save_path)
	var scene = load("res://scenes/Studio.tscn").instantiate()
	main = scene
	get_root().add_child(scene)
	await _frames(4)
	main.meta.set_setting("sound", false)
	main.meta.set_setting("reduce_motion", true)
	main.meta.set_setting("high_contrast", false)
	main._rebuild_ui()
	await _frames(3)

	await _shot("01_title.png")

	# High-contrast title, then restore.
	main.meta.set_setting("high_contrast", true)
	main._rebuild_ui()
	await _frames(2)
	await _shot("02_title_high_contrast.png")
	main.meta.set_setting("high_contrast", false)
	main._rebuild_ui()
	await _frames(2)

	main._show_chapter_card(0, 0)
	await _frames(2)
	await _shot("03_chapter1_card.png")

	# c1s1 default wide viewfinder and the composed version.
	main._open_studio(0, "normal")
	await _frames(2)
	await _shot("04_brief1_default_wide.png")
	await _solve_with_ui(0)
	await _shot("05_brief1_framed.png")
	main._capture_btn.pressed.emit()
	await _frames(2)
	await _shot("06_brief1_review_perfect.png")
	main._keep_btn.pressed.emit()
	await _frames(3)

	main._show_album()
	await _frames(2)
	await _shot("07_contact_sheet_one_frame.png")

	main._show_chapter_card(1, 6)
	await _frames(2)
	await _shot("08_chapter2_card.png")

	# c2s2 cafe, then a partial two-star review.
	main._open_studio(7, "normal")
	await _frames(2)
	await _solve_with_ui(7)
	await _shot("09_brief8_cafe_framed.png")
	await _open_without_capture(7)
	main._on_lens_pressed(int(main.state.assignment["focal_idx"]))
	main._on_focus_pressed(int(main.state.assignment["focus_idx"]))
	var target_m: int = int(main.state.assignment["moment_idx"])
	var guard := 0
	while main.state.moment_idx == target_m and guard < 4:
		main._on_moment_step(1)
		guard += 1
	main.state.set_frame_center(Vector2(0.28, 0.77))
	main._art.queue_redraw()
	main._sync_studio_ui()
	await _frames(2)
	main._capture_btn.pressed.emit()
	await _frames(2)
	await _shot("10_brief8_review_two_stars.png")
	main._on_retake_pressed()
	await _frames(1)

	# c3s2 doorway.
	main._open_studio(13, "normal")
	await _frames(2)
	await _solve_with_ui(13)
	await _shot("11_brief14_doorway_framed.png")
	main._capture_btn.pressed.emit()
	await _frames(2)
	await _shot("12_brief14_review_perfect.png")
	main._clear_overlay()

	main._show_chapter_card(3, 18)
	await _frames(2)
	await _shot("13_chapter4_card.png")

	# c4s1 market, c5s2 bridge.
	main._open_studio(18, "normal")
	await _frames(2)
	await _solve_with_ui(18)
	await _shot("14_brief19_market_framed.png")
	main._open_studio(26, "normal")
	await _frames(2)
	await _solve_with_ui(26)
	await _shot("15_brief27_bridge_framed.png")
	main._capture_btn.pressed.emit()
	await _frames(2)
	await _shot("16_brief27_review_perfect.png")
	main._clear_overlay()

	main._show_chapter_card(5, 30)
	await _frames(2)
	await _shot("17_chapter6_card.png")

	# Gallery interior, final rooftop frame, ending.
	main._open_studio(32, "normal")
	await _frames(2)
	await _solve_with_ui(32)
	await _shot("18_brief33_gallery_framed.png")
	main._open_studio(35, "normal")
	await _frames(2)
	await _solve_with_ui(35)
	await _shot("19_brief36_last_frame_framed.png")
	main._capture_btn.pressed.emit()
	await _frames(2)
	await _shot("20_brief36_review_perfect.png")
	main._clear_overlay()

	# Populate a plausible completed gallery for the ending screen.
	for i in range(main.Data.total_assignments()):
		var a: Dictionary = main.Data.assignment_at(i)
		main.meta.best_stars[str(a["id"])] = 3
		if not main.meta.completed.has(str(a["id"])):
			main.meta.completed.append(str(a["id"]))
	main._show_ending()
	await _frames(2)
	await _shot("21_ending_master_gallery.png")

	main._show_settings()
	await _frames(2)
	await _shot("22_settings.png")

	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	print("CAPTURE DONE %d shots in %s" % [shot_count, out_dir])
	quit(0)


func _open_without_capture(index: int) -> void:
	main._open_studio(index, "normal")
	await _frames(2)


func _solve_with_ui(index: int) -> void:
	var a: Dictionary = main.state.assignment
	main._on_lens_pressed(int(a["focal_idx"]))
	main._on_focus_pressed(int(a["focus_idx"]))
	var target_m: int = int(a["moment_idx"])
	var guard := 0
	while main.state.moment_idx != target_m and guard < 4:
		main._on_moment_step(1)
		guard += 1
	var target_pos: Vector2 = a["positions"][int(a["focus_idx"])]
	main.state.set_frame_center(target_pos)
	main._art.queue_redraw()
	main._sync_studio_ui()
	await _frames(2)


func _shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	var path := out_dir.path_join(filename)
	var err := img.save_png(path)
	if err != OK:
		push_error("failed to save " + path)
	else:
		shot_count += 1
		print("shot", filename, img.get_width(), "x", img.get_height())