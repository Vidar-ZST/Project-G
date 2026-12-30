"""Draws the pictures that art_source/scripts describes, with the same Lua that runs on pixelart.studio.

    pip install pillow lupa
    python art_source/render.py            # everything, into art/
    python art_source/render.py kael mira  # only these
    python art_source/render.py --out /tmp/x --zoom 3 kael
"""
import argparse
import pathlib
import sys

from lupa import lua54
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
SHIM = """
local W, H, buf = 0, 0, {}
function __begin(w, h) W, H, buf = w, h, {} end
function __take()
  local out = {}
  for y = 0, H - 1 do
    local row = {}
    for x = 0, W - 1 do row[x + 1] = buf[y * W + x] or "\\0\\0\\0\\0" end
    out[y + 1] = table.concat(row)
  end
  return table.concat(out)
end
local seen = {}
local function rgba(c)
  local v = seen[c]
  if not v then
    local h = c:sub(2)
    local r, g, b, a = h:sub(1, 2), h:sub(3, 4), h:sub(5, 6), h:sub(7, 8)
    v = string.char(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), a ~= "" and tonumber(a, 16) or 255)
    seen[c] = v
  end
  return v
end
gfx = {}
function gfx.rect(x, y, w, h, c)
  local v = rgba(c)
  for j = y, y + h - 1 do
    for i = x, x + w - 1 do
      if i >= 0 and j >= 0 and i < W and j < H then buf[j * W + i] = v end
    end
  end
end
sheets, order = {}, {}
sprite = {}
function sprite.sheet(name, o) sheets[name] = o; order[#order + 1] = name end
"""


def runtime():
    lua = lua54.LuaRuntime(unpack_returned_tuples=True, encoding="latin-1")
    lua.execute(SHIM)
    lua.execute("package.path = ...", str(HERE / "scripts" / "?.lua").replace("\\", "/"))
    lua.execute('require("sprites")')
    return lua


def frame(lua, sheet, anim, number, frames):
    w, h = sheet["w"], sheet["h"]
    lua.globals()["__begin"](w, h)
    sheet["draw"](lua.table_from({"anim": anim, "frame": number, "frames": frames, "dir": 0, "t": (number - 1) / frames}))
    return Image.frombytes("RGBA", (w, h), lua.globals()["__take"]().encode("latin-1"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("names", nargs="*")
    ap.add_argument("--out", default=str(HERE.parent / "art"))
    ap.add_argument("--anim")
    args = ap.parse_args()
    lua = runtime()
    out = pathlib.Path(args.out)
    for name in lua.globals()["order"].values():
        if args.names and not any(name == n or name.startswith(n + "/") for n in args.names):
            continue
        sheet = lua.globals()["sheets"][name]
        path = sheet["path"] or name
        for anim, info in sorted(sheet["anims"].items()):
            if args.anim and anim != args.anim:
                continue
            n = info["frames"]
            across = sheet["tiles"] or n
            strip = Image.new("RGBA", (sheet["w"] * across, sheet["h"] * (n // across)))
            for i in range(n):
                strip.paste(frame(lua, sheet, anim, i + 1, n), (i % across * sheet["w"], i // across * sheet["h"]))
            target = out / path / f"{anim}.png" if not sheet["single"] else out / f"{path}.png"
            target.parent.mkdir(parents=True, exist_ok=True)
            strip.save(target, optimize=True)
            print(target)


if __name__ == "__main__":
    sys.exit(main())
