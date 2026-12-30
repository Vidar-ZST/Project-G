-- The small pictures of the menus: every pixel by hand, 16 by 16. A dot is nothing, a letter a colour of that picture.
local GOLD = { o = "#17101a", w = "#f8e8a8", y = "#dcab4c", g = "#a8742f", d = "#6b4322" }
local function key(t, base) local k = {} for a, b in pairs(base or {}) do k[a] = b end for a, b in pairs(t) do k[a] = b end return k end

local ICONS = {
  -- what a blow is made of
  ["elements/blade"] = { key({ W = "#f4f7f2", w = "#b9c7cf", s = "#6f8094", r = "#6b3a2c" }, GOLD), {
    "............oooo",
    "...........oWWwo",
    "..........oWWwso",
    ".........oWWwso.",
    "........oWWwso..",
    ".......oWWwso...",
    "......oWWwso....",
    ".oo..oWWwso.....",
    ".oyooWWwso......",
    ".oygoWwso.......",
    "..oyggso........",
    "...oyggo........",
    "..oroyggo.......",
    ".oroo.oygo......",
    "ogyo...ooo......",
    "ooo.............",
  } },
  ["elements/pierce"] = { { o = "#17101a", W = "#f4f7f2", w = "#b9c7cf", s = "#6f8094", b = "#a8744a", n = "#6b3f2c", r = "#c4504c", R = "#7f2c35" }, {
    ".........ooooooo",
    ".........oWWWWwo",
    "..........oWWwso",
    "..........oWwwso",
    ".........obowwso",
    "........obno.oso",
    ".......obno..oso",
    "......obno....o.",
    ".....obno.......",
    ".oo.obno........",
    ".oroono.........",
    "orrrnRo.........",
    ".orrrRRo........",
    "..oorRo.........",
    "...orRo.........",
    "....oo..........",
  } },
  ["elements/fire"] = { { o = "#2a0f16", a = "#b8351f", b = "#e8722a", c = "#ffb246", d = "#fff0b4" }, {
    ".......oo.......",
    ".......oao......",
    "......oaao......",
    "......oabao.....",
    "..oo.oabbao.oo..",
    "..oao.obbbaoao..",
    "..oaaoabbbbaao..",
    ".oaabaabbbbbao..",
    ".oabbbbbccbbbao.",
    ".oabbbccccbbbao.",
    ".oabbccdccbbao..",
    ".oabbcddddcbao..",
    "..oabcddddcbao..",
    "..oaabcddcbao...",
    "....oaabbaoo....",
    "......oooo......",
  } },
  ["elements/frost"] = { { o = "#10202f", w = "#f0fbff", l = "#a9def0", m = "#5fa3cc", d = "#336690" }, {
    ".......oo.......",
    "......owlo......",
    "......owlmo.....",
    "......owlmo.oo..",
    "..oo..owlmoowlo.",
    ".owlo.owlmoowmo.",
    ".owlmoowlmowlmo.",
    "..owmoowlmowmdo.",
    "..owlmowlmolmo..",
    "...owmolmmlmdo..",
    "...owlmlmmlmo...",
    "....olmlmdmdo...",
    "....oolmmddo....",
    "......olmdo.....",
    ".......ooo......",
    "................",
  } },
  ["elements/light"] = { { o = "#3a2214", y = "#eab64c", w = "#ffe9a0", W = "#ffffff" }, {
    ".......oo.......",
    "......oyyo......",
    "..oo..oyyo..oo..",
    "..oyo.oyyo.oyo..",
    "...oyo.oo.oyo...",
    "....oooyyooo....",
    ".oo..oywwyo..oo.",
    "oyyyoywWWwyoyyyo",
    "oyyyoywWWwyoyyyo",
    ".oo..oywwyo..oo.",
    "....oooyyooo....",
    "...oyo.oo.oyo...",
    "..oyo.oyyo.oyo..",
    "..oo..oyyo..oo..",
    "......oyyo......",
    ".......oo.......",
  } },
  ["elements/shadow"] = { { o = "#130a20", p = "#4a2f86", q = "#7c55c4", r = "#b590ee", R = "#e8d8ff" }, {
    ".....oooo.......",
    "...ooqqpo.......",
    "..oqqqpo........",
    ".oqrqpo.....o...",
    ".oqrqpo....oqo..",
    "oqrrqpo....oqpo.",
    "oqrrqpo...oqrqpo",
    "oqrRrqpo..oqrqpo",
    "oqrRRrqpooqrrqpo",
    "oqqrRRrrqrrrqqpo",
    ".oqqrrRRrrrqqpo.",
    ".opqqqrrrrqqqpo.",
    "..oppqqqqqqppo..",
    "...ooppppppoo...",
    ".....oooooo.....",
    "................",
  } },
  -- the marks of a fight
  crown = { key({ r = "#c4504c", R = "#f0a090" }, GOLD), {
    "................",
    "................",
    ".......oo.......",
    "......owyo......",
    ".ooo...oo...ooo.",
    ".owo..owyo..oyo.",
    ".oyoo.oyyo.ooyo.",
    ".oywyoyyygoyygo.",
    ".oywyyywyyyyggo.",
    ".oyyyyyyyyygggo.",
    ".oyyoyyRrygoggo.",
    ".owwwwwrrwyyyyo.",
    ".oggggggggggddo.",
    ".oooooooooooooo.",
    "................",
    "................",
  } },
  shield = { key({ s = "#d8e2e4", t = "#7d8b9c", u = "#475064", b = "#3f6a9c", B = "#28446c" }, GOLD), {
    "................",
    ".oooooooooooooo.",
    ".osssssssssstto.",
    ".osbbbbyyBBBBuo.",
    ".osbbbbyyBBBBuo.",
    ".osbbbbyyBBBBuo.",
    ".osyyyywyggggto.",
    ".osyyyywyggggto.",
    ".osbbbbyyBBBBuo.",
    "..osbbbyyBBBuo..",
    "..osbbbyyBBBuo..",
    "...osbbyyBBuo...",
    "....osbyyBuo....",
    ".....ostyuo.....",
    "......osuo......",
    ".......oo.......",
  } },
  stun = { { o = "#241726", y = "#f0c85c", w = "#fff4c0", g = "#b5812f" }, {
    "......oo........",
    ".....owyo...oo..",
    ".oooowwyooooywo.",
    ".owwwwyyyygooo..",
    "..oywyyyygo..oo.",
    "...oyyyygo..owyo",
    "...oywyyygo..oo.",
    "..oywygyygo.....",
    "..owyoogygo.....",
    "..oooo.oogo.oo..",
    ".oo.......ooyyo.",
    "owyo..oo...oywyo",
    ".oo..oywo.oywyo.",
    "......oo..ooo...",
    "................",
    "................",
  } },
  finisher = { key({ W = "#f4f7f2", s = "#93a4b2", F = "#ffd06a", f = "#ff9a3c" }, GOLD), {
    "oo............oo",
    "oWo....ff....oWo",
    "oWWo..fFFf..oWso",
    ".oWWo.fFFf.oWso.",
    "..oWWofFFfoWso..",
    "...oWWoFFoWso...",
    ".ff.oWWooWso.ff.",
    "fFFFfoWWWsofFFFf",
    "fFFFfosWWWofFFFf",
    ".ff.osWooWWo.ff.",
    "oo.osWoFFoWWo.oo",
    "oyoosWofFoWWooyo",
    ".oyysofFFfosyyo.",
    "..ogyo.ff.oygo..",
    ".ogoogo..ogoogo.",
    ".oo..oo..oo..oo.",
  } },
  stop = { { o = "#17101a", s = "#d3dce0", t = "#8593a3", u = "#4b5568", r = "#e06a50" }, {
    "................",
    "...ooooo........",
    "..osssttoo......",
    ".ostooostuo.r...",
    ".oso...ooo..r.rr",
    ".osto.......r...",
    ".otuo.ooo.r.....",
    "..otuotuo..r....",
    "...oouuo........",
    "....ooo..ooo....",
    "...r....ostto...",
    ".r..r..osto.oo..",
    "rr.....ooo.ostuo",
    "..r..r.osto.otuo",
    ".....r..ottttuo.",
    ".........ooooo..",
  } },
  cursor = { key({ r = "#b8403c", R = "#f0907c" }, GOLD), {
    "................",
    ".....oooooo.....",
    "....owyyyggo....",
    "....oyoooogo....",
    "....oyoRrogo....",
    "....oyorrogo....",
    ".ooooyyooggoooo.",
    ".owwyyyyyggggdo.",
    "..owyyyyyggggo..",
    "...owyyyygggo...",
    "....owyyyggo....",
    ".....owyygo.....",
    "......oygo......",
    ".......oo.......",
    "................",
    "................",
  } },
  heal = { { o = "#10231c", w = "#d8ffd0", l = "#8fdc8c", g = "#4fa866", d = "#2c6e4c" }, {
    "................",
    ".....oooooo.....",
    ".....owwllo.....",
    ".....owllgo.....",
    ".....owllgo.....",
    ".ooooowllgooooo.",
    ".owwwwwlllllllo.",
    ".owlllllllllggo.",
    ".olllllllllgggo.",
    ".ogggglllgddddo.",
    ".ooooolllgooooo.",
    ".....ollggo.....",
    ".....ollggo.....",
    ".....ogdddo.....",
    ".....oooooo.....",
    "................",
  } },
}

local names = {}
for name in pairs(ICONS) do names[#names + 1] = name end
table.sort(names)
for _, name in ipairs(names) do
  local k, rows = ICONS[name][1], ICONS[name][2]
  sprite.sheet("ui/" .. name, { path = "ui/" .. name, single = true, w = 16, h = 16, anchor = { 8, 8 }, anims = { idle = { frames = 1 } },
    draw = function()
      assert(#rows == 16, name .. " has " .. #rows .. " rows")
      for y, row in ipairs(rows) do
        assert(#row == 16, name .. " row " .. y .. " is " .. #row .. " wide")
        for x = 1, 16 do local v = row:sub(x, x); if v ~= "." then gfx.rect(x - 1, y - 1, 1, 1, assert(k[v], name .. ": no colour " .. v)) end end
      end
    end })
end

-- The frame of every menu and card. Only the middle is stretched, so the corners carry the ornament.
sprite.sheet("ui/panel", { path = "ui/panel", single = true, w = 48, h = 48, anchor = { 0, 0 }, anims = { idle = { frames = 1 } },
  draw = function()
    local R = gfx.rect
    local dark, fill, deep = "#0c0911", "#17131ff0", "#100d17f0"
    local hi, mid, lo, low = "#c99a55", "#8a6238", "#573a28", "#342320"
    R(2, 2, 44, 44, fill)
    R(5, 5, 38, 3, deep) R(5, 5, 3, 38, deep)
    -- the frame: dark, bronze, dark
    R(2, 1, 44, 1, dark) R(2, 46, 44, 1, dark) R(1, 2, 1, 44, dark) R(46, 2, 1, 44, dark)
    R(2, 2, 44, 1, mid) R(2, 3, 44, 1, lo) R(2, 2, 1, 44, mid) R(3, 3, 1, 42, lo)
    R(2, 45, 44, 1, low) R(3, 44, 42, 1, lo) R(45, 2, 1, 44, low) R(44, 3, 1, 42, lo)
    R(4, 4, 40, 1, dark) R(4, 43, 40, 1, dark) R(4, 4, 1, 40, dark) R(43, 4, 1, 40, dark)
    -- a corner drawn once and turned over
    local corner = {
      ".ooooooooo......",
      "oohhhhhhmoo.....",
      "ohhmmmmmmlmoo...",
      "ohmmoooommlllo..",
      "ohmohhmoollooo..",
      "ohmohrmoooo.....",
      "ohmommmo........",
      "ohmmooooo.......",
      "ommmlo..........",
      "oollo...........",
      ".omlo...........",
      ".oolo...........",
      "..olo...........",
      "..ooo...........",
      "................",
      "................",
    }
    local k = { o = dark, h = hi, m = mid, l = lo, r = "#e6c480" }
    local turned = { o = dark, h = mid, m = lo, l = low, r = "#c99a55" }
    for y, row in ipairs(corner) do
      for x = 1, 16 do
        local v = row:sub(x, x)
        if v ~= "." then
          R(x - 1, y - 1, 1, 1, k[v]) R(48 - x, y - 1, 1, 1, y < 4 and k[v] or turned[v] == low and low or k[v] == hi and mid or k[v])
          R(x - 1, 48 - y, 1, 1, v == "h" and mid or k[v]) R(48 - x, 48 - y, 1, 1, turned[v])
        end
      end
    end
  end })
