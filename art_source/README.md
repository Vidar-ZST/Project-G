# Where the pictures come from

Every picture in `art/` is drawn by the Lua scripts in `scripts/`. They are written for
[pixelart.studio](https://pixelart.studio), and `render.py` draws the same scripts on your own computer.

    pip install pillow lupa
    python art_source/render.py              # everything, into art/
    python art_source/render.py kael ui      # only Kael and the menus
    python art_source/render.py --out /tmp/x # somewhere else, to compare first

`render.py` writes over the pictures in `art/` that have the same name. If you replaced one with your own
design, name only the others when you run it.

| Script | What it draws |
| --- | --- |
| `kael`, `mira`, `rook`, `sera` | the party in a fight: idle, attack, hurt, dodge, protect, dead (240x240 per frame) |
| `foes` | Bone Knight, Ash Hound, Gloom Wisp |
| `busts`, `bust` | the large pictures for dialogue (300x300) and the small faces on the party cards (56x56) |
| `hall` | the fight background (960x540) |
| `ui` | the element icons, the fight icons and the menu frame |
| `paint`, `body` | the brushes and the skeleton that the others share |
