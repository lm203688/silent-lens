extends SceneTree

# Real-scene playthrough of Echoes: Silent Lens through all 36 briefs, chapter breaks,
# retake, contact sheet, daily prompt, settings and ending — driven through real controls.

const Data = preload("res://scripts/data.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks: int = 0
var fails: int = 0
var main
var save_path: String = "user://test_playthrough_silent_save.json"


func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		push_error("FAIL: " + msg)


func _initialize() -> void:
	call_deferred("_run")


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _run() -> void:
	var abs_save := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	OS.set_environment("SILENT_LENS_SAVE", save_path)
	var scene = load("res://scenes/Studio.tscn").instantiate()
	main = scene
	get_root().add_child(scene)
	await _frames(4)
	check(main.current_screen == "title", "boots to title")
	check(main.meta.total_stars() == 0, "fresh save empty")
	check(main._start_btn.text == "START THE BRIEFS", "fresh start label")
	check(main._daily_btn != null and main._album_btn != null and main._settings_btn != null, "title menu present")

	main._start_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "chapter", "start opens chapter card")
	check(main.card_chapter == 0 and main.card_next_index == 0, "chapter 1 card first")
	check(main._chapter_open_btn != null, "chapter open button present")
	main._chapter_open_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "studio", "chapter opens studio")
	check(main.state.assignment_index == 0, "starts brief 1")
	check(main.state.phase == "framing", "starts framing")

	for i in range(Data.total_assignments()):
		var a: Dictionary = Data.assignment_at(i)
		check(main.current_screen == "studio", "studio at %d" % i)
		check(main.state.assignment_index == i, "index at %d" % i)
		check(main._brief_title.text == str(a["title"]), "brief title shown at %d" % i)
		check(main._brief_body.text == str(a["brief"]), "brief body shown at %d" % i)
		if str(a["lip"]).is_empty():
			check(not main._lip_label.visible, "no lip line at %d" % i)
		else:
			check(main._lip_label.visible and main._lip_label.text.contains(str(a["lip"])), "lip line shown at %d" % i)

		# Real retake path on the second brief.
		if i == 1:
			main._on_lens_pressed((int(a["focal_idx"]) + 1) % 3)
			main._on_focus_pressed((int(a["focus_idx"]) + 1) % 3)
			main._on_moment_step(1)
			main.state.set_frame_center(Vector2(0.5, 0.5))
			if main.state.frame_center.distance_to(a["positions"][int(a["focus_idx"])]) <= 0.20:
				main.state.set_frame_center(Vector2(0.01, 0.01))
			main._art.queue_redraw()
			main._sync_studio_ui()
			main._capture_btn.pressed.emit()
			await _frames(1)
			check(main._review_star_row.stars >= 1 and main._review_star_row.stars <= 2, "partial take gets 1-2 stars")
			check(main._retake_btn != null, "retake offered")
			main._retake_btn.pressed.emit()
			await _frames(1)
			check(main.state.phase == "framing", "retake returns to framing")
			check(main._overlay_root.get_child_count() == 0, "retake clears overlay")

		# Real lens, focus and moment controls.
		main._lens_buttons[int(a["focal_idx"])].pressed.emit()
		main._focus_buttons[int(a["focus_idx"])].pressed.emit()
		var guard := 0
		while main.state.moment_idx != int(a["moment_idx"]) and guard < 4:
			main._moment_next.pressed.emit()
			guard += 1
		check(main.state.focal_idx == int(a["focal_idx"]), "lens button sets focal at %d" % i)
		check(main.state.focus_idx == int(a["focus_idx"]), "focus button sets subject at %d" % i)
		check(main.state.moment_idx == int(a["moment_idx"]), "moment control cycles target at %d" % i)
		check(main._moment_center.text.contains(str(a["moments"][int(a["moment_idx"])]).to_upper()), "moment label updates at %d" % i)

		# Real drag gesture on the viewfinder (mouse events, same path as touch).
		var drag_target: Vector2 = a["positions"][int(a["focus_idx"])]
		_drag_frame_to(drag_target)
		await _frames(1)
		var fsize: Vector2 = main.state.frame_size()
		var reachable := Vector2(
			clampf(drag_target.x, fsize.x * 0.5, 1.0 - fsize.x * 0.5),
			clampf(drag_target.y, fsize.y * 0.5, 1.0 - fsize.y * 0.5)
		)
		check(main.state.frame_center.distance_to(reachable) < 0.025, "drag places viewfinder at %d" % i)
		check(main.state.frame_center.distance_to(drag_target) <= 0.20, "viewfinder reaches target tolerance at %d" % i)

		main._capture_btn.pressed.emit()
		await _frames(1)
		check(main._review_star_row.stars == 3, "perfect review 3 stars at %d" % i)
		check(main._review_checks.size() == 4, "four checks at %d" % i)
		var all_ok := true
		for row in main._review_checks:
			if not bool(row["ok"]) or str(row["label"].text) != "PASS":
				all_ok = false
		check(all_ok, "all four pass labels at %d" % i)
		check(main._review_title.text == str(a["title"]), "review title at %d" % i)
		check(not main._review_note.text.is_empty(), "director note at %d" % i)
		check(main._keep_btn.text.length() > 0, "keep button label at %d" % i)

		main._keep_btn.pressed.emit()
		await _frames(2)
		check(main.meta.best_for(str(a["id"])) == 3, "star saved at %d" % i)
		check(main.meta.is_completed(str(a["id"])), "completed saved at %d" % i)
		if i < Data.total_assignments() - 1:
			if Data.is_chapter_end(i):
				var next_idx := i + 1
				check(main.current_screen == "chapter", "chapter break card at %d" % i)
				check(main.card_chapter == int(Data.assignment_at(next_idx)["chapter"]), "next chapter card index")
				check(main.card_next_index == next_idx, "next chapter card brief")
				if i == 5:
					var saved = MetaState.new(save_path)
					check(int(saved.progress.get("assignment_index", -1)) == 6, "chapter-break progress saved")
					check(saved.completed_count() == 6 and saved.total_stars() == 18, "chapter one save totals")
				main._chapter_open_btn.pressed.emit()
				await _frames(2)
			check(main.current_screen == "studio", "next studio at %d" % i)
			check(main.state.assignment_index == i + 1, "advanced to brief %d" % (i + 2))
			check(main.state.phase == "framing", "new brief starts framing")
		else:
			check(main.current_screen == "ending", "final brief opens ending")
			check(main.meta.completed_count() == 36, "all 36 completed")
			check(main.meta.total_stars() == 108, "all 108 stars")
			check(main._ending_title_label.text.contains("SAW YOU BACK"), "ending title")
			check(main._ending_stars_label.text == "108 / 108", "ending star total")
			check(main._ending_album_btn != null and main._ending_title_btn != null, "ending buttons")

	# Album after finishing: 36 unlocked buttons, detail overlay.
	main._ending_album_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "album", "album opens from ending")
	var album_buttons := _collect_buttons(main._album_grid)
	check(album_buttons.size() == 36, "album has 36 frame buttons")
	var all_unlocked := true
	for b in album_buttons:
		if str(b.text).contains("LOCKED"):
			all_unlocked = false
	check(all_unlocked, "all frames unlocked after playthrough")
	album_buttons[0].pressed.emit()
	await _frames(1)
	check(main._modal_close_btn != null, "album detail opens")
	check(main._overlay_root.get_child_count() > 0, "album detail overlay visible")
	main._modal_close_btn.pressed.emit()
	await _frames(1)
	check(main._overlay_root.get_child_count() == 0, "album detail closes")
	main._album_back_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "title", "album back returns to title")
	check(main._album_btn.text.contains("36 / 36"), "title album count updated")
	check(main._start_btn.text == "START THE BRIEFS", "completed run clears progress")

	# Daily prompt uses deterministic local-date assignment and records a daily stamp.
	var today: String = main._today_key()
	var expected_daily: int = Data.daily_index(today)
	main._daily_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "studio", "daily opens studio")
	check(main.studio_mode == "daily", "daily mode flag")
	check(main.state.assignment_index == expected_daily, "daily assignment seed matches date")
	check(main._top_label.text.contains("DAILY PROMPT"), "daily HUD label")
	await _solve_current()
	main._capture_btn.pressed.emit()
	await _frames(1)
	check(main._review_star_row.stars == 3, "daily perfect take")
	check(main._keep_btn.text == "KEEP DAILY SHOT", "daily keep label")
	main._keep_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "daily_done", "daily done screen")
	check(main.meta.daily_done_on(today), "daily completion recorded")
	check(int(main.meta.daily.get("stars", 0)) == 3, "daily star saved")
	main._ending_title_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "title", "daily back to title")
	check(main._daily_btn.text.contains("FILED TODAY"), "title daily stamp updated")

	# Settings and accessibility toggles rebuild the UI without losing state.
	main._settings_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "settings", "settings opens")
	check(main._settings_toggle_buttons.size() == 3, "three setting toggles")
	check(main._settings_toggle_buttons[1].text == "OFF", "high contrast starts off")
	main._settings_toggle_buttons[1].pressed.emit()
	await _frames(2)
	check(main.current_screen == "settings", "high contrast rebuild stays on settings")
	check(bool(main.meta.settings["high_contrast"]) == true, "high contrast persisted")
	check(main._settings_toggle_buttons[1].text == "ON", "high contrast button updates")
	check(main._c_bg().v < 0.2, "high contrast background is dark")
	main._settings_toggle_buttons[1].pressed.emit()
	await _frames(2)
	check(bool(main.meta.settings["high_contrast"]) == false, "high contrast toggles back")
	main._settings_toggle_buttons[2].pressed.emit()
	await _frames(2)
	check(bool(main.meta.settings["reduce_motion"]) == true, "reduce motion toggles")
	main._settings_toggle_buttons[2].pressed.emit()
	await _frames(2)
	check(bool(main.meta.settings["reduce_motion"]) == false, "reduce motion toggles back")
	check(main._settings_back_btn != null, "settings back present")
	main._settings_back_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "title", "settings back to title")
	# Persistence after reload: a fresh MetaState sees the finished album and settings.
	var final_meta = MetaState.new(save_path)
	check(final_meta.completed_count() == 36 and final_meta.total_stars() == 108, "final save reload totals")
	check(final_meta.daily_done_on(today), "daily stamp survives reload")
	check(final_meta.best_for("c6s6") == 3, "last frame saved")

	if main != null:
		if main._audio_player != null:
			main._audio_player.stop()
		get_root().remove_child(main)
		main.free()
		main = null
	await _frames(1)
	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	if fails == 0:
		print("PLAYTHROUGH PASS %d checks, 0 failures" % checks)
	else:
		print("PLAYTHROUGH FAIL %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _drag_frame_to(target: Vector2) -> void:
	var art_size: Vector2 = main._art.size
	var start_local: Vector2 = main.state.frame_center * art_size
	var end_local: Vector2 = target * art_size
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = start_local
	main._art._gui_input(press)
	var motion := InputEventMouseMotion.new()
	motion.position = end_local
	main._art._gui_input(motion)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = end_local
	main._art._gui_input(release)


func _solve_current() -> void:
	var a: Dictionary = main.state.assignment
	main._on_lens_pressed(int(a["focal_idx"]))
	main._on_focus_pressed(int(a["focus_idx"]))
	var guard := 0
	while main.state.moment_idx != int(a["moment_idx"]) and guard < 4:
		main._moment_next.pressed.emit()
		guard += 1
	_drag_frame_to(a["positions"][int(a["focus_idx"])])
	await _frames(1)


func _collect_buttons(node: Node) -> Array:
	var out: Array = []
	for c in node.get_children():
		if c is Button:
			out.append(c)
		out.append_array(_collect_buttons(c))
	return out