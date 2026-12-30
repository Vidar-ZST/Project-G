-- Rook, who jokes about it: a lean archer in a violet hood, a recurve bow, a quiver on his back.
local P, B = require("paint"), require("body")
local ramp = P.ramp
local HOOD = ramp "120d1a 211a30 362c50 524479 7a69a6 b3a4d3"
local CLOTH = ramp "120f16 1e1b24 2f2b36 47414e 675f6d 8f8792"
local HIDE = ramp "160d11 2a1a1c 442b28 634230 8c6443 bd9563"
local HIDE2 = ramp "120c10 221619 38241f 523628 755036 9f774e"
local SKIN = ramp "351a28 74434e a86b62 d39d7d ecc49f ffe6c6"
local HAIR = ramp "0c0a12 17141f 262231 3a3548 5a546c 8b859e"
local WOOD = ramp "1a0e10 3a1e1c 602f24 8f4c30 bd7747 e5b077"
local STEEL = ramp "17141f 2d2c3f 4a4f63 76808d adb9bf eef1e6"
local FEATHER = ramp "241018 4e1c28 7f2c35 b44a48 d98a78 f0c8b4"
local dims = { thigh = 37.5, shin = 35.5, up = 25, fore = 22, sn = { -11.5, -38 }, sf = { 10, -39 }, hn = { -5, 1 }, hf = { 5.5, 0 }, neck = { 1.5, -43.5 } }

local function leg(c, l, far)
  local b = far and 3 or 4
  c.T = l.up
  c:fill(c:S { -7, -6, -7.6, 8, -5.8, 24, -4.6, 37, 4.6, 37, 5.8, 24, 7.4, 8, 7, -6 }, CLOTH, { l = b })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:crease({ -6, 10, 0, 14, 6, 12 }, -1) c:crease({ -5, 25, 0, 27, 5, 24 }, -1) c:crease({ -5, 30, 1, 31, 5, 29 }, -1)
  c:fill(c:G { -6.6, 13, 6.8, 15, 6.6, 18, -6.6, 16 }, HIDE, { l = b, line = 2 })
  if not far then -- a knife on the thigh
    c:fill(c:S { -5, 12, -1, 12, -1, 24, -3, 27, -5, 24 }, HIDE2, { l = 4 }) c:side(1, 0, -1)
    c:fill(c:G { -4.4, 6, -1.6, 6, -1.6, 12, -4.4, 12 }, HIDE, { l = 5 })
  end
  c.T = l.low
  c:fill(c:S { -5, -3, -6.2, 9, -4.4, 22, -3.6, 35, 3.6, 35, 4, 22, 5.2, 9, 5, -3 }, CLOTH, { l = b - 1 })
  -- tall soft boots with a turned top
  c:fill(c:S { -5.4, 7, -5.6, 14, -4.2, 24, -3.6, 35, 3.8, 35, 4, 24, 5.4, 14, 5.4, 7 }, HIDE2, { l = b })
  c:side(3, 0, -1):side(-2, 0, 1) c:crease({ -4, 26, 0, 28, 4, 26 }, -1) c:crease({ -4, 30, 0, 32, 4, 30 }, -1)
  c:fill(c:S { -6.4, 5, 0, 6.4, 6.2, 5, 6, 10, 0, 11.6, -6.2, 10 }, HIDE, { l = b }) c:side(0, -1, 1):side(2, 1, -1)
  c:fill(c:G { -5, 18, 5, 16, 5, 18, -5, 20 }, HIDE, { l = b, line = false })
  c.T = l.foot
  c:fill(c:S { -3.8, -4, -5, 2, -5, 7, 5, 7, 11.6, 7, 13, 5, 9.6, 2, 5, 0, 3.8, -4 }, HIDE2, { l = b })
  c:side(2, 2, -1):side(-1, -1, 1) c:crease({ -4, 1, 1, 3, 4, 0 }, -1)
  c:set(c:G { -7, 5.2, 15, 5.2, 15, 9, -7, 9 }, 2)
end

local function cloak(c, j, w)
  c.T = j.torso
  c:fill(c:S({ -8, -43, -15, -34, -19 - w, -12, -24 - w * 2, 14, -31 - w * 3, 36, -24 - w * 3, 35, -21 - w * 2, 42, -14 - w * 2, 34, -8 - w, 39, -2, 26, 6, 0, 7, -40 }, 0.6), HOOD, { l = 3 })
  c:side(-3, 0, 1)
  c:crease({ -11, -30, -16 - w, 2, -24 - w * 2.4, 34 }, -1, 1, 5, 5) c:crease({ -5, -20, -9 - w, 10, -14 - w * 2, 32 }, -1, 1, 5, 5)
  c:crease({ -15, -26, -20 - w, 4, -28 - w * 2.6, 32 }, 1, 1, 2, 1)
end
local function quiver(c, j)
  c.T = P.mul(j.torso, P.at(-11, -28, -20))
  for i, q in ipairs { { -3.4, -17 }, { 0, -20 }, { 3.2, -16 }, { -1.4, -14 } } do
    c:fill(c:G { q[1] - 0.6, q[2], q[1] + 0.6, q[2], q[1] + 0.6, -6, q[1] - 0.6, -6 }, WOOD, { l = 4 })
    c:fill(c:S({ q[1], q[2] - 5, q[1] + 2.2, q[2] - 2, q[1] + 1.8, q[2] + 4, q[1], q[2] + 2, q[1] - 1.8, q[2] + 4, q[1] - 2.2, q[2] - 2 }, 0.6), FEATHER, { l = i % 2 == 0 and 3 or 4 })
  end
  c:fill(c:S({ -4.6, -8, 4.6, -8, 3.6, 26, 0, 28, -3.6, 26 }, 0.7), HIDE, { l = 4 })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:fill(c:G { -5.2, -9, 5.2, -9, 4.8, -5, -4.8, -5 }, HIDE2, { l = 4 })
end

local function torso(c, j)
  c.T = j.torso
  c:fill(c:S { -12, -40, -12, -27, -9.4, -13, -10.4, 1, 10.4, 1, 9, -13, 11.4, -27, 10.4, -40, 4, -44, -5, -44 }, CLOTH, { l = 4 })
  c:side(4, 0, -1)
  -- the leather jerkin, buckled at the side
  c:fill(c:S { -10.4, -38, -11.8, -26, -9.4, -12, -11, 5, -1, 8, 2, 4, 5, 8, 11.4, 5, 9.4, -12, 11.6, -26, 9.4, -38, 5, -36, 3, -31, 0, -36 }, HIDE2, { l = 4 })
  c:side(4, 1, -1):side(-2, -1, 1)
  c:crease({ 3, -30, 4, -16, 2, 5 }, -2) c:crease({ -6, -34, -5, -16, -6, 4 }, -1) c:crease({ 8, -33, 8, -16, 8, 4 }, -1)
  c:crease({ -10, -23, -2, -20, 3, -20 }, -1) c:crease({ 4, -20, 10, -23 }, -1)
  c:stamp(2, -27, { "b", ".", ".", "b", ".", ".", "b", ".", ".", "b" }, { b = { STEEL, 5 } })
  -- the strap of the quiver
  c:fill(c:B({ -9, -39, 0, -26, 10, -13 }, 3, 3, 3), HIDE, { l = 4, line = 2 }) c:side(0, 1, -1)
  c:fill(c:G { -2, -29, 2, -25, 0, -22, -4, -26 }, STEEL, { l = 4 })
end
local function belt(c, j, w)
  c.T = j.hip
  c:fill(c:S { -11, -4, 0, -2, 11, -4, 11.4, 0, 0, 2.4, -11.6, 0 }, HIDE, { l = 4 }) c:side(0, 1, -1):side(0, -1, 1)
  c:fill(c:G { 1, -2.4, 6, -3, 6, 2, 1, 2.6 }, STEEL, { l = 4 }) c:set(c:G { 2.6, -1, 4.6, -1, 4.6, 1, 2.6, 1 }, 1)
  c:fill(c:S { -12.4, 0, -7, 0, -6.4, 5, -7.4, 9, -12, 9, -13, 5 }, HIDE2, { l = 4 }) c:side(1, 2, -1) c:crease({ -12.4, 3.4, -7, 3.6 }, 1)
  c:fill(c:S { 7, 0, 11, 0, 11.6, 5, 10, 8, 7, 7 }, HIDE2, { l = 3 }) c:crease({ 7, 3, 11, 3 }, 1)
end

local function head(c, j, mood, w)
  c.T = j.head
  -- the inside of the hood
  c:fill(c:S { -8, -21, 0, -24, 8, -21, 10, -14, 8, -4, 3, 2, -8, 0, -11, -10 }, HOOD, { l = 2 })
  c:fill(c:S { -4, -6, -4.4, 4, 5, 5, 4.4, -5 }, SKIN, { l = 3 })
  c:shade(c:S { -5, -7, 5, -7, 4.5, -1, 0, 1, -4, -2 }, -1)
  c:fill(c:S { -6.8, -14, -5.8, -8, -2.8, -2.6, 1.4, 0.4, 4.4, 1.6, 6.8, 0.6, 8.8, -3.2, 9.4, -7, 9, -10, 9.6, -13, 9, -18, 5, -20, 0, -20, -6, -18 }, SKIN, { l = 4 })
  c:shade(c:S { -8, -20, -3, -20, -2, -12, -1.6, -7, 1, -3, 5, -0.6, 8.8, -1.6, 5, 3, -2, 1, -8, -6 }, -1)
  c:set(c:S { -8, -20, -4, -20, -4, -12, -3, -6, 0, -1, -3, 1, -8, -6 }, 2)
  local ink = P.flat "#1c0f1c"
  local key = { k = { ink, 4 }, w = { P.flat "#efe3cf", 4 }, a = { P.flat "#d8952e", 4 }, A = { P.flat "#8a4c1c", 4 }, m = { P.flat "#8a4648", 4 }, d = { P.flat "#4a1c28", 4 },
    ["3"] = { SKIN, 3 }, ["2"] = { SKIN, 2 }, ["5"] = { SKIN, 5 }, ["6"] = { SKIN, 6 }, b = { HAIR, 2 } }
  if mood == "shut" then
    c:crease({ 0.5, -10, 2.4, -9.4, 4, -10 }, -3) c:crease({ 6, -10, 8, -9.6 }, -3) c:crease({ 3.6, -3, 6, -3 }, -2)
  elseif mood == "hurt" then
    c:stamp(0, -14, { "bb...bb.", "..b.b...", "........", ".kkk.kk.", "k..3..k.", "33..5333", "3....5..", "....33..", "........", "..dwwd..", "..dddd..", "...33..." }, key)
  else
    c:stamp(0, -14, { ".bb.....", "b..b.bbb", "33......", "kkkk.kkk", ".wAk.wAk", "33a35.a.", "..333.3.", "355..6..", "35...3..", "3......3", "3..mmmmd", "33....3.", ".....3.." }, key)
  end
  -- black hair falling out of the hood
  c:fill(c:S({ -7, -19, 1, -22, 9, -19, 9.6, -15, 7.4, -13, 7, -16.4, 5.6, -13.6, 4, -17, 1.6, -11.6, 1.2, -16, -1.4, -9, -2, -14, -4.6, -6, -6.6, -12 }, 0.6), HAIR, { l = 3 })
  c:crease({ 3, -20, 0, -17, -1, -12 }, 1) c:crease({ -2, -20, -4, -15, -4.6, -9 }, 1) c:crease({ 7, -19, 5, -17 }, 1)
  -- the hood
  c:fill(c:S({ 11, -13, 10.6, -19, 7, -24.4, 0, -27, -7, -25.4, -12.4, -20, -14.6 - w * 0.4, -11, -13.6, -2, -9, 4, -2, 5.4, -5, 0, -7.4, -7, -7.6, -14, -5, -19, 0, -21.6, 6, -20.4, 9, -16.6 }, 0.3), HOOD, { l = 4 })
  c:side(3, 3, -1):side(-2, -1, 1)
  c:crease({ 2, -25, -6, -21, -10, -12, -9.4, 0 }, -1, 1, 2, 1) c:crease({ -4, -25, -10, -19.6, -12.6, -10 }, 1, 1, 2, 1)
  c:crease({ -11.6, -8, -10, -2, -6, 3 }, -1)
end
-- the shoulders of the hood, and the scarf pulled down from his mouth
local function cowl(c, j)
  c.T = j.torso
  c:fill(c:S({ -5, -46, -12, -43, -17, -36, -18, -28, -12, -29, -8, -24, -2, -29, 3, -25, 8, -30, 13, -28, 13, -36, 9, -42, 6, -44 }, 0.55), HOOD, { l = 4 })
  c:side(3, 3, -1):side(-1, -2, 1)
  c:crease({ -9, -42, -13, -35, -13, -30 }, -1, 1, 3, 2) c:crease({ -4, -40, -5, -33, -7, -27 }, -1, 1, 2, 2) c:crease({ 7, -40, 8, -32 }, -1, 1, 2, 2)
  c:fill(c:S { -6, -43, -3, -46, 2, -43, 7, -44, 9.6, -46, 10, -42, 6, -38, 0, -37, -5, -39 }, CLOTH, { l = 4 })
  c:side(1, 2, -1):side(0, -1, 1) c:crease({ -4, -42, 1, -40, 8, -42 }, -1)
end

local function arm(c, a, far)
  local b = far and 3 or 4
  c.T = a.up
  c:fill(c:S { -4.4, -4, -5, 8, -4, 25, 4, 25, 5, 8, 4.4, -4 }, CLOTH, { l = b })
  c:side(3, 0, -1):side(-2, -1, 1) c:crease({ -4, 9, 0, 12, 4, 10 }, -1) c:crease({ -3, 18, 1, 20, 4, 18 }, -1)
  c.T = a.fore
  c:fill(c:S { -4, -3, -4.6, 5, -3, 21, 3, 21, 4.4, 5, 4, -3 }, CLOTH, { l = b })
  c:fill(c:S { -4.6, 5, -3.4, 19, 0, 20, 3.4, 19, 4.6, 5, 0, 6 }, HIDE, { l = b }) c:side(3, 0, -1):side(-1, 0, 1)
  c:crease({ -4, 9, 0, 10, 4, 9 }, -1) c:crease({ -4, 14, 0, 15, 4, 14 }, -1)
end
local function hand(c, a, far)
  c.T = P.at(a.h[1], a.h[2])
  c:fill(c:S { -3, -3.4, 0.6, -4, 3.2, -2.4, 3.8, 0.4, 2.6, 3.2, -0.4, 4, -3, 2.8 }, SKIN, { l = 4 })
  c:side(1, 1, -1) c:crease({ -1.6, -1.4, 4, -1.4 }, -1) c:crease({ -1.6, 1.2, 4, 1.2 }, -1)
end
-- the bow stands upright in its own space; pull is how far the string is drawn back (to the left)
local function bow(c, x, y, deg, pull, arrow)
  c.T = P.at(x, y, deg)
  local bend = pull * 0.24
  local top, low = { -9 - bend, -36 + bend * 0.7 }, { -9 - bend, 36 - bend * 0.7 }
  local s = P.flat "#c9bfa4"
  c:fill(c:N { top[1], top[2], -9 - bend - pull, 0 }, s, { line = false }) c:fill(c:N { -9 - bend - pull, 0, low[1], low[2] }, s, { line = false })
  c:fill(c:B({ -6 - bend, -40 + bend * 0.7, -9 - bend, -36 + bend * 0.7, -3 - bend * 0.4, -22, 2, -10, 1.4, 0, 2, 10, -3 - bend * 0.4, 22, -9 - bend, 36 - bend * 0.7, -6 - bend, 40 - bend * 0.7 }, 1.6, 4.2, 1.6), WOOD, { l = 4 })
  c:side(1, 0, -1):side(-1, 0, 1)
  c:fill(c:G { -1, -6, 3.4, -6, 3.4, 6, -1, 6 }, HIDE2, { l = 4 })
  if arrow then
    local a = -9 - bend - pull
    c:fill(c:G { a, -0.6, a + 44, -0.6, a + 44, 0.6, a, 0.6 }, WOOD, { l = 5 })
    c:fill(c:G { a + 43, -2, a + 50, 0, a + 43, 2 }, STEEL, { l = 5 })
    c:fill(c:G { a, -2.4, a + 6, -1, a + 6, 1, a, 2.4 }, FEATHER, { l = 4 })
  end
end

local POSES = {
  idle = function(f)
    local b = ({ 0, 1, 1, 0 })[f.frame]
    return { hip = { 114, 147 + b }, lean = 5, head = -2, nh = { 117, 141 + b }, nb = -1, fh = { 146, 138 + b }, fb = -1, nf = { 98, 219 }, ff = { 134, 217 }, wind = ({ 0, 0.5, 1, 0.6 })[f.frame], bow = { 24, 0 } }
  end,
  attack = function(f)
    return ({
      { hip = { 110, 150 }, lean = -4, head = 2, nh = { 102, 102 }, nb = 1, ns = 0.86, fh = { 155, 104 }, fb = -1, nf = { 90, 219 }, ff = { 136, 217 }, wind = 0.4, bow = { 0, 38 }, arrow = true },
      { hip = { 112, 150 }, lean = 0, head = 0, nh = { 92, 98 }, nb = 1, fh = { 158, 104 }, fb = -1, nf = { 90, 219 }, ff = { 138, 217 }, wind = 1.6, bow = { 4, -1 }, shot = { 176, 104 } },
      { hip = { 112, 150 }, lean = 2, head = 0, nh = { 90, 104 }, nb = 1, fh = { 157, 108 }, fb = -1, nf = { 90, 219 }, ff = { 138, 217 }, wind = 1.2, bow = { 12, 0 } },
    })[f.frame]
  end,
  hurt = function()
    return { hip = { 106, 151 }, lean = -16, head = -8, nh = { 114, 128 }, nb = -1, fh = { 138, 126 }, fb = -1, nf = { 88, 219 }, ff = { 128, 217, -6 }, wind = -1, mood = "hurt", bow = { 40, 0 } }
  end,
  dodge = function()
    return { hip = { 98, 168 }, lean = -16, head = 12, nh = { 66, 172 }, nb = -1, fh = { 128, 138 }, fb = -1, nf = { 70, 219 }, ff = { 140, 217 }, wind = -1.8, bow = { 62, 0 } }
  end,
  protect = function()
    return { hip = { 116, 157 }, lean = 8, head = -2, nh = { 150, 122 }, nb = -1, fh = { 150, 124 }, fb = -1, nf = { 82, 219 }, ff = { 142, 217 }, wind = 2, knife = true }
  end,
  dead = function()
    return { hip = { 114, 147 }, lean = -2, head = -6, nh = { 98, 152 }, nb = -1, fh = { 136, 150 }, fb = 1, nf = { 104, 220, 26 }, ff = { 120, 219, 32 }, wind = -1.4, mood = "shut", bow = { 12, 0 }, base = P.at(-20, 322, -90) }
  end,
}
local function draw(f)
  local p = POSES[f.anim](f)
  local c = P.new(240, 240)
  P.base = p.base
  local j = B.solve(dims, p)
  local w = p.wind
  cloak(c, j, w)
  quiver(c, j)
  arm(c, j.far, true)
  leg(c, j.fleg, true)
  leg(c, j.nleg)
  torso(c, j)
  belt(c, j, w)
  if p.bow then bow(c, j.far.h[1], j.far.h[2], p.bow[1], p.bow[2], p.arrow) end
  hand(c, j.far, true)
  if p.shot then
    c.T = P.at(p.shot[1], p.shot[2], 2)
    c:fill(c:S { -14, 0, 8, -3, 34, 0, 8, 3 }, P.ramp "7a69a6 7a69a6 7a69a6 b3a4d3 e2d8f2 ffffff", { l = 4, line = false }) c:side(0, 2, 1)
    c:fill(c:G { 18, -0.8, 48, -0.8, 48, 0.8, 18, 0.8 }, WOOD, { l = 5 })
    c:fill(c:G { 47, -2.4, 56, 0, 47, 2.4 }, STEEL, { l = 6 })
  end
  head(c, j, p.mood, w)
  cowl(c, j)
  if p.knife then
    c.T = P.at(j.near.h[1], j.near.h[2], -68)
    c:fill(c:S { 4, -2, 22, -2.6, 32, 1, 22, 2.4, 4, 2 }, STEEL, { l = 5 }) c:shade(c:G { 4, 0.4, 34, 0.4, 34, 4, 4, 4 }, -1)
    c:fill(c:G { 2.4, -4, 5, -4, 5, 4, 2.4, 4 }, HIDE, { l = 5 })
  end
  arm(c, j.near)
  hand(c, j.near)
  P.base = nil
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("rook", { path = "characters/rook", w = 240, h = 240, anchor = { 115, 226 }, draw = draw, anims = {
  idle = { frames = 4, fps = 6 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 }, dodge = { frames = 1 }, protect = { frames = 1 }, dead = { frames = 1 } } })
