extends RefCounted

# Pure framing/grading rules for Echoes: Silent Lens. No Node, no I/O.

const Data = preload("res://scripts/data.gd")
const FRAME_DIMS := [Vector2(0.72, 0.60), Vector2(0.56, 0.46), Vector2(0.40, 0.34)]
const FRAME_TOLERANCE := 0.20
const PHASE_FRAMING := "framing"
const PHASE_REVIEW := "review"

var assignment_index: int = 0
var assignment: Dictionary = {}
var focal_idx: int = 0
var focus_idx: int = 0
var moment_idx: int = 0
var frame_center: Vector2 = Vector2(0.5, 0.5)
var phase: String = PHASE_FRAMING
var attempts: int = 0
var last_result: Dictionary = {}
var finished: bool = false


func setup(index: int) -> void:
	assignment_index = clampi(index, 0, Data.total_assignments() - 1)
	assignment = Data.assignment_at(assignment_index)
	focal_idx = 0
	focus_idx = 0
	moment_idx = 0
	frame_center = Vector2(0.5, 0.5)
	_clamp_frame()
	phase = PHASE_FRAMING
	attempts = 0
	last_result = {}
	finished = false


func set_focal(index: int) -> void:
	focal_idx = clampi(index, 0, Data.FOCALS.size() - 1)
	_clamp_frame()


func cycle_focal(step: int) -> void:
	set_focal(posmod(focal_idx + step, Data.FOCALS.size()))


func set_focus(index: int) -> void:
	focus_idx = clampi(index, 0, 2)


func set_moment(index: int) -> void:
	moment_idx = clampi(index, 0, 2)


func frame_size() -> Vector2:
	return FRAME_DIMS[clampi(focal_idx, 0, FRAME_DIMS.size() - 1)]


func frame_rect() -> Rect2:
	var size := frame_size()
	return Rect2(frame_center - size * 0.5, size)


func set_frame_center(p: Vector2) -> void:
	if phase != PHASE_FRAMING:
		return
	frame_center = Vector2(clampf(p.x, 0.0, 1.0), clampf(p.y, 0.0, 1.0))
	_clamp_frame()


func drag_frame(delta: Vector2) -> void:
	set_frame_center(frame_center + delta)


func _clamp_frame() -> void:
	var size := frame_size()
	frame_center.x = clampf(frame_center.x, size.x * 0.5, 1.0 - size.x * 0.5)
	frame_center.y = clampf(frame_center.y, size.y * 0.5, 1.0 - size.y * 0.5)


func target_position() -> Vector2:
	if assignment.is_empty():
		return Vector2(0.5, 0.5)
	return assignment["positions"][int(assignment["focus_idx"])]


func target_star_count(checks_passed: int) -> int:
	if checks_passed >= 4:
		return 3
	if checks_passed >= 2:
		return 2
	return 1


func shoot() -> Dictionary:
	if assignment.is_empty():
		return {}
	var target := target_position()
	var frame_ok := frame_center.distance_to(target) <= FRAME_TOLERANCE
	var lens_ok := focal_idx == int(assignment["focal_idx"])
	var focus_ok := focus_idx == int(assignment["focus_idx"])
	var moment_ok := moment_idx == int(assignment["moment_idx"])
	var passed := int(frame_ok) + int(lens_ok) + int(focus_ok) + int(moment_ok)
	var stars := target_star_count(passed)
	last_result = {
		"frame_ok": frame_ok, "lens_ok": lens_ok, "focus_ok": focus_ok, "moment_ok": moment_ok,
		"passed": passed, "stars": stars, "attempt": attempts + 1,
		"frame_center": frame_center, "focal": Data.FOCALS[focal_idx],
		"focus_idx": focus_idx, "moment_idx": moment_idx,
		"target_position": target,
	}
	attempts += 1
	phase = PHASE_REVIEW
	return last_result


func retake() -> void:
	phase = PHASE_FRAMING
	last_result = {}


func advance() -> String:
	if phase != PHASE_REVIEW:
		return "invalid"
	if assignment_index >= Data.total_assignments() - 1:
		finished = true
		phase = PHASE_FRAMING
		return "finished"
	setup(assignment_index + 1)
	return "next"


func snapshot() -> Dictionary:
	return {"assignment_index": assignment_index, "focal_idx": focal_idx, "focus_idx": focus_idx, "moment_idx": moment_idx, "frame_center": frame_center}


func restore(snapshot: Dictionary) -> void:
	var idx := int(snapshot.get("assignment_index", 0))
	setup(idx)
	set_focal(int(snapshot.get("focal_idx", 0)))
	set_focus(int(snapshot.get("focus_idx", 0)))
	set_moment(int(snapshot.get("moment_idx", 0)))
	var fc = snapshot.get("frame_center", Vector2(0.5, 0.5))
	if fc is Vector2:
		set_frame_center(fc)
	elif fc is Array and fc.size() >= 2:
		set_frame_center(Vector2(float(fc[0]), float(fc[1])))


func summary_text(result: Dictionary) -> String:
	if result.is_empty():
		return ""
	var stars := int(result.get("stars", 1))
	if stars == 3:
		return "Perfect take. The brief, the lens, and the moment all agree."
	if stars == 2:
		return "A usable take. The contact sheet marks the details still to retry."
	return "A first draft. Nothing is lost; adjust one setting and shoot again."