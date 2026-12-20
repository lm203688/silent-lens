extends RefCounted

# Echoes: Silent Lens — all release copy and assignment data.
# 6 chapters x 6 assignments = 36 photo briefs. English only.

const FOCALS := [35, 50, 85]
const CANDIDATE_TAGS := ["BRICK TRIANGLE", "OCHRE CIRCLE", "COBALT SQUARE"]
const CANDIDATE_SHAPES := ["triangle", "circle", "square"]
const CANDIDATE_COLORS := [Color("#c8553d"), Color("#d9a441"), Color("#2e5eaa")]

const CHAPTERS := [
	{
		"id": "chapter1", "numeral": "I", "title": "The Open Door",
		"client": "Nadia, art director",
		"quote": "A room tells you where to look. A person tells you when.",
		"summary": "A first commission in a house full of empty chairs.",
		"color": Color("#c8553d"),
	},
	{
		"id": "chapter2", "numeral": "II", "title": "The Client Who Never Waits",
		"client": "Farid, agency owner",
		"quote": "He checks the clock before he checks you.",
		"summary": "Two minutes to prove that silence can see more than words.",
		"color": Color("#2e5eaa"),
	},
	{
		"id": "chapter3", "numeral": "III", "title": "The Long Table",
		"client": "Samira, eldest sister",
		"quote": "Count the plates. Then count who is still speaking.",
		"summary": "A family restaurant, one missing dish, and a chair pulled out.",
		"color": Color("#b4632d"),
	},
	{
		"id": "chapter4", "numeral": "IV", "title": "The Quiet Hour",
		"client": "Maya, photographer",
		"quote": "At siesta, the whole street closes its eyes. Except one window.",
		"summary": "No sound. No hurry. Only what stays awake.",
		"color": Color("#1f6f78"),
	},
	{
		"id": "chapter5", "numeral": "V", "title": "The Crossing",
		"client": "Amina, teacher",
		"quote": "Watch my hand, not the water.",
		"summary": "A bridge at five o'clock, a held hand, and the sign for stay.",
		"color": Color("#b07a25"),
	},
	{
		"id": "chapter6", "numeral": "VI", "title": "The Last Frame",
		"client": "The city, waiting",
		"quote": "A photograph is not finished until someone else sees themselves in it.",
		"summary": "The gallery opens. The whole city seems to look back.",
		"color": Color("#34343f"),
	},
]

const LAYOUTS := [
	[Vector2(0.24, 0.66), Vector2(0.56, 0.42), Vector2(0.78, 0.64)],
	[Vector2(0.28, 0.42), Vector2(0.62, 0.66), Vector2(0.82, 0.38)],
	[Vector2(0.20, 0.32), Vector2(0.48, 0.62), Vector2(0.76, 0.44)],
	[Vector2(0.30, 0.64), Vector2(0.54, 0.36), Vector2(0.80, 0.58)],
	[Vector2(0.36, 0.38), Vector2(0.64, 0.62), Vector2(0.22, 0.66)],
	[Vector2(0.18, 0.58), Vector2(0.48, 0.40), Vector2(0.78, 0.54)],
	[Vector2(0.26, 0.36), Vector2(0.58, 0.60), Vector2(0.74, 0.30)],
	[Vector2(0.32, 0.30), Vector2(0.60, 0.44), Vector2(0.82, 0.64)],
]

static func _a(id: String, ch: int, title: String, place: String, client: String, brief: String, lip: String, kind: String, layout: int, focal_idx: int, candidates: Array, focus_idx: int, moments: Array, moment_idx: int, note: String, caption: String) -> Dictionary:
	return {
		"id": id, "chapter": ch, "title": title, "place": place, "client": client,
		"brief": brief, "lip": lip, "kind": kind, "layout": layout,
		"focal_idx": focal_idx, "focal": FOCALS[focal_idx],
		"candidates": candidates, "focus_idx": focus_idx,
		"positions": LAYOUTS[layout],
		"moments": moments, "moment_idx": moment_idx,
		"note": note, "caption": caption,
	}

static var ASSIGNMENTS: Array = _build_assignments()


static func _build_assignments() -> Array:
	return [
		# Chapter I — The Open Door
		_a("c1s1", 0, "The Empty Chair", "Bayt Nadia, roof terrace", "Nadia, art director",
			"The chair is empty, but the room is not. Wide 35mm, and keep the brick-red triangle beside the blue door.",
			"He always stops before he steps in.", "rooftop", 0, 0, ["The caretaker", "The neighbor", "The apprentice"], 0,
			["He pauses on the stair", "He lifts the chair", "He turns away"], 0,
			"The pause is the subject. The chair only holds the space for it.", "The chair kept its shape."),
		_a("c1s2", 0, "Two Cups, One Saucer", "Cafe Rihana, corner table", "Nadia, art director",
			"One cup is still warm. Use the 50mm lens and find the ochre circle at the corner table.",
			"She reads the note twice.", "cafe", 1, 1, ["The waiter", "The correspondent", "The girl by the window"], 1,
			["She reads the note", "She pushes the cup away", "She laughs alone"], 0,
			"Two cups imply the second person without showing them.", "Two cups, one saucer."),
		_a("c1s3", 0, "The Laundry Line", "Rooftop above the alley", "Nadia, art director",
			"Wind is the only model today. Go long: 85mm, and frame the cobalt square under the leaning line.",
			"", "rooftop", 2, 2, ["The roofer", "The sister", "The boy with the kite"], 2,
			["The shutter opens", "The cloth lifts", "The line falls"], 1,
			"The lifted cloth gives the still room its breath.", "The cloth lifts."),
		_a("c1s4", 0, "The Blue Door", "The old house, side entrance", "Nadia, art director",
			"Nadia wants the door before anyone opens it. Wide 35mm; the brick-red triangle on the step is your anchor.",
			"Nobody opens it. That is the point.", "doorway", 3, 0, ["The keyholder", "The neighbor", "The delivery boy"], 0,
			["A key enters", "The door stays shut", "The cat walks through"], 1,
			"The closed door holds more weather than an open one.", "The door stays shut."),
		_a("c1s5", 0, "The Wall of Names", "Family courtyard", "Nadia, art director",
			"A wall can hold a family. Use 50mm and frame the ochre circle with the folded paper.",
			"", "courtyard", 4, 1, ["The grandfather", "The teacher", "The cousin"], 1,
			["He reads the list", "He folds the paper", "He looks at me"], 1,
			"Folding the list is how he keeps the names from leaving.", "Names on a wall."),
		_a("c1s6", 0, "Nadia's Proof", "Temporary studio", "Nadia, art director",
			"She asked for one honest frame. Wide 35mm, cobalt square, and catch the moment before she turns away.",
			"Do not make it pretty. Make it true.", "studio", 5, 0, ["The assistant", "The printer", "Nadia"], 2,
			["She turns toward the light", "She lowers her eyes", "She walks out"], 0,
			"An honest portrait begins before the pose does.", "She turns toward the light."),

		# Chapter II — The Client Who Never Waits
		_a("c2s1", 1, "Two Minutes Late", "Cafe Rihana, window seat", "Farid, agency owner",
			"He checks the clock before he checks you. 50mm; frame the brick-red triangle by the window.",
			"I have two minutes.", "cafe", 6, 1, ["The doorman", "Farid", "The courier"], 0,
			["He checks the clock", "He sips the tea", "He waves me over"], 0,
			"The clock is the real portrait. Catch him looking at it.", "Two minutes, counted."),
		_a("c2s2", 1, "The Contract", "The agency office", "Farid, agency owner",
			"The page turns faster than his watch. 85mm, ochre circle at the desk.",
			"", "studio", 7, 2, ["The junior", "The lawyer", "The intern"], 1,
			["He uncaps the pen", "He signs", "He closes the folder"], 0,
			"The pen hangs a breath before it lands. That is the frame.", "Before the signature."),
		_a("c2s3", 1, "The Pause", "Side archway", "Farid, agency owner",
			"He never waits, until now. 50mm; cobalt square in the archway; catch the instant between steps.",
			"Wait-", "doorway", 0, 1, ["The driver", "The doorman", "Farid"], 2,
			["He reaches for the door", "He stops", "He walks through"], 1,
			"One stopped step undoes the whole reputation of hurry.", "The man who stopped."),
		_a("c2s4", 1, "A Chair Offered", "The old house courtyard", "Farid, agency owner",
			"Farid would not sit. Wide 35mm; brick-red triangle beside the empty chair.",
			"", "courtyard", 1, 0, ["The caretaker", "The host", "The guest"], 0,
			["He stands", "He sits", "He leaves"], 1,
			"The moment he sits changes the room from office to house.", "The chair accepted."),
		_a("c2s5", 1, "The Confession", "Balcony above the street", "Farid, agency owner",
			"The client's call is not for the client. 85mm; ochre circle on the balcony.",
			"I asked for you because you do not need the words.", "balcony", 2, 2, ["The neighbor", "Farid", "The boy"], 1,
			["He covers the phone", "He hangs up", "He looks inside"], 0,
			"The hand over the receiver says what he will not.", "A hand over the phone."),
		_a("c2s6", 1, "The Signed Print", "The agency studio", "Farid, agency owner",
			"One last frame for the contract. Wide 35mm, cobalt square, the handshake.",
			"", "studio", 3, 0, ["The assistant", "The lawyer", "Farid"], 2,
			["They shake hands", "He taps his watch", "The door closes"], 0,
			"Even a handshake has a before and after. Take the exact middle.", "The middle of a handshake."),

		# Chapter III — The Long Table
		_a("c3s1", 2, "The First Dish", "Samira's kitchen door", "Samira, eldest sister",
			"The table is a map of who still speaks to whom. 50mm; brick-red triangle at the kitchen door.",
			"Once more, and then I quit.", "cafe", 4, 1, ["The cook", "The younger sister", "Samira"], 0,
			["She brings the rice", "She turns back", "She sets the bowl down"], 2,
			"Setting the bowl down is the sentence she will not say.", "The first dish lands."),
		_a("c3s2", 2, "The Missing Plate", "Kitchen shelf", "Samira, eldest sister",
			"Count the plates: one is absent. Wide 35mm; ochre circle by the shelf.",
			"", "doorway", 5, 0, ["The cousin", "The second sister", "The cook"], 1,
			["She reaches up", "She holds the plate", "She hides it"], 1,
			"Holding it at eye level lets us read the pattern. That is the clue.", "One plate short."),
		_a("c3s3", 2, "The Sister at the Window", "Upstairs window", "Samira, eldest sister",
			"She watches the table from above. 85mm; cobalt square behind the rail.",
			"", "balcony", 6, 2, ["The neighbor", "The cousin", "The youngest sister"], 2,
			["She raises her hand", "She turns in", "She smiles at me"], 0,
			"The raised hand is an invitation disguised as a wave.", "A wave from the window."),
		_a("c3s4", 2, "The Soup Spills", "Dining room, left bench", "Samira, eldest sister",
			"A small accident opens the room. 50mm; brick-red triangle on the left, at the spill.",
			"", "cafe", 7, 1, ["The uncle", "The waiter", "The child"], 0,
			["The bowl tips", "The hands meet", "The cloth wipes"], 1,
			"The moment both hands reach the bowl is the apology.", "Two hands, one spill."),
		_a("c3s5", 2, "The Chair Pulled Out", "Courtyard dining room", "Samira, eldest sister",
			"Make room where there was none. Wide 35mm; ochre circle on the right.",
			"", "courtyard", 0, 0, ["The neighbor", "The youngest sister", "The guest"], 1,
			["The chair scrapes", "She sits at last", "She leans away"], 1,
			"Wait until she is seated. The chair is not the subject; the staying is.", "She sits at last."),
		_a("c3s6", 2, "All Six Plates", "Dining room, long table", "Samira, eldest sister",
			"The portrait is the table, not the people. 50mm; cobalt square at the center.",
			"", "studio", 1, 1, ["The cook", "The guest", "Samira"], 2,
			["She lifts the last dish", "They set it down together", "Everyone looks up"], 1,
			"The fourth plate arrives with two pairs of hands. That is the portrait.", "All six plates."),

		# Chapter IV — The Quiet Hour
		_a("c4s1", 3, "The Shuttered Street", "Market lane, siesta", "Maya, photographer",
			"At siesta the street closes its eyes. 85mm; brick-red triangle below the shutters.",
			"", "market", 2, 2, ["The shopkeeper", "The boy", "The carpenter"], 0,
			["A shutter lifts", "A door opens", "The street sleeps"], 0,
			"One lifted shutter is enough to wake the whole lane.", "The street breathes."),
		_a("c4s2", 3, "The Window That Stays Awake", "High window, west wall", "Maya, photographer",
			"One window is still lit. 50mm; ochre circle at the open sill.",
			"", "balcony", 3, 1, ["The neighbor", "The boy at the sill", "The grandmother"], 1,
			["A curtain moves", "A boy leans out", "The lamp goes dark"], 1,
			"Wait for his elbows on the sill. The window becomes a desk.", "One window awake."),
		_a("c4s3", 3, "Hands in Shadow", "Workshop on the ground floor", "Maya, photographer",
			"No sound. Only two hands agreeing. 85mm; cobalt square at the workbench.",
			"", "studio", 4, 2, ["The carpenter", "The apprentice", "The customer"], 2,
			["He shows the sign", "She repeats it", "The light turns"], 0,
			"The first sign is the question. Take it before she answers.", "A question made of hands."),
		_a("c4s4", 3, "The Cat on the Ledge", "Courtyard wall", "Maya, photographer",
			"Something small refuses to rest. Wide 35mm; brick-red triangle beside the ledge.",
			"", "courtyard", 5, 0, ["The gardener", "The neighbor", "The girl"], 0,
			["The cat jumps", "The cat blinks", "The cat leaves"], 1,
			"The blink is the frame. A jumped cat is only a blur.", "The one open eye."),
		_a("c4s5", 3, "The Blue Cup", "Courtyard cafe, empty table", "Maya, photographer",
			"Even silence has a ritual. 50mm; ochre circle at the empty table.",
			"You do not have to fill the quiet.", "cafe", 6, 1, ["The waiter", "The reader", "The friend"], 1,
			["She pours", "She waits", "She drinks"], 1,
			"The pause between cup and lip is the part nobody photographs.", "The pause before the sip."),
		_a("c4s6", 3, "The Photographer's Shadow", "Rooftop parapet", "Maya, photographer",
			"Turn the camera around. Wide 35mm; cobalt square at the parapet.",
			"", "rooftop", 7, 0, ["The neighbor", "The apprentice", "Maya"], 2,
			["The shadow moves", "The shutter clicks", "The sun drops"], 1,
			"A shadow holding a camera is still a self-portrait.", "The photographer, cast long."),

		# Chapter V — The Crossing
		_a("c5s1", 4, "The Bridge at Five", "Old bridge, north lamp", "Amina, teacher",
			"The bridge carries everyone home. 50mm; brick-red triangle under the lamp.",
			"", "bridge", 0, 1, ["The cyclist", "The old friend", "The schoolboy"], 0,
			["A bicycle passes", "He lifts a hand", "The light turns"], 1,
			"A lifted hand turns traffic into a neighborhood.", "Five o'clock on the bridge."),
		_a("c5s2", 4, "The Hold", "Old bridge, railing", "Amina, teacher",
			"A father teaches his daughter not to look down. Wide 35mm; ochre circle at the rail.",
			"Watch my hand, not the water.", "bridge", 1, 0, ["The boatman", "The father", "The daughter"], 1,
			["She reaches for the rail", "He holds up a hand", "She steps forward"], 1,
			"His raised palm is the whole lesson. Frame both faces through the gap.", "Watch my hand."),
		_a("c5s3", 4, "The Paper Boat", "River wall below the bridge", "Amina, teacher",
			"Something small goes downriver. 85mm; cobalt square at the river wall.",
			"", "bridge", 2, 2, ["The fisherman", "The boy", "The girl"], 2,
			["The boat enters the water", "It touches the edge", "It vanishes"], 0,
			"Take it at the first touch. After that it is only a lost boat.", "First touch of water."),
		_a("c5s4", 4, "The Late Ferry", "Bridge stairs, east bank", "Amina, teacher",
			"The ferry is later than the light. Wide 35mm; brick-red triangle on the stairs.",
			"", "bridge", 3, 0, ["The porter", "The teacher", "The commuter"], 0,
			["She runs down", "She sits on the step", "She checks her watch"], 1,
			"Sitting on the step is surrender with dignity. Wait for it.", "Waiting for the ferry."),
		_a("c5s5", 4, "The Sign for Stay", "Roof above the bridge", "Amina, teacher",
			"From the roof they can see the bridge. 85mm; ochre circle against the sky.",
			"", "rooftop", 4, 2, ["The neighbor", "Amina", "The girl"], 1,
			["She signs once", "She signs twice", "She lowers her hands"], 0,
			"The first sign is the one with hope in it. Later ones are only instructions.", "A hand against the sky."),
		_a("c5s6", 4, "The Crossing", "Old bridge, center span", "Amina, teacher",
			"The frame should hold both banks. 50mm; cobalt square at the center span.",
			"", "bridge", 5, 1, ["The bridge keeper", "The teacher", "The child"], 2,
			["They step off together", "He stops at the middle", "The sun touches the water"], 2,
			"The light touching the water joins both banks without showing them.", "The bridge at sunset."),

		# Chapter VI — The Last Frame
		_a("c6s1", 5, "The Gallery Before", "Maya's gallery, main room", "The city, waiting",
			"No one has seen the pictures yet. Wide 35mm; brick-red triangle beside the closed door.",
			"", "studio", 6, 0, ["The guard", "The printer", "The neighbor"], 0,
			["The light comes on", "A footstep enters", "The door opens"], 0,
			"The first light on the wall is the real opening night.", "Before the doors open."),
		_a("c6s2", 5, "The First Guest", "Gallery entrance", "The city, waiting",
			"An old man stops at the door. 50mm; ochre circle under the lamp.",
			"", "doorway", 7, 1, ["The visitor", "The old man", "The guard"], 1,
			["He takes off his hat", "He reaches for the wall", "He steps inside"], 0,
			"His hat comes off before he enters. That is respect for the pictures.", "The hat comes off."),
		_a("c6s3", 5, "What He Carried", "Gallery plinth", "The city, waiting",
			"He brought a faded photograph. 85mm; cobalt square at the plinth.",
			"You took this. I was there.", "studio", 0, 2, ["The old man", "The guard", "The curious child"], 2,
			["He sets it down", "He touches the corner", "He turns it over"], 1,
			"The finger on the corner is where the memory lives. Catch that.", "A faded photograph."),
		_a("c6s4", 5, "The Chair in the Gallery", "Gallery alcove", "The city, waiting",
			"A chair from the first assignment has traveled here. Wide 35mm; brick-red triangle behind the chair.",
			"", "courtyard", 1, 0, ["The guard", "The visitor", "The child"], 0,
			["Someone sits", "Someone pauses", "Someone passes"], 1,
			"A pause in front of an empty chair closes the circle from Chapter One.", "The chair, remembered."),
		_a("c6s5", 5, "The Room Watching Back", "Gallery, far wall", "The city, waiting",
			"Every subject seems to look at once. 50mm; ochre circle on the far wall.",
			"", "studio", 2, 1, ["The printer", "The teacher", "The neighbor"], 1,
			["The crowd turns", "A child points", "The lights blink"], 0,
			"The whole room turning at once makes the pictures into one face.", "The room looks back."),
		_a("c6s6", 5, "The Last Frame", "Rooftop above the city", "The city, waiting",
			"Maya asked for one picture of the whole city. 85mm; cobalt square at the parapet; catch the moment before the sun drops.",
			"Now. This one is yours.", "rooftop", 3, 2, ["The neighbor", "The old man", "Maya"], 2,
			["The light holds", "The sun drops", "The lamps rise"], 0,
			"Hold the last light while it still touches the rooftops. Then the city is yours.", "The last frame."),
	]


static func total_assignments() -> int:
	return ASSIGNMENTS.size()


static func total_stars() -> int:
	return ASSIGNMENTS.size() * 3


static func assignment_at(index: int) -> Dictionary:
	if ASSIGNMENTS.is_empty():
		return {}
	return ASSIGNMENTS[clampi(index, 0, ASSIGNMENTS.size() - 1)]


static func chapter_of(index: int) -> Dictionary:
	var a := assignment_at(index)
	return CHAPTERS[int(a.get("chapter", 0))]


static func chapter_start(chapter_index: int) -> int:
	for i in range(ASSIGNMENTS.size()):
		if int(ASSIGNMENTS[i]["chapter"]) == chapter_index:
			return i
	return 0


static func chapter_range(chapter_index: int) -> Array:
	var out: Array = []
	for i in range(ASSIGNMENTS.size()):
		if int(ASSIGNMENTS[i]["chapter"]) == chapter_index:
			out.append(i)
	return out


static func is_chapter_start(index: int) -> bool:
	return index > 0 and int(assignment_at(index)["chapter"]) != int(assignment_at(index - 1)["chapter"])


static func is_chapter_end(index: int) -> bool:
	return index < ASSIGNMENTS.size() - 1 and int(assignment_at(index)["chapter"]) != int(assignment_at(index + 1)["chapter"])


static func daily_index(day_seed: String) -> int:
	# Deterministic local-date prompt; no clock or network inside the rule.
	var h := 2166136261
	for i in range(day_seed.length()):
		h = int((h ^ day_seed.unicode_at(i)) * 16777619) & 0x7fffffff
	return h % ASSIGNMENTS.size()


static func focal_for_index(f_idx: int) -> int:
	return int(FOCALS[clampi(f_idx, 0, FOCALS.size() - 1)])


static func check_copy(assignment: Dictionary, result: Dictionary) -> Array:
	return [
		{"key": "frame", "label": "SUBJECT IN FRAME", "ok": bool(result.get("frame_ok", false)), "hint": "Drag the viewfinder over the " + CANDIDATE_TAGS[int(assignment["focus_idx"])].to_lower() + "."},
		{"key": "lens", "label": "LENS MATCHES BRIEF", "ok": bool(result.get("lens_ok", false)), "hint": "The brief asks for " + str(int(assignment["focal"])) + "mm."},
		{"key": "focus", "label": "FOCUS ON THE RIGHT SUBJECT", "ok": bool(result.get("focus_ok", false)), "hint": "The brief points to the " + CANDIDATE_TAGS[int(assignment["focus_idx"])].to_lower() + "."},
		{"key": "moment", "label": "GESTURE CAUGHT", "ok": bool(result.get("moment_ok", false)), "hint": "Try the moment: " + str(assignment["moments"][int(assignment["moment_idx"])]) + "."},
	]