-- Mira, the elf who reads everything: an ash-blond braid, a green coat with bronze edges, a staff with a caged ember.
local P, B = require("paint"), require("body")
local ramp = P.ramp
local COAT = ramp "0e1418 142629 1c403d 2c6353 4f8f73 9bd1a6"
local LINING = ramp "120f16 1f1a26 30283a 463b52 67597a 9a8ab0"
local SHIRT = ramp "2a1c22 5c4448 8f7468 c2a88c e3d0b0 fbf2d8"
local HIDE = ramp "1a0f14 2f1c1f 4b2e2a 6d4634 976b47 c79c68"
local BRONZE = ramp "22131a 4d2e24 80542f b57f3e dcb161 f9e6a4"
local SKIN = ramp "42202f 8f5160 c58483 ecc0a3 fadcc0 fff3e0"
local HAIR = ramp "2b1c22 543f3e 86705c b9a27e dfcda2 fbf4d8"
local WOOD = ramp "160e13 2b1d20 45302c 654a3a 8d6c50 bb9a72"
local FIRE = ramp "7a1f1c b8351f e8622a ff9a3c ffd06a fff6cf"
B.fire = FIRE

local function leg(c, l, far)
  local b = far and 3 or 4
  c.T = l.up
  c:fill(c:S { -7, -6, -7.5, 8, -5.5, 24, -4.5, 36, 4.5, 36, 5.5, 24, 7, 8, 7, -6 }, LINING, { l = b })
  c:side(3, 0, -1):side(-2, 0, 1)
  c.T = l.low
  c:fill(c:S { -4.5, -3, -6, 9, -4, 22, -3, 34, 3, 34, 3.5, 22, 5, 9, 4.5, -3 }, HIDE, { l = b })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:crease({ 2.5, 4, 2.5, 30 }, -1)
  for k = 0, 3 do c:set(c:G { 1, 8 + k * 6, 4, 7 + k * 6, 4, 8 + k * 6, 1, 9 + k * 6 }, 6) end
  c:fill(c:S { -5.5, 0, 0, -1, 5, 0, 5, 3, 0, 4, -5.5, 3 }, HIDE, { l = b }) c:side(0, -1, 1)
  c.T = l.foot
  c:fill(c:S { -3.4, -4, -4.6, 2, -4.4, 7, 4, 7, 9.4, 7, 10.6, 5.4, 8, 2.6, 4.4, 0.4, 3.2, -4 }, HIDE, { l = b })
  c:side(2, 2, -1):side(-1, -1, 1)
  c:set(c:G { -7, 5.2, 14, 5.2, 14, 9, -7, 9 }, 2)
end

local function coatback(c, j, w)
  c.T = j.torso
  c:fill(c:S({ -10, -34, -13, -8, -16 - w, 14, -21 - w * 3, 44, -26 - w * 4, 65, -14 - w * 3, 68, 0 - w * 2, 64, 13 - w, 67, 13, 40, 10, -4, 8, -34 }, 0.7), COAT, { l = 2 })
  c:crease({ -8, 6, -12 - w * 2, 62 }, 1, 1, 3, 3) c:crease({ 3, 6, 3 - w, 62 }, 1, 1, 3, 3)
end
-- the two halves of the coat below the belt
local function coatfront(c, j, w)
  c.T = j.hip
  c:fill(c:S({ 2, -2, 9, -3, 12, 8, 15 - w, 30, 18 - w * 2, 60, 13 - w * 2, 63, 8 - w, 60, 7 - w, 34, 4, 12 }, 0.7), COAT, { l = 3 })
  c:side(-2, 0, 1)
  c:crease({ 9, 4, 11 - w, 30, 13 - w, 58 }, -1, 1, 3, 4)
  c:crease({ 4.5, 6, 7.4 - w, 32, 8.6 - w, 57 }, 0)
  c:fill(c:B({ 3, 2, 6.8 - w * 0.7, 32, 8.4 - w, 58 }, 2, 2, 2), BRONZE, { l = 4, line = false })
  c:fill(c:S({ 2, -2, -10, -3, -13 - w, 10, -17 - w * 2, 36, -23 - w * 3, 61, -17 - w * 3, 65, -11 - w * 2, 63, -5 - w * 2, 67, -3 - w, 44, 0, 18 }, 0.7), COAT, { l = 4 })
  c:side(-3, 0, 1):side(3, 0, -1)
  c:crease({ -7, 2, -12 - w, 28, -16 - w * 3, 62 }, -1, 1, 4, 5) c:crease({ -2, 6, -5 - w, 34, -9 - w * 2, 62 }, -1, 1, 3, 4)
  c:crease({ -10, 6, -15 - w, 32, -20 - w * 3, 60 }, 1, 1, 2, 1)
  c:fill(c:B({ 1, 2, -1.2 - w * 0.7, 26, -3.6 - w, 46, -5.6 - w * 2, 65 }, 2, 2, 2), BRONZE, { l = 4, line = false })
  c:crease({ 2, 2, -0.4 - w * 0.7, 26, -2.8 - w, 46 }, -1)
end

local function torso(c, j)
  c.T = j.torso
  c:fill(c:S { -10.5, -38, -11, -27, -8.5, -14, -10, 0, 10, 0, 8, -14, 10.5, -26, 9, -38, 4, -42, -4, -42 }, SHIRT, { l = 4 })
  c:side(3, 0, -1)
  c:shade(c:S { -8, -22, 0, -19, 5, -20, 9, -23, 9, -14, -8, -14 }, -1)
  c:crease({ 3, -38, 4.5, -29, 3, -20 }, -1) c:crease({ -2, -36, -1, -28 }, -1)
  -- the coat over it, open in a deep V
  c:fill(c:S { -4, -43, -11, -39, -12, -27, -9, -14, -10.5, 0, -2, 0, 1, -14, 0, -24, -3, -34 }, COAT, { l = 4 })
  c:side(3, 0, -1):side(-2, -1, 1) c:crease({ -9, -34, -6, -24, -6, -8 }, -1, 1, 2, 2) c:crease({ -4, -20, -9, -16 }, -1)
  c:fill(c:B({ -3.4, -42, -1.6, -33, 1, -24, 1.6, -14, -0.6, -1 }, 2, 2, 2), BRONZE, { l = 4, line = false })
  c:fill(c:S { 5, -42, 10, -39, 11.5, -27, 9, -14, 10.5, 0, 5, 0, 5, -14, 7, -24, 6.4, -34 }, COAT, { l = 3 })
  c:side(-2, 0, 1)
  c:fill(c:B({ 5, -41, 6, -33, 6.4, -24, 4.8, -14, 5, -1 }, 2, 2, 2), BRONZE, { l = 3, line = false })
  -- the wide belt, laced
  c:fill(c:S { -10, -12, 0, -10, 9.5, -12, 10.5, -2, 0, 0.5, -11, -2 }, HIDE, { l = 4 })
  c:side(4, 1, -1):side(-1, -1, 1) c:crease({ -10, -9, 0, -7, 10, -9 }, 1) c:crease({ -10.5, -4, 0, -2, 10.5, -4 }, -1)
  c:stamp(1, -9, { "b.b", ".b.", "b.b", ".b.", "b.b" }, { b = { BRONZE, 5 } })
end
local function belt(c, j, w)
  c.T = j.hip
  -- the book at her hip
  c:fill(c:G { -14 - w, 4, -4 - w, 6, -5 - w * 2, 19, -15 - w * 2, 17 }, HIDE, { l = 4 }) c:side(2, 2, -1):side(-1, -1, 1)
  c:fill(c:G { -4.6 - w, 7, -3 - w, 7.4, -4 - w * 2, 18, -5.4 - w * 2, 18 }, SHIRT, { l = 5, line = false })
  c:stamp(-11 - w * 1.5, 9, { ".b.", "bbb", ".b." }, { b = { BRONZE, 5 } })
end

local function head(c, j, mood, w)
  c.T = j.head
  c:fill(c:S { -4, -6, -4, 4, 5, 5, 4, -5 }, SKIN, { l = 3 })
  c:shade(c:S { -5, -7, 5, -7, 4.5, -1, 0, 1, -4, -2 }, -1)
  -- hair behind
  c:fill(c:S { -9, -20, -12, -12, -12.4, -2, -14 - w, 8, -12.6 - w * 1.6, 17, -9 - w, 12, -6 - w, 15, -3, 6, -2, -14 }, HAIR, { l = 3 }) c:side(-2, 0, 1) c:crease({ -8, -12, -8.4, 0, -10 - w, 12 }, -1, 1, 2, 1) c:crease({ -5, -8, -5.4, 2, -6.4 - w, 11 }, -1, 1, 2, 1)
  -- the face
  c:fill(c:S { -6.5, -14, -5.6, -8, -2.5, -3, 1.5, 0, 4.6, 1.4, 6.6, 0.6, 8.6, -3.4, 9.2, -7, 8.8, -10, 9.4, -13, 8.6, -18, 5, -21, 0, -21, -6, -19 }, SKIN, { l = 4 })
  c:shade(c:S { -8, -14, -4, -13, -2.6, -8, 0, -3.6, 5, -1, 8.6, -2, 5, 3, -2, 1, -8, -6 }, -1)
  local ink = P.flat "#2c1424"
  local key = { k = { ink, 4 }, w = { P.flat "#f6ece0", 4 }, g = { P.flat "#3f9a6c", 4 }, G = { P.flat "#1d5a4a", 4 }, m = { P.flat "#a84a54", 4 }, d = { P.flat "#5a2230", 4 },
    ["3"] = { SKIN, 3 }, ["2"] = { SKIN, 2 }, ["5"] = { SKIN, 5 }, ["6"] = { SKIN, 6 }, b = { HAIR, 2 } }
  if mood == "shut" then
    c:crease({ 0, -9.5, 2, -8.8, 3.6, -9.5 }, -3) c:crease({ 6, -9.5, 8, -9.2 }, -3) c:crease({ 4, -2.6, 6, -2.6 }, -2)
  elseif mood == "hurt" then
    c:stamp(0, -13, { "..bb.b..", "bb....bb", "k.......", ".kkk.kk.", "k..3..k.", "33...633", ".....3..", "........", "...ddd..", "...dwd..", "....3..." }, key)
  else
    c:stamp(0, -13, { ".bbb..bb", "b.......", ".kkk.kkk", "k3kkk3kk", "kwGg.wGg", ".wgg.wg.", "..33..3.", "355..6..", "35...3..", "........", "...mdm..", "....m...", "...3...." }, key)
  end
  -- the ear, long and pointed
  c:fill(c:S { -2, -9.5, -4.6, -7.6, -7.4, -10, -13.4, -14.6, -6.6, -13.6, -3, -12.6 }, SKIN, { l = 4, line = 2 })
  c:crease({ -4, -10, -7, -11.6, -10, -13 }, -1)
  -- hair: parted, one lock over the brow, drawn back over the ear
  c:fill(c:S { 9, -13, 10.6, -17, 8.6, -22.5, 3, -25, -4, -24.5, -9.5, -20.5, -11.4, -14, -7, -15.6, -4, -14, -3, -9, -2, -5, -1, -9, 0, -14, 3, -18, 6, -18.4, 8, -16 }, HAIR, { l = 4 })
  c:side(1, 2, -1)
  c:crease({ 5, -24, 0, -20, -3, -14 }, -1) c:crease({ 3, -24, -4, -21, -8, -16 }, -1) c:crease({ 6, -23, 8.6, -19, 9, -15 }, -1)
  c:crease({ 1, -24, -5, -21.6, -9, -17 }, 1, 1, 2, 1) c:crease({ 6, -22, 3, -20.5, 0, -17 }, 1) c:crease({ -2, -18, -2.4, -9 }, 1)
  c:set(c:B({ -1, -22.5, -4, -21, -7, -18 }, 1, 1.6, 0), 6)
end
-- the braid over her shoulder
local function braid(c, j, w)
  c.T = P.mul(j.torso, P.at(0, 0))
  local pts = { { -5.4, -39, 3.6 }, { -6, -33.6, 3.8 }, { -6 - w * 0.3, -28, 3.7 }, { -5.6 - w * 0.6, -22.6, 3.4 }, { -5.2 - w, -17.6, 3 } }
  for i = #pts, 1, -1 do
    local q = pts[i]
    c:fill(c:S { q[1] - q[3], q[2] - 3.4, q[1] + q[3], q[2] - 3.4, q[1] + q[3] * 0.8, q[2] + 1.6, q[1], q[2] + 4, q[1] - q[3] * 0.8, q[2] + 1.6 }, HAIR, { l = 4, line = 2 })
    c:side(2, 1, -1):side(-1, -1, 1)
  end
  local q = pts[#pts]
  c:fill(c:G { q[1] - 2.4, q[2] + 3, q[1] + 2.4, q[2] + 3, q[1] + 2, q[2] + 6, q[1] - 2, q[2] + 6 }, BRONZE, { l = 4 })
  c:fill(c:S { q[1] - 1.8, q[2] + 7, q[1] + 1.8, q[2] + 7, q[1] + 2.4 - w, q[2] + 12, q[1] - w * 2, q[2] + 16, q[1] - 2.4 - w, q[2] + 12 }, HAIR, { l = 3 })
end

local function arm(c, a, far, w)
  local b = far and 3 or 4
  -- the wide sleeve hangs from the wrist
  local ex, ey, hx, hy = a.e[1], a.e[2], a.h[1], a.h[2]
  c.T = a.up
  c:fill(c:S { -5, -3, -5.4, 8, -4.6, 24, 4.6, 24, 5, 8, 4.4, -3 }, COAT, { l = b })
  c:side(3, 0, -1):side(-2, -1, 1) c:crease({ -4, 14, 0, 16, 4, 13 }, -1)
  local dx, dy = hx - ex, hy - ey
  local l = math.sqrt(dx * dx + dy * dy)
  dx, dy = dx / l, dy / l
  local wx, wy = hx - dx * 3, hy - dy * 3
  c.T = P.at(0, 0)
  local drop = 15 + (w or 0)
  c:fill(c:S { ex - dy * -4 - dx * 3, ey - dx * 4 - dy * 3, wx + dy * 4.5, wy - dx * 4.5, wx - dy * 3 + 1, wy + 5, wx - (w or 0) * 2 - 1, wy + drop, wx - dx * 8 - (w or 0) * 3, wy - dy * 4 + drop - 1, ex - 2, ey + 6, ex - 5, ey + 1 }, COAT, { l = b })
  c:side(2, 2, -1):side(-1, -2, 1)
  c:crease({ ex, ey, wx - dx * 5, wy + drop * 0.7 }, -1, 1, 2, 2) c:crease({ (ex + wx) / 2, (ey + wy) / 2, wx - 1, wy + drop * 0.6 }, -1)
  c:fill(c:B({ wx + dy * 4, wy - dx * 4, wx + 1, wy + 5, wx - (w or 0) * 2 - 0.5, wy + drop }, 2.4, 2.4, 2), BRONZE, { l = b, line = false })
end
-- hands: open under the ember, or closed round the staff
local function palm(c, a, deg)
  c.T = P.at(a.h[1], a.h[2], deg or 0)
  c:fill(c:S { -3, -2, 1, -2.4, 5, -3.6, 8.6, -5, 9, -3.6, 6, -1, 8, -0.6, 7, 1, 4, 2.4, 0, 2.6, -3, 2 }, SKIN, { l = 4 })
  c:side(0, 1, -1)
end
local function grip(c, a, far)
  c.T = P.at(a.h[1], a.h[2])
  c:fill(c:S { -3, -4, 2, -4.4, 4, -2, 4, 3, 1, 4.6, -3, 4 }, SKIN, { l = far and 4 or 4 })
  c:side(1, 1, -1) c:crease({ -2, -1.4, 4, -1.4 }, -1) c:crease({ -2, 1.4, 4, 1.4 }, -1)
end
local function staff(c, x, y, deg, up, down, hot)
  c.T = P.at(x, y, deg)
  c:fill(c:S { -1.4, -up, 1.4, -up, 1.8, -up * 0.4, 1.2, 0, 1.7, down * 0.5, 1.1, down, -1.1, down, -1.5, down * 0.5, -1.8, 0, -1.3, -up * 0.5 }, WOOD, { l = 4 })
  c:side(1, 0, -1)
  c:fill(c:G { -2, down - 5, 2, down - 5, 1, down + 1, -1, down + 1 }, BRONZE, { l = 3 })
  -- the claws and what they hold
  local t = -up
  c:fill(c:O(0, t - 8, 3.6, 4.6), FIRE, { l = 4 }) c:side(1, 2, -1) c:set(c:O(-0.6, t - 9, 1.6, 2), 6)
  if hot > 0 then c:set(c:O(0, t - 8, 2.4, 3), 6) end
  c:fill(c:B({ 0, t + 3, -5, t - 2, -7, t - 8, -4.4, t - 16 }, 3, 2.6, 0.6), WOOD, { l = 4 }) c:side(-1, 0, 1)
  c:fill(c:B({ 0, t + 3, 5, t - 2, 7, t - 8, 5, t - 13 }, 3, 2.6, 0.6), WOOD, { l = 3 })
  c:fill(c:G { -2.6, t + 1, 2.6, t + 1, 2.6, t + 4, -2.6, t + 4 }, BRONZE, { l = 4 })
end
-- a flame of size s that leans with the wind
local function flame(c, x, y, s, lean, seed)
  c.T = P.at(x, y, lean, s)
  local k = seed % 2 == 0 and 1 or -1
  c:fill(c:S { 0, 5, -4, 3, -5, -1, -3, -4, -3.4, -8, -0.6, -6, k, -13, 2, -6.4, 4.4, -8, 4, -3, 5, 0, 4, 3 }, FIRE, { l = 3, line = false })
  c:shade(c:S { 0, 4.4, -3, 2, -2.6, -2, -0.6, -3, k * 0.6, -8, 2, -3, 3.4, 0, 2.6, 3 }, 1)
  c:shade(c:S { 0, 4, -1.8, 2, -1.2, -1, 0.4, -4, 1.8, 0, 1.6, 2.6 }, 2)
end
B.flame = flame

local POSES = {
  idle = function(f)
    local b = ({ 0, 1, 1, 0 })[f.frame]
    return { hip = { 114, 149 + b }, lean = 2, nh = { 121, 134 + b }, nb = -1, fh = { 145, 128 + b }, fb = -1, nf = { 104, 219 }, ff = { 127, 217 }, wind = ({ 0, 0.5, 1, 0.6 })[f.frame],
      staff = { 0, 42, 93 - b }, ember = { 132, 120 - b * 2, 0.62, f.frame } }
  end,
  attack = function(f)
    return ({
      { hip = { 108, 151 }, lean = -8, head = 6, nh = { 70, 110 }, nb = 1, fh = { 138, 118 }, fb = -1, nf = { 94, 219 }, ff = { 126, 217 }, wind = -0.4, staff = { 8, 44, 84 }, ember = { 62, 96, 1.05, 1 }, palm = -120 },
      { hip = { 122, 153 }, lean = 13, head = -6, nh = { 164, 117 }, nb = -1, fh = { 134, 130 }, fb = -1, fs = 0.9, nf = { 88, 219, 6 }, ff = { 146, 217 }, wind = 2.4, staff = { -18, 44, 84 }, hot = 1, burst = { 184, 112, 1.5 }, palm = -8 },
      { hip = { 122, 154 }, lean = 15, head = -8, nh = { 166, 120 }, nb = -1, fh = { 134, 132 }, fb = -1, fs = 0.9, nf = { 88, 219, 6 }, ff = { 146, 217 }, wind = 1.7, staff = { -18, 44, 84 }, hot = 1, ember = { 184, 115, 0.8, 2 }, palm = -8 },
    })[f.frame]
  end,
  hurt = function()
    return { hip = { 106, 152 }, lean = -16, head = -10, nh = { 108, 128 }, nb = -1, fh = { 136, 128 }, fb = -1, nf = { 92, 219 }, ff = { 124, 217, -6 }, wind = -1, mood = "hurt", staff = { 18, 44, 80 }, palm = 40 }
  end,
  dodge = function()
    return { hip = { 100, 160 }, lean = -24, head = 14, nh = { 74, 142 }, nb = -1, fh = { 124, 134 }, fb = -1, nf = { 78, 219 }, ff = { 134, 217 }, wind = -1.5, staff = { 26, 44, 74 }, palm = 140 }
  end,
  protect = function()
    return { hip = { 114, 154 }, lean = 9, head = -4, nh = { 150, 112 }, nb = -1, fh = { 134, 134 }, fb = -1, nf = { 86, 219 }, ff = { 138, 217 }, wind = 1.8, staff = { -6, 44, 84 }, hot = 1, palm = -50, ward = { 172, 118 } }
  end,
  dead = function()
    return { hip = { 114, 149 }, lean = -2, head = -8, nh = { 100, 154 }, nb = -1, fh = { 136, 146 }, fb = 1, nf = { 106, 219, 26 }, ff = { 119, 218, 32 }, wind = -0.8, mood = "shut", palm = 90, staff = { 6, 60, 70 },
      base = P.at(-18, 322, -90) }
  end,
}
local WARD = ramp "2f7f86 2f7f86 4fb0ae 86d8cc c4f4e4 ffffff"
local function draw(f)
  local p = POSES[f.anim](f)
  local c = P.new(240, 240)
  P.base = p.base
  local j = B.solve(B.woman, p)
  local w = p.wind
  coatback(c, j, w)
  leg(c, j.fleg, true)
  leg(c, j.nleg)
  torso(c, j)
  coatfront(c, j, w)
  belt(c, j, w)
  arm(c, j.far, true, w)
  if p.staff then staff(c, j.far.h[1] + 1, j.far.h[2], p.staff[1], p.staff[2], p.staff[3], p.hot or 0) end
  grip(c, j.far, true)
  head(c, j, p.mood, w)
  -- the collar
  c.T = j.torso
  c:fill(c:S { -10.5, -37, -9, -42, -5, -42, -3.4, -39, -1, -34, -4, -33, -8, -34 }, COAT, { l = 4 }) c:side(1, 1, -1):side(-1, -1, 1)
  c:fill(c:S { 5.4, -34, 6.4, -39, 8, -41, 10, -37, 8, -33 }, COAT, { l = 3 }) c:side(-1, -1, 1)
  if f.anim ~= "attack" and f.anim ~= "protect" then braid(c, j, w) end
  palm(c, j.near, p.palm or -14)
  arm(c, j.near, false, w)
  if p.ember then flame(c, p.ember[1], p.ember[2], p.ember[3], -w * 6, p.ember[4]) end
  if p.burst then
    local x, y, s = p.burst[1], p.burst[2], p.burst[3]
    flame(c, x + 2, y, s * 1.3, 82, 1) flame(c, x - 4, y - 5, s * 0.7, 40, 2) flame(c, x - 3, y + 6, s * 0.7, 118, 1)
    c.T = P.at(0, 0)
    for _, q in ipairs { { 26, -14, 1.6 }, { 36, 6, 1.3 }, { 18, 15, 1.4 }, { 10, -20, 1.1 }, { 42, -5, 1 } } do c:fill(c:O(x + q[1], y + q[2], q[3]), FIRE, { l = 5, line = false }) end
  end
  if p.ward then
    c.T = P.at(p.ward[1], p.ward[2])
    c:fill(c:S { -6, -46, 6, -30, 11, 0, 6, 32, -6, 48, 2, 30, 6, 0, 2, -28 }, WARD, { l = 4, line = false })
    c:side(-2, 0, 1) c:side(2, 0, -1)
    for _, q in ipairs { { -5, -14 }, { -6, 4 }, { -4, 20 } } do c:fill(c:G { q[1], q[2] - 4, q[1] + 3, q[2], q[1], q[2] + 4, q[1] - 3, q[2] }, WARD, { l = 5, line = false }) end
  end
  P.base = nil
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("mira", { path = "characters/mira", w = 240, h = 240, anchor = { 115, 226 }, draw = draw, anims = {
  idle = { frames = 4, fps = 6 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 }, dodge = { frames = 1 }, protect = { frames = 1 }, dead = { frames = 1 } } })
