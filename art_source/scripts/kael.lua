-- Kael, who goes first: a worn sellsword in half a suit of plate and a torn red cape.
local P, B = require("paint"), require("body")
local ramp = P.ramp
local STEEL = ramp "17141f 2d2c3f 4a4f63 76808d adb9bf eef1e6"
local DARKST = ramp "15121c 23212f 363747 50566a 747f90 a9b4bb"
local WINE = ramp "1d0a18 3a0f25 5f172c 8a2736 b2433f d97a5c"
local CLOTH = ramp "17131d 25202e 383142 51475a 6f6372 948895"
local HIDE = ramp "1a0f14 301d1e 4c2f29 6d4633 966943 c49a64"
local SKIN = ramp "3b1a2b 7e4452 b77568 dfa886 f3cba6 ffe9cd"
local HAIR = ramp "1a1018 2f1c22 4a2c29 6b4233 91603f b98a5a"
local GOLD = ramp "24141a 553322 87572b bb8538 e0b557 f8e39b"
local BLADE = ramp "1b1a26 454c62 78869a a9b8c2 d5e0e0 f8fcf4"

local function leg(c, l, far)
  local b = far and 3 or 4
  c.T = l.up
  c:fill(c:S { -8, -6, -8.5, 8, -6.5, 24, -5, 38, 5, 38, 6.5, 24, 8, 8, 8, -6 }, CLOTH, { l = b })
  c:side(4, 0, -1):side(-2, -1, 1)
  c:crease({ -6, 12, 0, 16, 5, 14 }, -1) c:crease({ -5, 27, 0, 29, 5, 26 }, -1)
  if not far then c:crease({ -4, 20, 1, 22, 4, 20 }, -1) end
  -- a plate on the thigh, on two straps
  c:fill(c:G { -5.5, 13, 6, 13, 5.5, 16, -5.5, 16 }, HIDE, { l = b })
  c:fill(c:S { -4, 4, 2, 3, 8, 5, 7.5, 20, 6, 33, 1, 36, -4, 33, -5, 14 }, STEEL, { l = b })
  c:side(3, 1, -1):side(-2, -2, 1)
  c:crease({ 2, 6, 2.5, 16, 1.5, 28 }, 1)
  c.T = l.low
  -- the greave and the calf behind it
  c:fill(c:S { -5, -3, -6.5, 9, -5, 22, -3.5, 35, 4, 35, 4, 22, 5.5, 9, 5, -3 }, HIDE, { l = b - 1 })
  c:fill(c:S { -3, 1, -3.5, 12, -2.5, 24, -2.5, 34, 4.5, 35, 4.5, 24, 6.5, 11, 6, 1 }, STEEL, { l = b })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:crease({ 2.5, 4, 3, 16, 2, 33 }, 1)
  c:crease({ -3, 30, 1, 31, 5, 30 }, -2)
  c:fill(c:G { -6, 9, -3, 9, -3, 12, -6, 12 }, HIDE, { l = b, line = false })
  c:fill(c:G { -5, 21, -2, 21, -2, 24, -5, 24 }, HIDE, { l = b, line = false })
  -- the knee
  c:fill(c:S { -4, -5, 1, -7, 6, -5, 7.5, 0, 6, 5, 1, 7, -4, 4, -5, 0 }, STEEL, { l = b })
  c:side(3, 3, -1):side(-2, -2, 1)
  c:crease({ -4, 1, 1, 3, 7, 1 }, -1)
  c:set(c:O(1.5, -2.5, 1.4), far and 5 or 6)
  -- the plated boot
  c.T = l.foot
  c:fill(c:S { -4, -5, -5.5, 1, -5.5, 6.5, 13, 7, 15, 5.5, 13, 3, 8, 0.5, 4.5, -2, 4, -5 }, STEEL, { l = b })
  c:side(3, 2, -1):side(-1, -1, 1)
  c:shade(c:S { -6, -5, -2, -5, -1, 0, 2, 4, 2, 8, -7, 8 }, -1)
  c:crease({ -1, 5, 2, 1, 4.5, -2 }, -2) c:crease({ 3, 6, 5, 2, 7, 0 }, -2) c:crease({ 7, 6, 9, 3, 10, 1.5 }, -2) c:crease({ 11, 6, 12, 3 }, -2)
  c:set(c:G { -7, 5.5, 16, 5.5, 16, 9, -7, 9 }, 2)
end

local function head(c, j, mood)
  c.T = j.head
  -- the neck
  c:fill(c:S { -5, -6, -5.5, 4, 5, 5, 5, -5 }, SKIN, { l = 3 })
  c:side(3, 0, -1)
  c:shade(c:S { -6, -7, 6, -7, 5, -1, 0, 1, -4, -2 }, -1)
  -- hair behind
  c:fill(c:S { -10, -17, -11, -9, -9, -3, -6, -1, -4, -6, -4, -16 }, HAIR, { l = 2 })
  -- the skull and the jaw, turned a little to the right
  c:fill(c:S { -7, -14, -6, -8, -3, -2.5, 1, 0.5, 4, 1.2, 7, 0.4, 9, -3, 9.6, -7, 9.2, -10, 9.8, -13, 9, -18, 5, -21, 0, -21, -6, -19 }, SKIN, { l = 4 })
  c:shade(c:S { -8, -14, -4, -13, -3, -8, 0, -3, 6, -0.5, 9, -1, 5, 3, -2, 1, -8, -6 }, -1)
  c:shade(c:S { -4, -5, -1, -5, 2, -3, 6, -2.4, 9.5, -4, 9, 3, -1, 3 }, 0)
  c:set(c:S { -2, -4, 1, -3.6, 3, -2, 7, -2, 9.4, -4.5, 9, 2, 1, 2 }, 3)
  c:set(c:S { -3, -3, 1, -1.5, 5, -0.5, 8, -1, 7, 3, 0, 3 }, 2)
  local ink, white, iris = P.flat "#2a1320", P.flat "#efe3d6", P.flat "#5c86a0"
  local key = { k = { ink, 4 }, w = { white, 4 }, i = { iris, 4 }, ["3"] = { SKIN, 3 }, ["2"] = { SKIN, 2 }, ["4"] = { SKIN, 4 }, ["5"] = { SKIN, 5 }, ["6"] = { SKIN, 6 }, d = { P.flat "#5a2230", 4 } }
  if mood == "shut" then
    c:crease({ 0.5, -10.5, 3, -10, 4, -10.5 }, -3) c:crease({ 6, -10.5, 8, -10.5 }, -3) c:crease({ 3, -3.5, 6, -3.5 }, -2)
  elseif mood == "hurt" then
    c:stamp(0, -14, {
      "k....kk.",
      ".kk5k...",
      "...k5kk.",
      ".kkk.kk.",
      "3..3.3..",
      ".55..65.",
      ".5...23.",
      "...dddd.",
      "...dwwd.",
      "...3dd..",
    }, key)
  else
    c:stamp(0, -14, {
      "kk...kk.",
      "3kkk.3kk",
      "333.5333",
      "kkkk5kkk",
      ".wik.wik",
      "..33533.",
      ".5...6..",
      ".....23.",
      "........",
      "..2dkd2.",
      "...55...",
    }, key)
  end
  c:stamp(0, -8, { "6..", ".6.", ".66", "..6" }, key)                                     -- an old scar over the cheek
  c:fill(c:S { -5.5, -11, -3, -12.5, -1.5, -10, -3, -6, -5, -6.5 }, SKIN, { l = 4, line = 2 }) -- the ear
  c:crease({ -4, -10, -3, -8 }, -1)
  -- hair: short at the side, long on top, blown back
  local w = j.wind or 0
  c:fill(c:S { 9, -15, 10.5, -19, 8, -24, 2, -26, -5, -25, -10, -21, -12 - w, -15, -11, -9, -13 - w, -5, -8, -6, -6, -10, -4, -13, -1, -17, 2, -15, 3, -18, 6, -14.5, 7, -17.5 }, HAIR, { l = 4 })
  c:side(2, 3, -1)
  c:crease({ 3, -24, -3, -21, -6, -14 }, -1) c:crease({ 7, -22, 3, -21, 1, -17 }, -1) c:crease({ -6, -23, -10, -17, -10, -10 }, -1, 1, 2, 1)
  c:crease({ 1, -25, -5, -23, -8, -19 }, 1, 1, 2, 1) c:crease({ 6, -23.5, 3, -23, 0, -20 }, 1)
end

local function cape(c, j, w)
  c.T = j.torso
  local s = w * 3
  c:fill(c:S { -10, -45, -18, -38, -24 - s, -10, -32 - s * 2, 26, -38 - s * 3, 58, -31 - s * 2, 55, -29 - s * 2, 64, -22 - s * 2, 57, -17 - s, 68, -10 - s, 58, -3, 62, 2, 48, 8, 10, 8, -30, 6, -44 }, WINE, { l = 3 })
  c:side(-3, 0, 1)
  c:crease({ -15, -34, -22 - s, 4, -29 - s * 2, 50 }, -1, 1, 5, 6)
  c:crease({ -8, -30, -13 - s, 14, -18 - s, 62 }, -1, 1, 6, 8)
  c:crease({ -2, -10, -5, 24, -7, 56 }, -1, 1, 6, 9)
  c:crease({ -20, -24, -26 - s, 10, -34 - s * 2, 50 }, 1, 1, 2, 2)
  c:crease({ -11, -20, -17 - s, 20, -23 - s * 2, 52 }, 1, 1, 2, 1)
end

local function torso(c, j)
  c.T = j.torso
  -- the padded coat under the plate
  c:fill(c:S { -14, -42, -13, -28, -11, -12, -12, 2, 12, 2, 11, -12, 12, -28, 11, -42, 5, -46, -5, -46 }, CLOTH, { l = 3 })
  c:side(4, 0, -1)
  -- the breastplate
  c:fill(c:S { -12, -41, -13.5, -30, -11, -17, -9, -13, 3, -11, 10, -14, 12.5, -24, 13, -33, 10, -42, 6, -42, 2, -40, -4, -42 }, STEEL, { l = 4 })
  c:shade(c:S { 5, -44, 6, -30, 4, -18, 3, -9, 16, -9, 16, -44 }, -1)
  c:shade(c:S { 9, -40, 11, -28, 8, -16, 4, -12, 16, -9, 16, -40 }, -1)
  c:shade(c:S { -12, -21, -4, -17, 4, -16, 10, -20, 10, -8, -12, -8 }, -1)
  c:crease({ 4, -41, 5.5, -30, 3, -12 }, 1) c:crease({ 5, -41, 6.5, -30, 4, -12 }, -1)
  c:shade(c:S { -11, -38, -5, -39, -1, -34, -3, -28, -9, -27, -12, -31 }, 1)
  c:shade(c:S { -10, -36, -6, -37, -4, -34, -7, -31, -10, -32 }, 1)
  c:set(c:S { -9, -34, -6, -36, -5, -33, -6, -26, -9, -27 }, 6)
  c:crease({ -12, -24, -4, -20, 3, -19 }, -1)
  c:shade(c:S { 7, -36, 9, -34, 9, -24, 7.5, -22 }, 1)
  c:crease({ 8, -33, 6, -28, 7, -26 }, -2) c:crease({ -8, -24, -6, -21 }, -2)       -- dents
  -- the plates below it
  for k = 0, 2 do
    c:fill(c:S { -11 - k * 0.6, -13 + k * 4, 3, -10.5 + k * 4, 11 + k * 0.4, -13 + k * 4, 11.5 + k * 0.5, -9 + k * 4, 3, -6 + k * 4, -11.5 - k * 0.6, -9 + k * 4 }, STEEL, { l = 4 })
    c:side(9, 0, -1):side(0, -1, 1)
    c:shade(c:G { 7, -15, 14, -15, 14, 10, 7, 10 }, -1)
  end
end

local function hips(c, j)
  c.T = j.hip
  local w = j.wind or 0
  c:fill(c:S { -12, -2, -14 - w, 10, -15 - w, 19, -8, 21, 0, 18, 1, 22, 8, 21, 13 - w, 18, 13, 8, 12, -2 }, CLOTH, { l = 3 })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:crease({ -8, 2, -9, 18 }, -1, 1, 2, 2) c:crease({ 1, 4, 1, 20 }, -1, 1, 2, 2) c:crease({ 8, 3, 9, 18 }, -1, 1, 2, 2)
  -- the red cloth in front
  c:fill(c:S { -3, 0, -4 - w, 20, -3 - w, 29, 0 - w, 26, 3 - w, 31, 7 - w, 24, 7, 0 }, WINE, { l = 4 })
  c:side(2, 0, -1):side(-1, 0, 1)
  c:crease({ 2, 4, 1, 16, 1 - w, 28 }, -1, 1, 2, 2)
  -- the belts
  c:fill(c:S { -12.5, -3, 0, -0.5, 12, -3, 12.5, 1, 0, 3.5, -13, 1 }, HIDE, { l = 4 })
  c:side(0, 1, -1):side(0, -1, 1)
  c:fill(c:G { 1, -1, 6, -1.5, 6, 3.5, 1, 4 }, GOLD, { l = 4 }) c:set(c:G { 3, 1, 5, 1, 5, 2, 3, 2 }, 2)
  c:fill(c:S { -12, 2, -7, 2, -6, 5, -7, 10, -12, 10.5, -13, 5 }, HIDE, { l = 3 }) c:side(1, 2, -1):side(-1, -1, 1)
  c:fill(c:S { -12.5, 1.5, -6.5, 1.5, -6.5, 5, -9.5, 7, -13, 5 }, HIDE, { l = 4 }) c:set(c:G { -10, 4, -9, 4, -9, 6, -10, 6 }, 6)
end

local function arm(c, a, far)
  local b = far and 3 or 4
  c.T = a.up
  c:fill(c:S { -5, -4, -5.5, 8, -4.5, 26, 4.5, 26, 5.5, 8, 5, -4 }, CLOTH, { l = b })
  c:side(3, 0, -1):side(-1, 0, 1)
  c:fill(c:S { -5, 8, -5, 20, 0, 22, 5.5, 20, 5.5, 8, 0, 7 }, STEEL, { l = b }) c:side(3, 0, -1):side(-2, -1, 1)
  c.T = a.fore
  c:fill(c:S { -4.5, -2, -5, 6, -3.5, 22, 3.5, 22, 5, 6, 4.5, -2 }, STEEL, { l = b })
  c:side(3, 0, -1):side(-2, 0, 1) c:crease({ -4, 7, 0, 8, 5, 7 }, -2) c:crease({ -4, 17, 0, 18, 4, 17 }, -2)
  c.T = a.up
  c:fill(c:S { -5, 22, 0, 20, 5, 22, 6, 26, 5, 30, 0, 32, -5, 30, -6, 26 }, STEEL, { l = b }) c:side(3, 3, -1):side(-2, -2, 1)
end
local function fist(c, a, far)
  c.T = a.fore
  c:fill(c:S { -4, 19, -5, 23, -4, 28, 0, 30, 4, 28, 5, 23, 4, 19 }, DARKST, { l = far and 3 or 4 })
  c:side(2, 2, -1):side(-1, -1, 1)
  c:crease({ -1, 22, -1, 29 }, -1) c:crease({ 2, 22, 2, 28 }, -1)
end
local function sword(c, x, y, deg)
  c.T = P.at(x, y, deg)                       -- the blade runs along x
  c:fill(c:G { 7, -2.6, 58, -2, 68, 0.2, 58, 2.2, 7, 2.8 }, BLADE, { l = 4 })
  c:shade(c:G { 7, 0.2, 68, 0.2, 58, 3, 7, 3 }, -1)
  c:shade(c:G { 7, -3, 58, -3, 66, 0, 58, -1, 7, -1.4 }, 1)
  c:crease({ 9, 0.4, 40, 0.4 }, -1)
  c:set(c:G { 30, -3, 38, -3, 34, 0, 27, 0 }, 6)
  c:fill(c:G { -12, -1.6, 5, -1.6, 5, 1.8, -12, 1.8 }, HIDE, { l = 3 })
  c:fill(c:O(-13.5, 0, 2.4), GOLD, { l = 4 })
  c:fill(c:S { 4, -9, 7, -9, 6.5, -3, 7.5, 0, 6.5, 3, 7, 9, 4, 9, 4.5, 3, 4, 0, 4.5, -3 }, GOLD, { l = 4 }) c:side(1, 1, -1)
end
local function pauldron(c, j)
  c.T = P.at(j.near.s[1], j.near.s[2], j.lean + (j.lift or 0))
  c:fill(c:S { -7, 5, -8, 12, -2, 14.5, 4, 13, 6, 7 }, STEEL, { l = 3 }) c:side(0, -2, 1):side(3, 0, -1)
  c:fill(c:S { -8, 2, -9, 8.5, -2, 11, 5, 9.5, 7, 4 }, STEEL, { l = 4 }) c:side(3, 2, -1):side(-1, -2, 1)
  c:fill(c:S { -11.5, 5, -10.5, -1, -7, -6, -1, -8, 5, -6.5, 8, -2, 9, 4, 6, 5.5, -1, 7, -7, 7 }, STEEL, { l = 4 })
  c:side(4, 4, -1):shade(c:S { 2, -9, 10, -6, 11, 8, 3, 8, 4, 0 }, -1)
  c:shade(c:S { -10, 2, -9, -3, -5, -7, 0, -7.5, 0, -5, -4, -2, -6, 2 }, 1) c:shade(c:S { -8.5, 0, -7, -4, -4, -6, -3, -4.5, -6, -2, -7, 1 }, 1)
  c:crease({ -10, 3, -2, 4, 8, 2 }, -2) c:crease({ -10, 4, -2, 5, 8, 3 }, 1)
  c:crease({ 2, -8, 4, -3, 4, 3 }, 1)
  c:set(c:O(-7, 5, 0.6), 6) c:set(c:O(5, 3.6, 0.6), 6)
end
-- the scarf round the neck that the cape hangs from
local function scarf(c, j)
  c.T = j.torso
  c:fill(c:S { -13, -39, -11, -44, -6, -46.5, -3, -43, 2, -42, 6, -43, 9, -46, 11, -42, 10, -37, 5, -34, -2, -33, -9, -35 }, WINE, { l = 4 })
  c:side(2, 3, -1):side(-1, -1, 1)
  c:crease({ -11, -40, -3, -36.5, 9, -39 }, -1, 1, 2, 1) c:crease({ -7, -43.5, 0, -39.5, 9, -42 }, -2)
end

local POSES = {
  idle = function(f)
    local b = ({ 0, 1, 1, 0 })[f.frame]
    return { hip = { 118, 146 + b }, lean = 4, nh = { 128, 137 + b }, fh = { 137, 133 + b }, fb = 1, fs = 0.72, nf = { 101, 219 }, ff = { 139, 216 },
      blade = -38, wind = ({ 0, 0.4, 1, 0.6 })[f.frame] }
  end,
  attack = function(f)
    return ({
      { hip = { 110, 149 }, lean = -9, head = 8, nh = { 94, 82 }, nb = 1, fh = { 100, 88 }, fb = -1, fs = 1, nf = { 92, 219 }, ff = { 136, 216 }, blade = -142, wind = 0.2, lift = -30 },
      { hip = { 128, 155 }, lean = 20, head = -10, nh = { 164, 122 }, nb = -1, fh = { 169, 127 }, fb = -1, fs = 0.95, nf = { 88, 219, 8 }, ff = { 158, 216 }, blade = 18, wind = 2.4, lift = -14,
        slash = { 142, 112, 74, 44, -128, 24 } },
      { hip = { 128, 157 }, lean = 24, head = -12, nh = { 158, 145 }, nb = -1, fh = { 163, 149 }, fb = -1, fs = 0.95, nf = { 88, 219, 8 }, ff = { 158, 216 }, blade = 44, wind = 1.6, slash = { 142, 118, 80, 60, 0, 46 } },
    })[f.frame]
  end,
  hurt = function()
    return { hip = { 112, 150 }, lean = -15, head = -12, nh = { 122, 142 }, nb = -1, fh = { 128, 116 }, fb = 1, fs = 0.7, nf = { 90, 219 }, ff = { 134, 216, -6 }, blade = 34, wind = -0.8, mood = "hurt" }
  end,
  dodge = function()
    return { hip = { 104, 162 }, lean = -22, head = 14, nh = { 74, 150 }, nb = -1, fh = { 134, 122 }, fb = 1, nf = { 80, 219 }, ff = { 142, 216 }, blade = 158, wind = -1.6 }
  end,
  protect = function()
    return { hip = { 116, 156 }, lean = 10, head = -4, nh = { 146, 138 }, nb = -1, fh = { 152, 108 }, fb = -1, nf = { 84, 219 }, ff = { 144, 216 }, blade = -86, wind = 1.8 }
  end,
  dead = function()
    return { hip = { 118, 146 }, lean = -3, head = -8, nh = { 104, 152 }, nb = -1, fh = { 138, 152 }, fb = 1, nf = { 107, 220, 24 }, ff = { 124, 219, 30 }, blade = 100, wind = -1.6, mood = "shut",
      base = P.at(-20, 322, -90) }
  end,
}
local function draw(f)
  local p = POSES[f.anim](f)
  local c = P.new(240, 240)
  P.base = p.base
  local j = B.solve(B.man, p)
  j.wind, j.lean, j.lift = p.wind, p.lean, p.lift
  local up = f.anim == "attack" and f.frame == 1
  cape(c, j, p.wind)
  if up then sword(c, j.near.h[1] + 2, j.near.h[2] + 2, p.blade) end
  if f.anim ~= "protect" then arm(c, j.far, true) end
  leg(c, j.fleg, true)
  leg(c, j.nleg)
  torso(c, j)
  hips(c, j)
  head(c, j, p.mood)
  scarf(c, j)
  fist(c, j.far, true)
  if p.slash then B.slash(c, p.slash) end
  if not up then sword(c, j.near.h[1] + 2, j.near.h[2] + 2, p.blade) end
  if f.anim == "protect" then arm(c, j.far, true) fist(c, j.far, true) end
  arm(c, j.near)
  fist(c, j.near)
  pauldron(c, j)
  P.base = nil
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("kael", { path = "characters/kael", w = 240, h = 240, anchor = { 120, 226 }, draw = draw, anims = {
  idle = { frames = 4, fps = 6 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 }, dodge = { frames = 1 }, protect = { frames = 1 }, dead = { frames = 1 } } })
