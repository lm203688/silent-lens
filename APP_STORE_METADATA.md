# Echoes: Silent Lens — App Store Metadata (English only)

> Draft-ready metadata for release 1.0. Nothing below has been written to App Store Connect; the app record for this title does not exist yet. Per batch plan, create and submit it only after the flagship's review outcome is known.

## Identity

| Field | Value |
| --- | --- |
| App Name (30) | `Echoes: Silent Lens` (19) |
| Subtitle (30) | `Frame what words can't say` (26) |
| Bundle ID | `com.lixing.echoes.silentlens` |
| SKU | `ECHOESSILENTLENS001` |
| Primary category | Games > Puzzle |
| Secondary category | Games > Casual |
| Age rating target | 4+ |
| Price | US$2.99 (paid app, no IAP) |
| Availability | All territories except mainland China |
| Languages | English (U.S.) only |
| Version | 1.0, build 1 |
| Minimum iOS | 16.0 |
| Devices | iPhone and iPad, portrait |
| Copyright | 2026 Lixing |

## Promotional Text (170)

`Thirty-six photo briefs across one city. Frame what words can't say — no camera access, no timer, no ads.`

## Keywords (100)

`photography,puzzle,camera,frame,viewfinder,story,cozy,offline,relaxing,deduction,art,gallery`

(92 characters including commas; never exceed 100.)

## Description

You are a deaf photographer taking commissions across one loud city. Clients do not slow down for you. They speak with their mouths, their watches, their hands, and the rooms they leave behind.

Your job is not to hear the brief. Your job is to frame what words can't say.

ECHOES: SILENT LENS is a calm photographic puzzle about looking closely. Each commission gives you a short art director's note and a living room to read. Drag the viewfinder across the scene. Pick 35mm, 50mm, or 85mm. Choose the figure who matches the brief's color-and-shape tag. Pick the exact gesture the picture needs. Press the shutter.

There is no timer and no way to fail. Every take is worth at least one star, and retakes are free. A perfect take catches all four details: frame, lens, focus, and moment.

• 36 HAND-AUTHORED PHOTO BRIEFS across six chapters — from an empty rooftop chair to the last light over the city
• A CAMERA YOU CAN FEEL — drag the live viewfinder, change focal length, and watch the frame change with it
• SILENT BY DESIGN — every clue is visual or written; sound is optional and can be turned off at any time
• NO CAMERA ACCESS — every scene is an original illustration made for the game; the app never opens your camera or photo library
• COZY, NO-PRESSURE PROGRESSION — keep your best stars, collect master frames, read director's notes, and fill your Contact Sheet
• DAILY PROMPT — one new assignment chosen from the date, every day
• ACCESSIBILITY OPTIONS — High Contrast palette, Reduce Motion, and color + shape labels so nothing relies on color alone
• COMPLETELY OFFLINE — no ads, no in-app purchases, no subscriptions, no accounts, no network

The city is loud. The frame is quiet.

## What's New

Version 1.0 — First release. Includes all 36 photo briefs across six chapters, the Contact Sheet album, Daily Prompt, High Contrast and Reduce Motion options, and the gallery finale.

## App Privacy

- **Data Not Collected.** No analytics, advertising, identifiers, tracking, purchases, contacts, photos, or usage data. No third-party SDKs.
- Privacy policy URL: planned `https://lm203688.github.io/silent-lens/privacy.html`. Local file `privacy.html` is written but **not yet published or HTTP 200 verified**.

## Age Rating Questionnaire

Target **4+**. Answer every content question "None/No": cartoon or fantasy violence, realistic violence, prolonged graphic violence, guns/weapons, realistic gore, profanity, mature themes, horror/fear, suggestive content, nudity, sexual content, gambling, contests, alcohol/tobacco/drugs, medical/treatment information, unrestricted web access, user-generated content, messaging/chat, advertising.

For the newer required fields: `isExemptFromRating` false as applicable; `socialMedia` / social media age-restricted features = **false**; `healthOrWellnessTopics` = **false**; `sharedLocation` = **false**; `datingAndRelationships` = **false**. Do not guess enum values in API calls; use the web UI / schema-validated fields per the batch recipe.

## App Review Notes

Echoes: Silent Lens is a paid, offline, English-only photo-framing puzzle game. It does not use the device camera, microphone, photo library, contacts, location, or network. Every "photo" is an original in-game illustration; the "viewfinder" is a draggable frame inside that illustration. All 36 briefs are solvable at any time with visible written clues; there are no purchases, ads, subscriptions, accounts, or external links. The game is fully playable with sound off. No login is required. A short clip of a full brief, or a 3-star reference take for any brief, is available on request.

## Support and Marketing URLs

- Support URL: planned `https://lm203688.github.io/silent-lens/support.html`. Local `support.html` is written but **not yet published**.
- Marketing URL: planned `https://lm203688.github.io/silent-lens/`. Local landing page `index.html` is written but **not yet published**.
- Privacy Policy URL: planned `https://lm203688.github.io/silent-lens/privacy.html` (local `privacy.html`). Verify all three return HTTP 200 before submission.

## Screenshots (6 iPhone + 6 iPad)

Upload in this order. Files are in `store/`.

| # | iPhone (1320×2868) | iPad (2064×2752) | Caption on image | Source state |
| --- | --- | --- | --- | --- |
| 1 | `iphone-01.png` | `ipad-01.png` | Not every picture tells the truth. | Title screen |
| 2 | `iphone-02.png` | `ipad-02.png` | Drag the viewfinder. Let the room confess. | Brief 1, 35mm framed |
| 3 | `iphone-03.png` | `ipad-03.png` | 35, 50 or 85. Choose what you keep. | Brief 8, café, 85mm |
| 4 | `iphone-04.png` | `ipad-04.png` | Wait for the gesture. Press the shutter. | Brief 19, market, 85mm |
| 5 | `iphone-05.png` | `ipad-05.png` | No sound. No timer. Just what you notice. | Brief 27, bridge, 85mm |
| 6 | `iphone-06.png` | `ipad-06.png` | Thirty-six briefs. One city looks back. | Gallery finale |

Footer on every frame: "No camera access · No ads · No in-app purchases · No network · English only".

Screenshot slots: 6.9" iPhone uses `APP_IPHONE_67` (1320×2868); 13" iPad uses `APP_IPAD_PRO_3GEN_129` (2064×2752). Outer/inner 2027 iPhone Duo sizes not required until early 2027; schedule a refresh before then.

## IAP / Subscriptions

None. Paid app only.

## Version Release

Manual release after approval is not needed; use automatic release on App Store approval unless the batch coordination requires holding the release. No phased release required.

## Pre-submission checklist (not yet done)

- [ ] Create App Store Connect record via web UI (API key cannot `POST /v1/apps`)
- [ ] Set bundle ID / SKU / primary language / category / price $2.99
- [ ] Fill name, subtitle, promo text, keywords, description, What's New
- [ ] Complete age-rating questionnaire including newer required boolean fields
- [ ] App Privacy: Data Not Collected
- [ ] Availability: exclude mainland China; confirm other territories
- [ ] Push repo and enable GitHub Pages; verify `index.html`, `support.html`, `privacy.html` return HTTP 200 and update URLs if repo slug differs
- [ ] Archive with Xcode 27 / iOS 27 SDK; upload build 1; attach to version 1.0
- [ ] Add review notes above and contact details
- [ ] Submit only after flagship review outcome is known and batch spacing is respected