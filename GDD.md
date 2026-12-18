# Hidden Ones: The Silver Reel — GDD (v1.0)

**Pitch:** A forgotten 1929 picture house, a projector running by itself, and twenty-four rooms hiding the lost final reel of a film whose star vanished on opening night. Every object found turns another frame of the truth into the light.

**Platform & business:** iPhone + iPad portrait, Godot 4.8, iOS 16+, English only, one-time purchase **$3.99**, no ads / IAP / subscriptions / accounts / analytics. Available everywhere on the App Store except mainland China. Offline, autosave. Built with the Xcode 27 / iOS 27 SDK channel for new development from 2026-12-18.

## Characters
- **Evelyn Marlow** — acting manager of the Marigold Picture House, back to close it for the bank.
- **Victor Lane** — veteran projectionist who has kept the booth running since the silent days.
- **Vivienne Arden** — star of *The Silver Reel*, who stepped into the booth in 1921 and was never seen again.
- **Preston Hale** — Imperial producer who holds the theatre's mortgage and its secrets.

## Core rules (hidden-object)
1. Every scene is built deterministically from a fixed seed (1–24) with xorshift32 + Fisher-Yates over sixteen object kinds. Ten distinct kinds are selected for the room; five of them become the target list.
2. Each object receives normalized `(x, y)` coordinates inside the searchable field (`x 0.08–0.92`, `y 0.15–0.85`) with rejection sampling to prevent overlap, plus a scale in `0.86–1.14` and a small rotation.
3. The target tray at the bottom shows five objects with their labels. Tapping within `HIT_RADIUS = 0.078` (normalized) of an unfound target marks it found, flashes a gold ring and ticks the tray. Tapping an empty spot or an already-found object is a harmless miss with a soft red ring and no penalty.
4. Finding all five targets sets `level_complete` and opens the **SCENE CLEARED** card. A scene with remaining targets always has a valid hint; **HINT** is free and unlimited and rings the first unfound target.
5. There is no timer, no energy, no failure state and no retry penalty. Progress autosaves after each find and chapter transition.
6. Each chapter has four scenes, an intro, one two-option choice (`open` = reveal truth, `seal` = conceal/protect) and a branch-specific outro. Six chapters produce **SHOW THE REEL** when 4+ choices are `open`, otherwise **KEEP IT IN THE CAN**.

## Content
| Item | Count |
|---|---|
| Chapters | 6 (I–VI), 4 scenes each |
| Scenes | 24 fixed seeds, each independently verified solvable (5/5 finds) |
| Objects per scene | 10 placed, 5 targets, from 16 object kinds |
| Named characters | 4, with procedural paper-cut portraits |
| Room themes | 6 procedurally drawn picture-house rooms |
| Chapter choices | 6 two-way choices (`open` / `seal`) |
| Endings | 2 |
| Screenshots | 16 states at phone 9:16, tall iPhone 19.5:9 and iPad 13" |
| Store images | 6 iPhone (1320×2868) + 6 iPad (2064×2752) |

## Systems & testability
- `reel_state.gd` is node-free and deterministic: scene generation, hit testing, hints, choices, ending, serialize and defensive load validation. Corrupt payloads rebuild a valid scene.
- `tests/test_rules.gd` checks all content, deterministic placement/bounds/separation, hit rules, all 24 scenes solvable through real `tap()` calls, choices/endings, save/load/corruption and meta persistence.
- `tests/test_playthrough.gd` drives the real Main scene through title, how-to, characters, settings, miss and find handlers, 24 scenes, menu, continue, chapter restart and both endings.
- Comfort: Reduce Motion (still curtains, no pulsing ring), High Contrast (scene/object borders), Large Text (+2 pt), Sound toggle.

## Narrative structure
- **I. The Grand Foyer** — a ticket for Row H, seat 7 signed 'V.A.'; climb to the booth or telephone Preston Hale.
- **II. The Projection Booth** — the final reel splices Vivienne laughing at a shadow; thread it on the spool or put it back in the can.
- **III. Vivienne's Dressing Room** — a contract binding her to five pictures or her sister's wages; pin it to the callboard or pocket it.
- **IV. The Oriel Balcony** — a programme marked 'final reel — unscreened'; open the curtain or take the side aisle.
- **V. The Scene Dock** — a hidden room, a typewriter and Hale's confession letter; take the letter and reel or seal the room.
- **VI. The Silver Screen** — behind the screen, a hundred tiny doors of light and the last frame; show the final reel or keep it in the can.

## Art & audio direction
- Ink green, dark velvet crimson, brass-gold and silver-blue; one tint/accent per chapter.
- Procedural drawing only in `_draw`: foyer checkerboard and arch doors, projection booth with twin lamps and beam, vanity mirror with bulbs, balcony row seats and rail, stacked painted flats and work lamp, indigo stage with silver screen and cut-out windows.
- Sixteen hand-built vector object icons; paper-cut portraits; brass reel crest; projector beam backdrop with drifting dust and film-strip perforations.
- Imported WAV cues reused from the Hidden Ones sound palette (paper, merge, stamp, turn, click, chime, seal, ambient loop).

## Ship checklist
- Unit tests + playthrough test green.
- 16 screenshots at three resolutions verified.
- Store screenshots 6+6 composed and verified.
- GitHub repo `lm203688/silver-reel`, Pages (landing/privacy/support), CI workflow.
- ASC: App record, metadata, age rating, $3.99, 174 territories excluding mainland China, privacy published, review detail, screenshots.
- Xcode 27 / iOS 27 SDK archive upload → build 1 VALID → attach to version 1.0 → reviewSubmission submit.