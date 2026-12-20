# Echoes: Silent Lens — Release Build 1.0 (Content-Complete, Pre-iOS)

A premium, offline, English-only photographic puzzle for iPhone and iPad, built with **Godot 4.8**. Second title in the Apple-only Echoes batch, adapted from the novel *The Silent Lens* in the *Solitude in Company* series.

> **Status:** full release content complete in Godot — 6 chapters, 36 photo briefs, 3-star mastery loop, Contact Sheet album, Daily Prompt, 3 endings-equivalent gallery finale, settings and accessibility options, both test suites passing. Nothing here has been archived for iOS, uploaded to App Store Connect, or submitted for review. Per the batch plan, this wave's second title waits for the flagship's review result and does not submit on the same day.

## The game

You are a deaf photographer taking commissions across one loud city. Clients speak with their mouths, their watches, their hands, and the rooms they leave behind. Your job is not to hear the brief. Your job is to **frame what words can't say**.

Each photo brief is a four-part composition puzzle, playable entirely without sound:

1. **Read the brief** — a short art director's note names the lens, the color-and-shape tag of the subject, and the gesture to catch. Optional `LIPS:` lines show what a client said, as a visual quote.
2. **Drag the viewfinder** — pan a live-view frame over a procedural illustrated scene until the matching figure sits inside it.
3. **Choose a lens** — `35mm` wide, `50mm` medium, or `85mm` tight. The viewfinder changes size with the lens.
4. **Choose focus and moment** — select one of three candidate figures (`TRIANGLE · BRICK`, `CIRCLE · OCHRE`, `SQUARE · COBALT`) and step through three gesture beats.
5. **Press CAPTURE** — the Contact Sheet reviews four checks: subject in frame, lens matches brief, focus on the right subject, gesture caught. Every take earns at least **1 star**; 2 checks earn **2 stars**; all 4 earn **3 stars**. Retake as often as you like, with no timer, fail state, or punishment.

## What is in this build

- **Story and content:** 6 chapters × 6 briefs = 36 commissions, each with a location, client, brief, optional lip-read line, three candidates, three gesture moments, a director's note and an album caption. Every brief is hand-authored English copy.
- **Chapters:**
  - I — *The Open Door* (Nadia, art director): an empty chair, two cups, a leaning laundry line, a blue door, a wall of names, an honest portrait.
  - II — *The Client Who Never Waits* (Farid, agency owner): a clock-check, a contract, one stopped step, a chair accepted, a hand over the receiver, a handshake.
  - III — *The Long Table* (Samira, eldest sister): the first dish, a missing plate, a sister at the window, a spill, a chair pulled out, all six plates.
  - IV — *The Quiet Hour* (Maya, photographer): a shuttered street, one awake window, hands in shadow, a cat on the ledge, a blue cup, the photographer's shadow.
  - V — *The Crossing* (Amina, teacher): five o'clock on the bridge, a raised palm, a paper boat, a late ferry, the sign for stay, both banks at sunset.
  - VI — *The Last Frame* (the city, waiting): the gallery before, the first guest, a faded photograph, the chair remembered, a room looking back, the last frame.
- **Progression:** 36 frames, best-score persistence (max 108 stars), three-star "master frame" count, chapter cards, gallery finale, Continue/resume at kept-brief boundaries.
- **Replay:** deterministic **Daily Prompt** selected from the local date; records one daily stamp with its best take.
- **Contact Sheet:** a scrollable album grouped by chapter. Unlocked frames open a detail card with caption, brief and director's note; locked frames tell the player which brief to visit.
- **Settings and accessibility:** Sound on/off (game is fully playable muted), **High Contrast** (dark gallery theme with brighter frame and text), **Reduce Motion** (stops scan line and title iris drift), large touch targets, dual color+shape tags so answers never rely on color alone, no timers.
- **Look and audio:** eight original procedural vector scene motifs (rooftop, café, doorway, market, courtyard, balcony, studio/gallery, bridge), each in a chapter palette; six synthesized UI cues (shutter, focus, select, star, advance, complete); open-licensed Lato fonts only (`assets/fonts/OFL.txt` included); original 1024 icon from the Echoes batch style kit.
- **Screenshots:** 22 captures at each of three sizes — phone (720×1280), high-resolution iPhone (1320×2868), iPad 13" (2064×2752).
- **Landing pages:** English-only `index.html`, `privacy.html` and `support.html` are written at the repository root, using the real store frames under `store/`. They have **not been pushed to GitHub Pages or verified online**; planned base URL `https://lm203688.github.io/silent-lens/`.
- **Store frames:** 6 iPhone (1320×2868) and 6 iPad (2064×2752) PNGs in `store/`, composed from real captures.

## Run and verify

Godot 4.8 is expected at `/home/user/.tools/godot/Godot_v4.8-stable_linux.x86_64`.

```bash
# Pure rules, 36-brief data audit, grading formula, persistence, daily seed
# -> RULES PASS 2171 checks, 0 failures
/home/user/.tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --path . -s res://tests/test_rules.gd

# Real-scene playthrough through all 36 briefs, chapter breaks, retake,
# Contact Sheet detail, Daily Prompt, settings and gallery finale
# -> PLAYTHROUGH PASS 861 checks, 0 failures
/home/user/.tools/godot/Godot_v4.8-stable_linux.x86_64 --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
```

### Regenerate assets, screenshots and store frames

```bash
python3 tools/gen_assets.py                     # six synthesized audio cues

SILENT_LENS_SHOT_DIR=$PWD/shots xvfb-run -a -s "-screen 0 720x1280x24" \
  /home/user/.tools/godot/Godot_v4.8-stable_linux.x86_64 --path . \
  --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy \
  -s res://scripts/capture_shots.gd -- --capture
# Repeat with 1320x2868 -> shots-tall and 2064x2752 -> shots-ipad.

python3 tools/make_store_shots.py shots-tall shots-ipad store
```

The 22 capture files per size are:

`01_title`, `02_title_high_contrast`, `03_chapter1_card`, `04_brief1_default_wide`, `05_brief1_framed`, `06_brief1_review_perfect`, `07_contact_sheet_one_frame`, `08_chapter2_card`, `09_brief8_cafe_framed`, `10_brief8_review_two_stars`, `11_brief14_doorway_framed`, `12_brief14_review_perfect`, `13_chapter4_card`, `14_brief19_market_framed`, `15_brief27_bridge_framed`, `16_brief27_review_perfect`, `17_chapter6_card`, `18_brief33_gallery_framed`, `19_brief36_last_frame_framed`, `20_brief36_review_perfect`, `21_ending_master_gallery`, `22_settings`.

## Project layout

```
project.godot / export_presets.cfg / scenes/Studio.tscn
scripts/
  data.gd            6 chapters, 36 briefs, clues, notes, captions; English only
  lens_state.gd      pure framing/clamping/grading state machine
  meta_state.gd      local save/settings/daily, corruption-tolerant
  scene_art.gd       procedural live-view scenes + viewfinder overlay + touch/mouse drag
  title_art.gd       procedural camera-iris title artwork
  star_row.gd        vector star display (no glyph dependency)
  main.gd            all screens, review overlay, album, settings, endings
  capture_shots.gd   deterministic xvfb screenshot driver (22 frames)
tests/               test_rules.gd (2171 checks), test_playthrough.gd (861 checks)
tools/               gen_assets.py, make_store_shots.py
assets/              icon, 6 synthesized wav cues, Lato fonts + OFL.txt
shots/ shots-tall/ shots-ipad/ store/
index.html privacy.html support.html   static Pages site (see below)
GDD.md
APP_STORE_METADATA.md
```

## App Store readiness (facts prepared, not yet submitted)

| Item | Value |
| --- | --- |
| App name | Echoes: Silent Lens |
| Subtitle | Frame what words can't say |
| Bundle ID | `com.lixing.echoes.silentlens` |
| SKU | `ECHOESSILENTLENS001` |
| Version | 1.0 (build 1); icon / deck / title copy ready |
| Minimum OS | iOS 16, portrait, iPhone + iPad |
| Price | US$2.99 paid up front; no ads, no IAP, no subscriptions |
| Network / camera | None. No network calls; never opens the camera; no permission prompts |
| Language | English only |
| Age rating target | 4+ (no objectionable content; new questionnaire fields answered false) |
| Privacy | Data Not Collected |
| Availability | Exclude mainland China; other territories per account default |
| Toolchain | Godot 4.8 project; Xcode export milestone builds with Xcode 27 / iOS 27 SDK against current ASC age-rating + screenshot requirements |

### Remaining release steps

1. **Device QA** — iPhone SE-class, iPhone 17-class, iPad mini and iPad Pro: drag viewfinder at 60 Hz, all 36 briefs, save/resume, album scroll, daily prompt, high contrast, reduce motion, sound, layout under Dynamic Type-class accessibility sizes. VoiceOver labels have not been verified on device.
2. **iOS export** — produce the Xcode project with Godot 4.8 export template, archive with Xcode 27 / iOS 27 SDK, confirm app icon, launch storyboard, supported orientations, no camera permission strings, offline entitlement-free config.
3. **Pages** — push the repo and enable GitHub Pages so `index.html`, `privacy.html` and `support.html` return HTTP 200 at the planned `https://lm203688.github.io/silent-lens/` paths, then replace the planned URLs in `APP_STORE_METADATA.md` if the repo slug differs.
4. **Apple-side setup (Windows release environment)** — create the ASC record via web UI (API `POST /v1/apps` is unavailable with the current key), fill metadata, age-rating questionnaire including newer required fields (`sharedLocation`, `datingAndRelationships`, `socialMediaAgeRestricted`, etc.), App Privacy ("Data Not Collected"), availability excluding mainland China, upload the 6 iPhone + 6 iPad store frames.
5. **Upload and submit** — upload build 1, attach it to version 1.0, write review notes explaining the no-camera/no-network design, submit for review **only after** the flagship review result is known and at least four weeks after the previous Echoes submission.
6. **iPhone Duo screenshots (for 2027-04+)** — pipeline currently captures 6.9" iPhone and 13" iPad; add outer 1398×2034 / 2034×1398 and inner 2007×2853 / 2853×2007 before the new device screenshots become mandatory.

## Known scope notes

- 36 base briefs are complete; optional localisation, extra languages, or post-launch chapters are out of scope for version 1.0.
- No iOS archive has been produced in this Linux VM yet; no `.ipa`, ASC screenshots, TestFlight build, or App Store link exists for this title.
- The project uses a local git repository in this VM; no remote has been pushed.
- The previous batch's review status is tracked separately by the scheduled monitor and is not affected by this build.
- 4.3(b) guard: this game deliberately does not reuse the flagship's paper-card layout, portrait text flow, or mirror/question/pin verbs. Its unique interaction is a draggable camera frame with lens/zoom, color+shape focus chips and a gesture beat selector; its palette and title art are warm gallery cream + cobalt/ochre/brick with an iris, not night-sea navy + gold.