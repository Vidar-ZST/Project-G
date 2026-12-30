# Project G

A party roguelike with chain-based turn fights. This is step one: a single playable fight with placeholder art.

## Play it

1. Get [Godot 4.8](https://godotengine.org/download) or newer (the standard version, not .NET).
2. Open Godot, click **Import**, and pick the `project.godot` file in this folder.
3. Press **F5**.

| When | Keys |
| --- | --- |
| Your turn | Arrow keys and Enter, or the mouse. Left and right switch character. Esc goes back. |
| Enemy turn | **Space** or left click to dodge, while the closing circle is inside the gold band. |
| Any time | F11 switches full screen on and off |

A controller works too. To change keys, open **Project > Project Settings > Input Map** in Godot.

## How the fight works

- All four members act once per round, in any order you like. Then the enemies act.
- Hitting a weakness knocks an enemy down and lets you **pass** to a teammate. The pass is a free action with 25% more damage for every link in the chain. Nobody can join the same chain twice.
- When every enemy is down you can use the **team finisher**. It hits everyone hard, but it ends your turn.
- On enemy turns you can only **dodge**. A dodge avoids the hit and gives SP. Every attack has its own timing: a thin gold band is a hard one.
- If you miss the dodge, the target's **closest friend** may jump in front and take 60% of the hit. They need a bond of 50 or more, they won't do it if it would kill them, and it isn't certain. Nobody can step in against an attack on the whole party.
- Icons above an enemy show what you've found out: gold frame for a weakness, crossed out for a resistance.
- Death is permanent. If the lead dies, the next companion takes over.

## Put in your own art

Replace the PNG with the same name and it shows up in the game. No code needed.

| Folder | Files |
| --- | --- |
| `art/characters/<name>/` | `idle.png`, `portrait.png`, and optionally `attack.png`, `hurt.png`, `dodge.png`, `protect.png`, `dead.png` and `face.png` |
| `art/enemies/<name>/` | `idle.png`, and optionally `attack.png` and `hurt.png` |
| `art/ui/` | 16x16 icons, `elements/<element>.png`, and `panel.png` (48x48, the frame behind menus) |
| `art/backgrounds/` | `dungeon.png` (960x540) |

- Use a transparent background. Party members face **right** and enemies face **left**.
- Nothing is resized. Draw at the size you want to see in a 960x540 picture, which full screen shows at twice the size on a 1080p monitor.
- For an animation, put square frames side by side in one picture. Four 240x240 frames make a 960x240 `idle.png`. Idle repeats; every other pose plays once and stops on its last frame.
- The game finds the feet by itself, so the empty space around the drawing doesn't matter.
- A missing pose shows the idle picture. `face.png` (56x56) is the small picture on the party cards; without it the game cuts a piece out of the portrait.

## Change names, numbers and dialogue

Everything is in `scripts/data/fight_data.gd`: health, damage, weaknesses, dodge timing, how close the characters are, and every line they say.

## Where things are

| Path | What it does |
| --- | --- |
| `scripts/core/` | The rules, with no graphics |
| `scripts/battle/` | What you see: characters, menus, effects |
| `scripts/data/` | Names, numbers and dialogue |
| `tests/run_tests.gd` | Checks the rules: `godot --headless --path . -s tests/run_tests.gd` |
| `tests/playthrough.gd` | Plays whole fights by itself: `godot --headless --fixed-fps 60 --path . -s tests/playthrough.gd -- skill=good fights=3` |
| `tools/make_placeholders.py` | Draws placeholder art and sounds for files that are missing. It never replaces a file. |
