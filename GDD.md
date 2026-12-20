# Echoes: Silent Lens — Game Design Document

**Release:** 1.0 (content-complete in Godot 4.8; iOS archive and App Store submission pending)
**Platform:** iPhone and iPad, portrait, iOS 16+
**Price / model:** US$2.99 paid up front. No ads, no in-app purchases, no subscriptions, no accounts.
**Languages:** English only (all on-screen copy and store metadata)
**Availability target:** All App Store territories except mainland China
**Age rating target:** 4+
**Network / hardware permissions:** None. The game never opens the camera, microphone, photo library, contacts, or network.

## 1. Premise and adaptation

Silent Lens adapts the novel *The Silent Lens* (second title in the *Solitude in Company / 群居的孤独* batch plan). The player is a deaf photographer building a portfolio across one noisy city. Clients do not slow down for her; they speak with their mouths, their watches, their hands, and the rooms they leave behind. The camera becomes the player's ears.

The design turns the novel's central verb — **framing** — into a repeatable, silent-friendly composition puzzle:

> Read the brief. Move the frame. Choose the right lens, the right subject, the right instant. Press the shutter.

The emotional arc runs from borrowed rooms and skeptical clients (Chapters I–III), through the photographer's own voice (Chapter IV) and a bridge crossing that ties the city together (Chapter V), to an exhibition where the city finally looks back (Chapter VI). The final frame belongs to the player.

## 2. Design pillars

1. **Look, don't listen.** Every clue is visible: written brief, color + shape badge, the room's geometry, and a selectable gesture beat. No audio cue is ever required; all sounds are optional feedback.
2. **No failure, only closer.** There is no timer, no life counter, no losing state. Every press of the shutter produces a usable photograph worth at least one star; retakes are free and encouraged.
3. **A camera you can feel.** The viewfinder is a direct-manipulation object: drag it across the scene and it clamps legally inside the picture. Changing focal length visibly changes the frame's footprint.
4. **A gallery, not a scoreboard.** The Contact Sheet groups photographs by chapter; stars are a private measure of craft, while album captions and director's notes are the emotional reward.
5. **Distinct from its sibling title.** Shared brand world, zero shared interaction template: cream gallery surfaces, cobalt/ochre/brick palette, draggable live view, lens chips and gesture dial replace the flagship's paper letters, mirror, and question flow.

## 3. Player fantasy and controls

| Action | Input | Response |
| --- | --- | --- |
| Move the viewfinder | Drag inside the live view (mouse or touch) | Frame center follows the pointer and is clamped so the whole frame stays inside the image |
| Change focal length | Tap `35mm`, `50mm`, or `85mm` | `35mm` wide, `50mm` medium, `85mm` tight frame size; label updates |
| Choose focus subject | Tap one of three chips: `TRIANGLE · BRICK`, `CIRCLE · OCHRE`, `SQUARE · COBALT` | Highlights the chosen candidate badge; candidates in the scene wear the matching color + shape on their chest/head |
| Choose gesture | Tap `‹` / `›` or the center `MOMENT` chip | Cycles three written beats for that brief; the scene's figures animate to that beat |
| Shoot | Tap `CAPTURE` | Opens the Contact Sheet review overlay with four checks and a 1–3 star result |
| Retake | Tap `RETAKE` | Returns to the same brief with the player's current settings intact |
| Keep | Tap `KEEP` | Saves the best star result and moves to the next brief (or chapter card / finale) |
| Help | Tap `TIPS` | Modal with the four-step framing guide |
| Reset frame | Tap `RESET` | Re-centers the viewfinder only; does not reset lens/focus/moment |

## 4. Core loop

1. **Chapter card** — number (`01`–`06`), chapter title, client, quote and summary card.
2. **Studio** — brief card at top (assignment number, chapter, brief title, client, location, brief copy, optional `LIPS:` quote), live-view scene in the middle, three control rows and `TIPS / CAPTURE / RESET` at the bottom.
3. **Capture review** — dark overlay card titled `CONTACT SHEET`, four checks (FRAME, LENS, FOCUS, MOMENT), stars, a direction note and a one-line summary; `RETAKE` or `KEEP`.
4. **Progress** — every 6th brief shows the next chapter card; the 36th brief leads to the finale `THE CITY SAW YOU BACK`.
5. **Between briefs** — title menu, Contact Sheet album, Daily Prompt, Settings.

## 5. Assignment rules and grading

An assignment is a dictionary with a target frame center, required focal index, required focus candidate index, and required moment index. The target frame center is always within the legal clamp region so a three-star take is reachable at every focal length; `tests/test_rules.gd` verifies this for all 36 briefs.

### Frame sizes (fractions of the scene's normalized live-view height/width seed)

| Focal length | Frame dims (normalized x, y) |
| --- | --- |
| 35mm | 0.72 × 0.60 |
| 50mm | 0.56 × 0.46 |
| 85mm | 0.40 × 0.34 |

The frame center is clamped so `± dims/2` stays inside `[0,1]` in both axes. A capture passes the **FRAME** check when the Euclidean distance between the reached frame center and the brief's target center is within `0.20` (normalized scene units). The player's reached center is the clamped value, so at wider focal lengths the frame can be moved far; the tolerance is generous enough for rough placement while still rewarding precision.

### Checks

- **FRAME** — subject placed within tolerance of the brief's target point.
- **LENS** — selected focal matches the brief's required `35 / 50 / 85`.
- **FOCUS** — selected color+shape chip matches the brief's intended candidate.
- **MOMENT** — selected gesture beat matches the brief's intended moment.

### Stars

| Checks passed | Stars | Result label | Summary copy |
| --- | --- | --- | --- |
| 4 | ★★★ | `PERFECT TAKE` / master frame | "Perfect take. The frame, the lens, the focus and the moment all agree." |
| 2–3 | ★★☆ | `USABLE TAKE` | "A usable take. The contact sheet marks the details still to retry." |
| 0–1 | ★☆☆ | `FIRST DRAFT` | "A first draft. The frame is still open. Look again, then shoot." |

- Maximum per brief: 3 stars; total gallery maximum: **108 stars**.
- Meta state stores the highest stars per brief (`best_stars`), a `completed` set, and a list of master frames. Retake never lowers a recorded result.
- No energy, currency, ads, boosters, or time pressure.

## 6. Content: 6 chapters × 6 briefs

| # | Chapter | Client | Palette anchor | Arc |
| --- | --- | --- | --- | --- |
| I | The Open Door | Nadia, art director | Brick red | First commission among empty chairs; learning to read a room |
| II | The Client Who Never Waits | Farid, agency owner | Cobalt blue | A skeptical client learns that silence sees more than words |
| III | The Long Table | Samira, eldest sister | Ochre / warm browns | A family restaurant and one missing plate |
| IV | The Quiet Hour | Maya, photographer | Market dusk / terracotta | Siesta streets, hands in shadow, a photographer's own voice |
| V | The Crossing | Amina, teacher | Bridge blue / sunset | Two banks held in one frame; learning to stay |
| VI | The Last Frame | The city, waiting | Gallery cream / deep navy | Exhibition night; every earlier subject returns |

Each brief has: unique id `c{1-6}s{1-6}`, chapter index, title, location, client, brief, optional lip-read line, scene layout (one of `rooftop`, `cafe`, `doorway`, `market`, `courtyard`, `balcony`, `studio`, `bridge`), focal index, candidate names, focus index, three moment labels, moment index, director's note and album caption. All copy is original English.

### 6.1 Complete 36-brief matrix

Answers shown for design reference; in-game they are inferred from each brief.

| ID | Ch | Title | Location | Lens | Focus tag | Moment |
| --- | --- | --- | --- | --- | --- | --- |
| c1s1 | 1 | The Empty Chair | Bayt Nadia, roof terrace | 35mm | BRICK TRIANGLE | He pauses on the stair |
| c1s2 | 1 | Two Cups, One Saucer | Cafe Rihana, corner table | 50mm | OCHRE CIRCLE | She reads the note |
| c1s3 | 1 | The Laundry Line | Rooftop above the alley | 85mm | COBALT SQUARE | The cloth lifts |
| c1s4 | 1 | The Blue Door | The old house, side entrance | 35mm | BRICK TRIANGLE | The door stays shut |
| c1s5 | 1 | The Wall of Names | Family courtyard | 50mm | OCHRE CIRCLE | He folds the paper |
| c1s6 | 1 | Nadia's Proof | Temporary studio | 35mm | COBALT SQUARE | She turns toward the light |
| c2s1 | 2 | Two Minutes Late | Cafe Rihana, window seat | 50mm | BRICK TRIANGLE | He checks the clock |
| c2s2 | 2 | The Contract | The agency office | 85mm | OCHRE CIRCLE | He uncaps the pen |
| c2s3 | 2 | The Pause | Side archway | 50mm | COBALT SQUARE | He stops |
| c2s4 | 2 | A Chair Offered | The old house courtyard | 35mm | BRICK TRIANGLE | He sits |
| c2s5 | 2 | The Confession | Balcony above the street | 85mm | OCHRE CIRCLE | He covers the phone |
| c2s6 | 2 | The Signed Print | The agency studio | 35mm | COBALT SQUARE | They shake hands |
| c3s1 | 3 | The First Dish | Samira's kitchen door | 50mm | BRICK TRIANGLE | She sets the bowl down |
| c3s2 | 3 | The Missing Plate | Kitchen shelf | 35mm | OCHRE CIRCLE | She holds the plate |
| c3s3 | 3 | The Sister at the Window | Upstairs window | 85mm | COBALT SQUARE | She raises her hand |
| c3s4 | 3 | The Soup Spills | Dining room, left bench | 50mm | BRICK TRIANGLE | The hands meet |
| c3s5 | 3 | The Chair Pulled Out | Courtyard dining room | 35mm | OCHRE CIRCLE | She sits at last |
| c3s6 | 3 | All Six Plates | Dining room, long table | 50mm | COBALT SQUARE | They set it down together |
| c4s1 | 4 | The Shuttered Street | Market lane, siesta | 85mm | BRICK TRIANGLE | A shutter lifts |
| c4s2 | 4 | The Window That Stays Awake | High window, west wall | 50mm | OCHRE CIRCLE | A boy leans out |
| c4s3 | 4 | Hands in Shadow | Workshop on the ground floor | 85mm | COBALT SQUARE | He shows the sign |
| c4s4 | 4 | The Cat on the Ledge | Courtyard wall | 35mm | BRICK TRIANGLE | The cat blinks |
| c4s5 | 4 | The Blue Cup | Courtyard cafe, empty table | 50mm | OCHRE CIRCLE | She waits |
| c4s6 | 4 | The Photographer's Shadow | Rooftop parapet | 35mm | COBALT SQUARE | The shutter clicks |
| c5s1 | 5 | The Bridge at Five | Old bridge, north lamp | 50mm | BRICK TRIANGLE | He lifts a hand |
| c5s2 | 5 | The Hold | Old bridge, railing | 35mm | OCHRE CIRCLE | He holds up a hand |
| c5s3 | 5 | The Paper Boat | River wall below the bridge | 85mm | COBALT SQUARE | The boat enters the water |
| c5s4 | 5 | The Late Ferry | Bridge stairs, east bank | 35mm | BRICK TRIANGLE | She sits on the step |
| c5s5 | 5 | The Sign for Stay | Roof above the bridge | 85mm | OCHRE CIRCLE | She signs once |
| c5s6 | 5 | The Crossing | Old bridge, center span | 50mm | COBALT SQUARE | The sun touches the water |
| c6s1 | 6 | The Gallery Before | Maya's gallery, main room | 35mm | BRICK TRIANGLE | The light comes on |
| c6s2 | 6 | The First Guest | Gallery entrance | 50mm | OCHRE CIRCLE | He takes off his hat |
| c6s3 | 6 | What He Carried | Gallery plinth | 85mm | COBALT SQUARE | He touches the corner |
| c6s4 | 6 | The Chair in the Gallery | Gallery alcove | 35mm | BRICK TRIANGLE | Someone pauses |
| c6s5 | 6 | The Room Watching Back | Gallery, far wall | 50mm | OCHRE CIRCLE | The crowd turns |
| c6s6 | 6 | The Last Frame | Rooftop above the city | 85mm | COBALT SQUARE | The light holds |

### 6.2 Solvability and difficulty curve

- Early briefs (c1s1–c1s3) introduce one variable at a time while defaulting the untouched controls to the answer: c1s1 defaults to `35mm`, `BRICK TRIANGLE`, moment 1. Later briefs deliberately vary which controls are initially correct, promoting active reading over button-mashing.
- Each assignment is verified to have a three-star solution reachable under frame clamping (`tests/test_rules.gd`), and each is exercised end-to-end through real UI events in `tests/test_playthrough.gd`.
- A 2-star and 1-star degradation path exists for every brief and is asserted in the rules suite.

## 7. Scene and visual system

### 7.1 Art direction

- **Title screen:** warm cream paper, a left cobalt film spine, oversized sans-serif `SILENT LENS`, a brick-red underline, blurb, and a large procedural camera iris with alternating color blades, tick marks, a cobalt pupil and ochre viewfinder brackets. Menu card floats at the bottom with `START THE BRIEFS`, `DAILY PROMPT`, `CONTACT SHEET 0 / 36`, `SETTINGS`, and the footer `OFFLINE · NO CAMERA ACCESS · NO ADS · NO ACCOUNTS`.
- **Chapter cards:** chapter numeral as two digits (`01`–`06`), chapter title, client, quote, summary, `OPEN THE BRIEFS` button. On the title/ending art, a left blue strip is capped at 18px (`minf(w*0.055, 18.0)`) so narrow iPad layouts never crop the `E` of `ECHOES`/`SILENT`.
- **Studio:** full-width brief card; live view occupying the largest slice of the screen; dark 1px viewfinder brackets, dimmed exterior, center crosshair, `LIVE`/`HELD` indicator, lens label and `MOMENT:` label; bottom control panel in warm off-white.
- **Scenes:** eight original procedural layout families drawn with `CanvasItem._draw()` primitives — no photography, no third-party images, no real persons, no camera feed. Each chapter applies a palette tint; each brief chooses a layout and target point. Three candidate figures carry chest/head badges that combine **color + shape + text label** so selection does not rely on hue alone.
- **Contact Sheet overlay:** near-black overlay with a cream card, heading `CONTACT SHEET`, brief title, four check rows (green check or muted cross), star row, director's note and summary.
- **Album:** cream page, title `CONTACT SHEET`, progress line `n / 36 frames`, chapter sections with 3-column thumbnail grid; unlocked cells draw the brief's miniature scene with stars; locked cells show a lock mark and `LOCKED`. Tapping an unlocked frame opens a detail card with caption, brief and note.
- **Ending:** deep navy `#1f2a44` full-bleed screen with a single cobalt light bar at upper right, `ALL 36 BRIEFS FILED`, `THE CITY SAW YOU BACK`, body copy, stats card (Frames Filed, Master Frames, Total Stars), three large stars, and `OPEN CONTACT SHEET` / `BACK TO TITLE`.
- **Settings:** three toggle rows (`Sound`, `High Contrast`, `Reduce Motion`), About block, Reset progress (with confirmation modal), Back.
- **High contrast mode:** swaps cream surfaces to deep ink backgrounds with yellow highlight text, bright frame corners and simplified palette; rebuilds all active UI immediately so every screen (title, studio, album, settings) is legible.
- **Reduce motion:** disables the title iris drift and studio scan line; no essential information is conveyed by motion.

### 7.2 Typography and local assets

- Fonts: Lato Regular / Semibold / Bold / Italic (SIL OFL), copied from the flagship project. All text uses these files; no system-font fallback in the deliverable.
- Icon: 1024×1024 `assets/icon.png` from the Echoes batch style kit (`silent_lens.png`): orange-ochre viewfinder brackets around an iris with a cobalt center on a cream/ink field.
- Audio: six short cues synthesized with Python stdlib `wave` — `shutter`, `focus`, `select`, `star`, `advance`, `complete`. Sound defaults on; muting loses no information.
- No third-party art and no attribution-required assets beyond the SIL OFL font files; the license text is bundled at `assets/fonts/OFL.txt`.

## 8. Information architecture and state flow

```
Title
 ├─ START THE BRIEFS → (resume snapshot? → Studio at kept brief) else Chapter card → Studio
 ├─ DAILY PROMPT → Studio (daily mode) → Review → Keep → Daily done card → Title/Album
 ├─ CONTACT SHEET → Album → Album detail card
 └─ SETTINGS → Settings (toggles / About / Reset confirm)

Studio ─ CAPTURE → Review overlay
Review ─ RETAKE → Studio (same brief)
Review ─ KEEP → next brief (chapter start → Chapter card | chapter end → next Chapter card | 36th → Ending)
Ending ─ OPEN CONTACT SHEET → Album
Ending ─ BACK TO TITLE → Title
```

- `Studio` is the single Godot scene; `main.gd` builds screens in code and maintains `current_screen` plus overlay node visibility.
- Mode values for the studio: standard brief or daily prompt. Daily mode shows a `DAILY` tag, does not overwrite campaign progress, and records a separate daily stamp.
- Back from Studio returns to Title and saves the current snapshot so Continue can restore the kept-brief boundary.

## 9. Persistence and data model

- Default save: `user://silent_lens_save.json` (override with env var `SILENT_LENS_SAVE` for tests/screenshots).
- JSON structure:
  - `settings`: `{sound: bool, high_contrast: bool, reduce_motion: bool}`
  - `best_stars`: map of assignment id → 1..3
  - `completed`: array of assignment ids
  - `progress`: null or `{assignment_index, snapshot}`
  - `daily`: null or `{date: "YYYY-MM-DD", assignment_index, stars}`
- `record_star(id, stars)` keeps the higher value and adds to `completed`.
- Corrupt or unreadable JSON: `MetaState.load_file` uses `JSON.new().parse()` and falls back to defaults with `load_failed = true`; the game never crashes or spams parse errors. A new save is written on the next mutation.
- Reset progress clears `best_stars`, `completed`, `progress`, `daily` but preserves settings.
- Daily Prompt index: deterministic hash of the local date string (`YYYY-MM-DD` with leading zeros) modulo 36, so the same day gives the same brief across launches and devices.

## 10. Accessibility

| Feature | Status |
| --- | --- |
| Fully playable without audio | Designed and tested; no audio-only cues |
| Color + shape + text labels | All candidate chips include color name, shape and text; scene badges carry shape geometry as well as color |
| High Contrast palette | Implemented on title, studio, album, settings, ending; toggle rebuilds UI |
| Reduce Motion | Implemented; disables scan line and iris drift |
| No timers / no fail | Whole game |
| Large tap targets | Primary buttons and chips ≥ 44pt equivalent at baseline; tested across phone/iPad captures |
| Font support | Single English sans family at large sizes; no text smaller than the legibility floor determined by capture review |
| VoiceOver / Switch Control | Not verified on device; accessibility labels are basic string controls. Do not claim full VoiceOver support until device testing |
| Dynamic Type | Static layout scaling, not system Dynamic Type; revisit before archive if needed |

## 11. Technical architecture

- Engine: Godot 4.8 stable; renderer GL Compatibility for deterministic `xvfb` captures; portrait viewport base `360×640`, stretch mode `canvas_items`, aspect `expand` (iPad expands to ~480 base width, layouts verified in `shots-ipad`).
- Main scene: `res://scenes/Studio.tscn`; root script `scripts/main.gd`.
- Data layer:
  - `scripts/data.gd` — pure constants/static data; 36 briefs built by `_build_assignments()` (static var to avoid const-expression issues with arrays); helper functions `total_assignments`, `total_stars`, `assignment_at`, `chapter_of`, `chapter_start`, `chapter_range`, `is_chapter_start`, `is_chapter_end`, `daily_index`, `focal_for_index`, `check_copy`.
  - `scripts/lens_state.gd` — pure framing/grading state machine; focal frame dims, tolerance, clamping, selection setters, drag, capture, retake, advance, snapshot/restore, summary copy.
  - `scripts/meta_state.gd` — persistence, settings, daily, reset, load fallback.
- View layer:
  - `scripts/scene_art.gd` — procedural scene renderer + viewfinder overlay; handles mouse drag and touch drag, emits `frame_changed`.
  - `scripts/title_art.gd` — title iris artwork; supports high contrast and animation toggles.
  - `scripts/star_row.gd` — vector stars, no emoji/glyph dependence.
  - `scripts/main.gd` — screen construction/rebuilding, navigation, audio playback, modal dialogs, save integration.
- Screenshot driver: `scripts/capture_shots.gd` resolves briefs through the real state and UI, writes 22 named PNGs into `SILENT_LENS_SHOT_DIR`, exits cleanly, removes capture save file.
- Export preset: `export_presets.cfg` preset name iOS, bundle `com.lixing.echoes.silentlens`, short version `1.0`, build `1`, minimum iOS `16.0`, device family `0` (iPhone+iPad), icon path `res://assets/icon.png`, export path `build/EchoesSilentLens.ipa`, `export_project_only=true`, exclude filter removes tests/tools/screenshots/store/docs. (Actual iOS export template is not installed in this VM; no IPA has been generated.)
- No third-party runtime plugins. No network code. No permission requests.

## 12. Test plan and current results

### 12.1 Rules and content suite — `tests/test_rules.gd`

Run: `Godot_v4.8-stable_linux.x86_64 --headless --path . -s res://tests/test_rules.gd`
Result: **RULES PASS — 2171 checks, 0 failures.**

Coverage highlights:
- 6 chapters, 36 assignments, ids `c1s1`…`c6s6`, unique titles, unique briefs, unique captions, chapter start/end helpers.
- All user-facing strings are ASCII English (no stray CJK/punctuation), brief clue consistency with answer keys (lens word, color/shape word, gesture), optional lip lines empty or short.
- Every brief reachable 3-star solution under frame clamping; 2-star and 1-star degradation reproducible.
- Grading table boundaries; advancing through all 36; finish detection; snapshot round-trip; star aggregation; master frame logic.
- Save corruption fallback; settings preservation across reset; deterministic daily seed across dates.
- Content length budgets and legal/rating hygiene for supplied copy.

### 12.2 Playthrough suite — `tests/test_playthrough.gd`

Run: `Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd`
Result: **PLAYTHROUGH PASS — 861 checks, 0 failures** (exit 0; Godot prints a harmless ObjectDB/1-resource-in-use warning during shutdown).

Coverage highlights:
- Instantiates the real `Studio.tscn` and drives real buttons via `pressed.emit()` and real mouse buttons/motion for dragging the viewfinder.
- Checks default UI state, control selection, frame clamping by focal length, capture review visibility, check text, star displays, retake preservation, keep progression across all 36 briefs, chapter cards (including 2-digit numerals), chapter-end save boundaries, ending screen.
- Album: 36 cells, lock/unlock counts, detail overlay content, back navigation.
- Daily Prompt flow and daily stamp recording; Settings: high contrast rebuild, reduce motion rebuild, sound toggle, reset confirmation; reloading save mid-run verifies persisted stars.
- The frame-drag test computes the legally clamped reachable center at 35mm/50mm and verifies the reached center is within 0.025 of it and within 0.20 tolerance of the original target.

Known non-blocking warning: on exit Godot reports `ObjectDB instances leaked` / `1 resources still in use`; tests pass and process exits 0. Tracked as cleanup polish.

### 12.3 Visual verification

- Captured 22 states at three sizes: `720×1280` (`shots/`), `1320×2868` (`shots-tall/`), `2064×2752` (`shots-ipad/`).
- Visual spot checks completed for: title (phone/tall/iPad), high contrast title, chapter card, c1s1 default and framed, c1s6 perfect review, album 1/36, c2 chapter card, c2s2 (brief 8) framed and 2-star review, c3s2 framed/perfect, c4 chapter card, c4s1 (brief 19) framed, c5s3 (brief 27) framed and perfect review, c6 chapter card, c6s3 gallery framed, c6s6 last frame framed and perfect, ending, settings, and iPad studio.
- Visual fixes applied during QA: title blurb/iris overlap, chapter numeral leading `I` mistaken for a red bar, ending background washed out by translucent art, 2-star summary wording, iPad title first-letter cropping.

## 13. Store presentation and compliance

- Store frames (6 iPhone 1320×2868 + 6 iPad 2064×2752 in `store/`): warm cream editorial layout with cobalt/ochre/brick accents, viewfinder brackets and sans-serif headlines. Sequence:
  1. `iphone-01 / ipad-01` — Title screen — "Not every picture tells the truth."
  2. `iphone-02 / ipad-02` — Brief 1 framed — "Drag the viewfinder. Let the room confess."
  3. `iphone-03 / ipad-03` — Brief 8 café framed — "35, 50 or 85. Choose what you keep."
  4. `iphone-04 / ipad-04` — Brief 19 market framed — "Wait for the gesture. Press the shutter."
  5. `iphone-05 / ipad-05` — Brief 27 bridge framed — "No sound. No timer. Just what you notice."
  6. `iphone-06 / ipad-06` — Ending — "Thirty-six briefs. One city looks back."
- Metadata: `APP_STORE_METADATA.md` (English only; app name, subtitle, promotional text, keywords, description, What's New, review notes, privacy answers, availability).
- **App Privacy:** Data Not Collected. No analytics, no identifiers, no tracking, no accounts, no network.
- **Permissions:** no camera, microphone, photo library, location, contacts, or notifications. Store review notes explicitly state that "lens", "focus" and "shutter" refer to in-game framing of original illustrated scenes; no camera hardware is used.
- **Age rating:** 4+ target; no violence, sexual content, profanity, gambling, alcohol/tobacco/drugs, horror, user-generated content, messaging, advertising, or unrestricted web access.
- **Kids Category:** not declared.
- **Availability:** all territories except mainland China (the new App Store Connect availability UI is required; API toggle is insufficient per prior batch experience).
- **4.3(b) spam guard:** original interaction, original copy, original procedural art, distinct visual identity and title art from the other Echoes titles. Planned rollout is sequential — one new submission per prior review outcome, not a same-day blitz.
- **Accessibility nutrition label (optional future):** only declare features actually verified; current honest set is "playable without audio" design plus in-app high contrast/reduce motion; VoiceOver device testing pending.

## 14. Release status and remaining work

| Milestone | Status |
| --- | --- |
| Game design, 36 briefs, UI, save, daily, settings | Complete (Godot 4.8) |
| Automated rules suite | Pass 2171 / 0 failures |
| Automated playthrough suite | Pass 861 / 0 failures |
| 22 screenshots × 3 sizes | Complete |
| 12 App Store frames | Complete and visually checked |
| GDD / README / metadata | Complete (this repo) |
| Git repository local commit | Complete (local `main`; no remote pushed) |
| Landing / privacy / support HTML | Published to GitHub Pages at `https://lm203688.github.io/silent-lens/` (index, privacy, support verified HTTP 200) |
| Xcode 27 / iOS 27 archive | Not started (Linux VM lacks Xcode; export template and build pending) |
| App Store Connect app record | Not created (must be done via web UI; API POST /v1/apps unsupported by current key) |
| TestFlight / review submission | Not started; waits for flagship review outcome and ≥4 weeks spacing per batch plan |

### 14.1 Open defects / polish backlog

1. Optional: remove shutdown ObjectDB/resource warning in playthrough.
2. Device QA items: VoiceOver labels, dynamic type-sized devices, low-storage save path behavior, iPad Stage Manager/keyboard focus (touch remains primary).
3. Publish landing/privacy/support HTML to GitHub Pages and verify HTTP 200 before review submission.
4. Export template + Xcode 27 archive and real-device smoke test.
5. Screenshot refresh when 2027-04 iPhone Duo sizes become mandatory.