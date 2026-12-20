extends SceneTree

# Pure rules, copy and persistence checks for Echoes: Silent Lens.

const Data = preload("res://scripts/data.gd")
const LensState = preload("res://scripts/lens_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks: int = 0
var fails: int = 0


func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		push_error("FAIL: " + msg)


func _initialize() -> void:
	test_data()
	test_state_and_grading()
	test_meta_and_daily()
	if fails == 0:
		print("RULES PASS %d checks, 0 failures" % checks)
	else:
		print("RULES FAIL %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.ASSIGNMENTS.size() == 36, "36 assignments")
	check(Data.total_assignments() == 36, "total_assignments is 36")
	check(Data.total_stars() == 108, "total stars 108")
	var ids := {}
	var titles := {}
	var captions := {}
	var chapter_counts := [0, 0, 0, 0, 0, 0]
	var layout_used := {}
	for i in range(Data.ASSIGNMENTS.size()):
		var a: Dictionary = Data.ASSIGNMENTS[i]
		for key in ["id", "title", "place", "client", "brief", "kind", "note", "caption"]:
			check(a.has(key) and str(a[key]).length() > 0, "%s has %s" % [a.get("id", "?"), key])
		check(not ids.has(a["id"]), "unique id " + str(a["id"]))
		ids[a["id"]] = true
		check(not titles.has(a["title"]), "unique title " + str(a["title"]))
		titles[a["title"]] = true
		check(not captions.has(a["caption"]), "unique caption " + str(a["caption"]))
		captions[a["caption"]] = true
		var ch := int(a["chapter"])
		check(ch >= 0 and ch < 6, "chapter index range " + str(a["id"]))
		chapter_counts[ch] += 1
		check(a["candidates"] is Array and a["candidates"].size() == 3, "three candidates " + str(a["id"]))
		check(a["moments"] is Array and a["moments"].size() == 3, "three moments " + str(a["id"]))
		check(a["positions"] is Array and a["positions"].size() == 3, "three positions " + str(a["id"]))
		var p0: Vector2 = a["positions"][0]
		var p1: Vector2 = a["positions"][1]
		var p2: Vector2 = a["positions"][2]
		check(p0.distance_to(p1) > 0.15 and p0.distance_to(p2) > 0.15 and p1.distance_to(p2) > 0.15, "candidate positions separated " + str(a["id"]))
		for p in a["positions"]:
			check(p.x >= 0.0 and p.x <= 1.0 and p.y >= 0.0 and p.y <= 1.0, "position normalized " + str(a["id"]))
		check(int(a["focal_idx"]) >= 0 and int(a["focal_idx"]) <= 2, "focal index range " + str(a["id"]))
		check(int(a["focal"]) == Data.FOCALS[int(a["focal_idx"])], "focal matches index " + str(a["id"]))
		check(int(a["focus_idx"]) >= 0 and int(a["focus_idx"]) <= 2, "focus index range " + str(a["id"]))
		check(int(a["moment_idx"]) >= 0 and int(a["moment_idx"]) <= 2, "moment index range " + str(a["id"]))
		layout_used[int(a["layout"])] = true
		# Brief must point to the same lens, color and shape as the answer key.
		var brief_l: String = str(a["brief"]).to_lower()
		var colors := ["brick-red", "ochre", "cobalt"]
		var shapes := ["triangle", "circle", "square"]
		check(brief_l.contains(str(int(a["focal"])) + "mm"), "brief mentions target lens " + str(a["id"]))
		check(brief_l.contains(colors[int(a["focus_idx"])]), "brief mentions target color " + str(a["id"]))
		check(brief_l.contains(shapes[int(a["focus_idx"])]), "brief mentions target shape " + str(a["id"]))
		# All release copy is English/ASCII; no stray localisation or control chars.
		for s in _collect_strings(a):
			var ascii_only := true
			for j in range(s.length()):
				if s.unicode_at(j) > 126 or s.unicode_at(j) < 32:
					ascii_only = false
					break
			check(ascii_only, "ASCII English copy in %s: %s" % [a["id"], s])
	for ch in range(6):
		check(chapter_counts[ch] == 6, "chapter %d has six briefs" % (ch + 1))
	check(layout_used.size() == 8, "all eight candidate layouts used")
	for i in range(Data.ASSIGNMENTS.size() - 1):
		if int(Data.assignment_at(i)["chapter"]) != int(Data.assignment_at(i + 1)["chapter"]):
			check(Data.is_chapter_end(i), "chapter end detected at %d" % i)
			check(Data.is_chapter_start(i + 1), "chapter start detected at %d" % (i + 1))
		else:
			check(not Data.is_chapter_end(i), "not chapter end at %d" % i)
			check(not Data.is_chapter_start(i + 1), "not chapter start at %d" % (i + 1))
	check(Data.chapter_range(0).size() == 6 and int(Data.chapter_range(0)[0]) == 0, "chapter 0 range starts at 0")
	check(Data.chapter_range(5).size() == 6 and int(Data.chapter_range(5)[-1]) == 35, "chapter 5 range ends at 35")
	# Every brief includes four distinct checks and readable feedback hints.
	for i in range(Data.ASSIGNMENTS.size()):
		var a: Dictionary = Data.assignment_at(i)
		var fake := {"frame_ok": i % 2 == 0, "lens_ok": false, "focus_ok": i % 3 == 0, "moment_ok": true}
		var copy: Array = Data.check_copy(a, fake)
		check(copy.size() == 4, "four review checks " + str(a["id"]))
		check(str(copy[0]["label"]) == "SUBJECT IN FRAME", "check label frame")
		check(str(copy[1]["label"]) == "LENS MATCHES BRIEF", "check label lens")
		check(str(copy[2]["label"]) == "FOCUS ON THE RIGHT SUBJECT", "check label focus")
		check(str(copy[3]["label"]) == "GESTURE CAUGHT", "check label moment")
		check(str(copy[0]["hint"]).length() > 8, "frame hint " + str(a["id"]))
		check(str(copy[3]["hint"]).length() > 8, "moment hint " + str(a["id"]))


func _collect_strings(v) -> Array:
	var out: Array = []
	if v is Dictionary:
		for k in v.keys():
			if k in ["kind", "layout", "focal", "focal_idx", "focus_idx", "moment_idx", "chapter"]:
				continue
			out.append_array(_collect_strings(v[k]))
	elif v is Array:
		for item in v:
			out.append_array(_collect_strings(item))
	elif v is String:
		if not v.is_empty():
			out.append(v)
	return out


func test_state_and_grading() -> void:
	var st = LensState.new()
	st.setup(0)
	check(st.assignment_index == 0, "starts at 0")
	check(st.phase == LensState.PHASE_FRAMING, "starts framing")
	check(st.frame_size() == Vector2(0.72, 0.60), "35mm frame is widest")
	st.set_focal(1)
	check(st.frame_size() == Vector2(0.56, 0.46), "50mm frame medium")
	st.set_focal(2)
	check(st.frame_size() == Vector2(0.40, 0.34), "85mm frame tightest")
	# Clamp frame inside the live view for each focal length.
	for f in range(3):
		st.setup(0)
		st.set_focal(f)
		st.set_frame_center(Vector2(-5.0, 99.0))
		var r: Rect2 = st.frame_rect()
		check(r.position.x >= -0.0001 and r.position.y >= -0.0001, "frame upper clamp focal %d" % f)
		check(r.end.x <= 1.0001 and r.end.y <= 1.0001, "frame lower clamp focal %d" % f)
		st.set_frame_center(Vector2(0.5, 0.5))
	st.setup(0)
	st.cycle_focal(1)
	check(st.focal_idx == 1, "cycle focal forward")
	st.cycle_focal(-1)
	check(st.focal_idx == 0, "cycle focal back")
	# Star formula.
	check(st.target_star_count(0) == 1, "0 checks -> 1 star")
	check(st.target_star_count(1) == 1, "1 check -> 1 star")
	check(st.target_star_count(2) == 2, "2 checks -> 2 stars")
	check(st.target_star_count(3) == 2, "3 checks -> 2 stars")
	check(st.target_star_count(4) == 3, "4 checks -> 3 stars")
	# Every assignment is solvable for 3 stars, and degrades to 2 and 1 as intended.
	for i in range(Data.total_assignments()):
		var a: Dictionary = Data.assignment_at(i)
		st.setup(i)
		var target: Vector2 = a["positions"][int(a["focus_idx"])]
		st.set_focal(int(a["focal_idx"]))
		st.set_focus(int(a["focus_idx"]))
		st.set_moment(int(a["moment_idx"]))
		st.set_frame_center(target)
		var res: Dictionary = st.shoot()
		check(res["frame_ok"] and res["lens_ok"] and res["focus_ok"] and res["moment_ok"], "all checks pass " + str(a["id"]))
		check(int(res["stars"]) == 3, "perfect yields 3 stars " + str(a["id"]))
		check(st.phase == LensState.PHASE_REVIEW, "shoot enters review " + str(a["id"]))
		check(int(res["passed"]) == 4, "four passed " + str(a["id"]))
		# Two checks: lens + focus only.
		st.retake()
		check(st.phase == LensState.PHASE_FRAMING, "retake returns to framing")
		st.set_focal(int(a["focal_idx"]))
		st.set_focus(int(a["focus_idx"]))
		st.set_moment((int(a["moment_idx"]) + 1) % 3)
		var far := _far_point(target)
		st.set_frame_center(far)
		check(st.frame_center.distance_to(target) > LensState.FRAME_TOLERANCE, "far point outside tolerance " + str(a["id"]))
		var res2: Dictionary = st.shoot()
		check(int(res2["passed"]) == 2, "two checks pass " + str(a["id"]))
		check(int(res2["stars"]) == 2, "two checks yield 2 stars " + str(a["id"]))
		# One check or fewer.
		st.setup(i)
		st.set_focal((int(a["focal_idx"]) + 1) % 3)
		st.set_focus((int(a["focus_idx"]) + 1) % 3)
		st.set_moment((int(a["moment_idx"]) + 1) % 3)
		st.set_frame_center(Vector2(0.5, 0.5))
		if st.frame_center.distance_to(target) <= LensState.FRAME_TOLERANCE:
			st.set_frame_center(Vector2(0.01, 0.01))
		var res1: Dictionary = st.shoot()
		check(int(res1["passed"]) <= 1, "at most one check passes " + str(a["id"]))
		check(int(res1["stars"]) == 1, "rough draft yields 1 star " + str(a["id"]))
	# Advance / finish behaviour.
	st.setup(34)
	_set_exact(st)
	st.shoot()
	check(st.advance() == "next", "advance from 34 to 35")
	check(st.assignment_index == 35 and st.phase == LensState.PHASE_FRAMING, "landed on 35")
	check(not st.finished, "not finished before last brief")
	_set_exact(st)
	st.shoot()
	check(st.advance() == "finished", "advance at 35 finishes")
	check(st.finished, "finished flag set")
	check(st.advance() == "invalid", "advance invalid outside review")
	# Snapshot roundtrip.
	st.setup(12)
	st.set_focal(1)
	st.set_focus(2)
	st.set_moment(1)
	st.set_frame_center(Vector2(0.41, 0.63))
	var snap: Dictionary = st.snapshot()
	var st2 = LensState.new()
	st2.setup(0)
	st2.restore(snap)
	check(st2.assignment_index == 12, "snapshot index restored")
	check(st2.focal_idx == 1 and st2.focus_idx == 2 and st2.moment_idx == 1, "snapshot controls restored")
	check(st2.frame_center.distance_to(Vector2(0.41, 0.63)) < 0.001, "snapshot frame restored")
	# Summary copy differs by star tier.
	check(st2.summary_text({"stars": 3}).contains("Perfect take"), "perfect summary")
	check(st2.summary_text({"stars": 2}).contains("usable take"), "usable summary")
	check(st2.summary_text({"stars": 1}).contains("first draft"), "draft summary")
	check(st2.summary_text({}) == "", "empty summary")


func _set_exact(st) -> void:
	var a: Dictionary = st.assignment
	st.set_focal(int(a["focal_idx"]))
	st.set_focus(int(a["focus_idx"]))
	st.set_moment(int(a["moment_idx"]))
	st.set_frame_center(a["positions"][int(a["focus_idx"])])


func _far_point(target: Vector2) -> Vector2:
	# A legal center at least 0.24 away from the target for every focal length.
	var candidates := [Vector2(0.28, 0.77), Vector2(0.72, 0.77), Vector2(0.28, 0.23), Vector2(0.72, 0.23), Vector2(0.5, 0.5)]
	for c in candidates:
		if c.distance_to(target) > 0.24:
			return c
	return Vector2.ZERO


func test_meta_and_daily() -> void:
	var save_path := "user://test_rules_silent_meta.json"
	var abs_path := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)
	var m = MetaState.new(save_path)
	check(m.settings["sound"] == true and m.settings["high_contrast"] == false and m.settings["reduce_motion"] == false, "default settings")
	check(m.total_stars() == 0 and m.completed_count() == 0, "empty save")
	check(not m.is_completed("c1s1") and m.best_for("c1s1") == 0, "empty frame")
	check(m.record_star("c1s1", 2) == true, "first star record improves")
	check(m.best_for("c1s1") == 2 and m.is_completed("c1s1"), "star stored")
	check(m.record_star("c1s1", 1) == false, "lower score does not replace")
	check(m.best_for("c1s1") == 2, "best score kept")
	check(m.record_star("c1s1", 3) == true, "higher score improves")
	check(m.record_star("c1s2", 1) == true, "second frame records")
	check(m.total_stars() == 4 and m.completed_count() == 2, "totals aggregate")
	m.set_setting("high_contrast", true)
	m.set_setting("sound", false)
	m.set_progress({"assignment_index": 4, "focal_idx": 1})
	m.record_daily("2026-12-20", 17, 2)
	check(m.daily_done_on("2026-12-20") and not m.daily_done_on("2026-12-21"), "daily date key")
	check(m.save_file(), "save file written")
	var m2 = MetaState.new(save_path)
	check(not m2.load_failed, "load clean save")
	check(m2.best_for("c1s1") == 3 and m2.best_for("c1s2") == 1, "stars roundtrip")
	check(m2.completed_count() == 2, "completed roundtrip")
	check(m2.settings["high_contrast"] == true and m2.settings["sound"] == false, "settings roundtrip")
	check(int(m2.progress.get("assignment_index", -1)) == 4, "progress roundtrip")
	check(m2.daily_done_on("2026-12-20") and int(m2.daily.get("assignment_index", -1)) == 17, "daily roundtrip")
	m2.set_progress({})
	m2.clear_progress()
	check(m2.progress.is_empty(), "clear progress")
	m2.reset_progress()
	check(m2.total_stars() == 0 and m2.completed_count() == 0 and m2.progress.is_empty(), "reset progress")
	check(m2.settings["high_contrast"] == true, "reset keeps settings")
	# Corrupt JSON falls back safely.
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	f.store_string("{ definitely not json")
	f.close()
	var m3 = MetaState.new(save_path)
	check(m3.load_failed, "corrupt save flagged")
	check(m3.total_stars() == 0 and m3.completed_count() == 0, "corrupt save falls back to empty")
	check(m3.settings["sound"] == true, "corrupt save keeps default settings")
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)
	# Daily seed is deterministic, bounded, and spreads across the set.
	var d1: int = Data.daily_index("2026-12-20")
	var d2: int = Data.daily_index("2026-12-20")
	check(d1 == d2, "daily seed deterministic")
	check(d1 >= 0 and d1 < 36, "daily index in range")
	var seen := {}
	for day in range(1, 32):
		seen[Data.daily_index("2026-12-%02d" % day)] = true
	check(seen.size() >= 8, "daily prompts vary across dates")
	check(str(Data.assignment_at(99)["id"]) == "c6s6", "assignment_at clamps high")
	check(str(Data.assignment_at(-5)["id"]) == "c1s1", "assignment_at clamps low")