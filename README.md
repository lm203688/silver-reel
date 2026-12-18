# Hidden Ones: The Silver Reel

Godot 4.8 game **Hidden Ones G15 — The Silver Reel**, a story-rich hidden-object mystery for iOS (iPhone/iPad): six chapters, 24 picture-house rooms, four named characters and two endings.

October, 1929. Evelyn Marlow returns to the Marigold Picture House after eight years to switch off the lights for the last time. In the locked projection booth, a projector turns by itself with a warm reel in its gate — the lost final reel of *The Silver Reel*, a picture whose star, Vivienne Arden, vanished from the booth on its opening night in 1921. Producer Preston Hale holds the theatre's mortgage, and a hidden letter that could ruin him. Each room she searches turns up another clue.

## Run locally

Requires Godot 4.8 (standard build). Open the folder in Godot or run headless:

```bash
godot --headless --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
```

Screenshots (needs Xvfb on Linux):

```bash
xvfb-run -a -s "-screen 0 720x1280x24" godot --path . --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
DECK_SHOT_DIR=$PWD/shots-tall xvfb-run -a -s "-screen 0 1320x2868x24" godot --path . --resolution 1320x2868 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
DECK_SHOT_DIR=$PWD/shots-ipad xvfb-run -a -s "-screen 0 2100x2800x24" godot --path . --resolution 2064x2752 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

## How to play

- Five objects are listed at the bottom of every room. **Ten objects are hidden in each scene** — tap the five shown on your list.
- A correct find sparkles in gold and is ticked off in the tray. A stray tap costs nothing. There is no timer, no energy and no penalty.
- **HINT** is free and unlimited: it rings the next unfound target on your list. Find all five to clear the room.
- Each scene is deterministic and always solvable: the scene generator uses a fixed seed per room to place ten distinct objects from a catalogue of sixteen (key, glove, reel, ticket, glass, hat, mask, comb, watch, rose, letter, scissors, feather, ring, bell, bottle).
- Every fourth scene closes a chapter and presents a two-way story choice. Six chapters build to one of two endings: **SHOW THE REEL** (4+ open choices) or **KEEP IT IN THE CAN** (otherwise).
- **CHARACTERS** introduces Evelyn Marlow, Victor Lane, Vivienne Arden and Preston Hale; **SETTINGS** offers Reduce Motion, High Contrast, Large Text and Sound.

## Project layout

- `scripts/data.gd` — content: six chapters, 24 fixed scenes (seed 1–24), four characters, sixteen object kinds, two endings and all dialogue.
- `scripts/reel_state.gd` — deterministic pure rules: xorshift32 + Fisher-Yates scene generation, non-overlapping normalized placement, tap hit-testing, target tray, hints, chapter choices, endings, serialization and sanitising.
- `scripts/meta_state.gd` — JSON local save: comfort settings, progress, seen characters and endings.
- `scripts/board_view.gd` — procedural hidden-object board: six picture-house room themes (foyer, projection booth, dressing room, balcony, scene dock, silver screen), sixteen vector object icons, target tray, hint ring and miss flash.
- `scripts/scene_view.gd` — procedural art-deco picture-house stage and paper-cut portraits of the four characters.
- `scripts/backdrop_view.gd` / `scripts/crest_view.gd` — projector-beam backdrop with dust and film strip, and a brass reel title emblem.
- `scripts/main.gd` — title, game, story overlays, chapter intros/outros, choices, ending, settings, audio and pointer UI.
- `tests/test_rules.gd` — rules/content/save checks, deterministic generation bounds and solvability of all 24 scenes.
- `tests/test_playthrough.gd` — drives the real Main scene through menus, 24 scenes and both ending thresholds.
- `tools/gen_assets.py` / `tools/make_store_shots.py` — icon generation and App Store screenshot composition.

## Business shape

English only, iPhone/iPad, iOS 16+. One-time purchase at $3.99; no ads, in-app purchases, subscriptions, accounts or network. App Store availability excludes mainland China while keeping Hong Kong, Macao, Taiwan and the rest of the world. Progress stays on-device.

## Pages

- Landing page: https://lm203688.github.io/silver-reel/
- Privacy: https://lm203688.github.io/silver-reel/privacy.html
- Support: https://lm203688.github.io/silver-reel/support.html