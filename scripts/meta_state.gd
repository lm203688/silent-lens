extends RefCounted

# Local-only save/settings store. No network, no accounts, no analytics.

const DEFAULT_PATH := "user://silent_lens_save.json"

var path: String = DEFAULT_PATH
var settings: Dictionary = {"sound": true, "high_contrast": false, "reduce_motion": false}
var best_stars: Dictionary = {}
var completed: Array = []
var progress: Dictionary = {}
var daily: Dictionary = {}
var load_failed: bool = false


func _init(save_path: String = DEFAULT_PATH) -> void:
	path = save_path
	load_file()


func load_file() -> void:
	load_failed = false
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		load_failed = true
		return
	var text := file.get_as_text()
	var parser := JSON.new()
	if parser.parse(text) != OK or not parser.data is Dictionary:
		load_failed = true
		return
	var parsed: Dictionary = parser.data
	var s = parsed.get("settings", {})
	if s is Dictionary:
		settings["sound"] = bool(s.get("sound", true))
		settings["high_contrast"] = bool(s.get("high_contrast", false))
		settings["reduce_motion"] = bool(s.get("reduce_motion", false))
	var stars = parsed.get("best_stars", {})
	if stars is Dictionary:
		for k in stars.keys():
			var v := int(stars[k])
			if v >= 1 and v <= 3:
				best_stars[str(k)] = v
	var done = parsed.get("completed", [])
	if done is Array:
		for item in done:
			if not completed.has(str(item)):
				completed.append(str(item))
	var prog = parsed.get("progress", {})
	if prog is Dictionary:
		progress = prog
	var day = parsed.get("daily", {})
	if day is Dictionary:
		daily = day


func save_file() -> bool:
	var payload := {
		"settings": settings, "best_stars": best_stars, "completed": completed,
		"progress": progress, "daily": daily, "version": 1,
	}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "  "))
	return true


func best_for(assignment_id: String) -> int:
	return int(best_stars.get(assignment_id, 0))


func is_completed(assignment_id: String) -> bool:
	return completed.has(assignment_id)


func record_star(assignment_id: String, stars: int) -> bool:
	var clamped := clampi(stars, 1, 3)
	var old := best_for(assignment_id)
	if clamped > old:
		best_stars[assignment_id] = clamped
		if not completed.has(assignment_id):
			completed.append(assignment_id)
		return true
	if not completed.has(assignment_id):
		completed.append(assignment_id)
	return false


func total_stars() -> int:
	var n := 0
	for k in best_stars.keys():
		n += int(best_stars[k])
	return n


func completed_count() -> int:
	return completed.size()


func set_progress(snapshot: Dictionary) -> void:
	progress = snapshot.duplicate(true)


func clear_progress() -> void:
	progress = {}


func record_daily(date_key: String, assignment_index: int, stars: int) -> void:
	daily = {"date": date_key, "assignment_index": assignment_index, "stars": clampi(stars, 1, 3)}


func daily_done_on(date_key: String) -> bool:
	return str(daily.get("date", "")) == date_key


func set_setting(key: String, value: bool) -> void:
	if settings.has(key):
		settings[key] = value


func reset_progress() -> void:
	best_stars.clear()
	completed.clear()
	progress.clear()
	daily.clear()