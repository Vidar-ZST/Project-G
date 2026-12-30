# Project G

A party roguelike with chain-based turn fights. This is step one: a single playable fight with placeholder art.

## Play it

1. Get [Godot 4.8](https://godotengine.org/download) or newer (the standard version, not .NET).
2. Open Godot, click **Import**, and pick the `project.godot` file in this folder.
3. Press **F5**.

| When | Keys |
| --- | --- |
| Your turn | Arrow keys and Enter, or the mouse. Left and right switch character. Esc goes back. |
| Enemy turn | **Q** dodge, **W** block, **E** cover. Press as the closing circle meets the inner one. |
| Any time | F11 for full screen |

A controller works too. To change keys, open **Project > Project Settings > Input Map** in Godot.

## How the fight works

- All four members act once per round, in any order you like. Then the enemies act.
- Hitting a weakness knocks an enemy down and lets you **pass** to a teammate. The pass is a free action with 25% more damage for every link in the chain. Nobody can join the same chain twice.
- When every enemy is down you can use the **team finisher**. It hits everyone hard, but it ends your turn.
- On enemy turns, a **dodge** avoids the hit and gives SP but needs tight timing. A **block** is easier and lets 40% through. With **cover**, your healthiest friend takes 60% instead.
- Death is permanent. If the lead dies, the next companion takes over.

## Put in your own art

Replace the PNG with the same name and it shows up in the game. No code needed.

| Folder | Files |
| --- | --- |
| `art/characters/<name>/` | `idle.png`, `attack.png`, `hurt.png`, `portrait.png`, and optionally `dead.png` |
| `art/enemies/<name>/` | `idle.png`, `attack.png`, `hurt.png` |
| `art/backgrounds/` | `dungeon.png` (960x540) |

- Use a transparent background. Party members face **right** and enemies face **left**.
- The fight sprites are about 128 pixels tall on a 200x200 canvas. The game shows them at their real size.
- For an animation, put square frames side by side in one picture. Four 200x200 frames make an 800x200 `idle.png`.
- The game finds the feet by itself, so the empty space around the drawing doesn't matter.
- Only `idle.png` and `portrait.png` are required. A missing pose shows the idle picture.

## Change names, numbers and dialogue

Everything is in `scripts/data/fight_data.gd`: health, damage, weaknesses, timing windows and every line people say.

## Where things are

| Path | What it does |
| --- | --- |
| `scripts/core/` | The rules, with no graphics |
| `scripts/battle/` | What you see: characters, menus, effects |
| `scripts/data/` | Names, numbers and dialogue |
| `tests/run_tests.gd` | Checks the rules: `godot --headless --path . -s tests/run_tests.gd` |
| `tests/playthrough.gd` | Plays whole fights by itself: `godot --headless --fixed-fps 60 --path . -s tests/playthrough.gd -- skill=good fights=3` |
| `tools/make_placeholders.py` | Drew the placeholder art and sounds. Running it again overwrites the art. |
