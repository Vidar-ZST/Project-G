-- Sera, who keeps them standing: a healer in worn white and ochre, a sun of old gold behind her veil, a lantern on a chain.
local P, B = require("paint"), require("body")
local ramp = P.ramp
local WHITE = ramp "211a26 4a4152 7d7280 b5a89f ded2bd fbf4df"
local OCHRE = ramp "20121a 4a2622 7d4726 b0732f d9a24b f6dc93"
local UNDER = ramp "17111a 2b2029 453440 66505a 8c747a b8a09d"
local GOLD = ramp "24141a 5a3520 936029 c99240 ecc566 fdf0ae"
local HIDE = ramp "1a0f14 301d1e 4c2f29 6d4633 966943 c49a64"
local SKIN = ramp "1f1018 43242a 6b3d35 96603f bd865a e3b184"
local HAIR = ramp "0c0a10 18121a 2a2029 42333b 634e52 8d7570"
local IRON = ramp "141119 2a2832 45434f 6b6972 9b9a9c d2d0c6"
local LIGHT = ramp "9c5a1e d98a2b f7b944 ffdb7a fff2ba ffffff"

local function foot(c, l, far)
  local b = far and 3 or 4
  c.T = l.foot
  c:fill(c:S { -3.4, -4, -4.6, 2, -4.4, 7, 4, 7, 9.4, 7, 10.6, 5.4, 8, 2.6, 4.4, 0.4, 3.2, -4 }, HIDE, { l = b })
  c:side(2, 2, -1):side(-1, -1, 1) c:set(c:G { -7, 5.4, 14, 5.4, 14, 9, -7, 9 }, 2)
end

local function veil(c, j, w)
  c.T = j.torso
  c:fill(c:S({ -4, -56, -12, -50, -14, -36, -17 - w, -18, -21 - w * 2, 4, -26 - w * 3, 24, -19 - w * 2.6, 22, -14 - w * 2, 28, -7 - w, 18, 0, 4, 6, -30, 6, -48 }, 0.5), WHITE, { l = 3 })
  c:side(-2, 0, 1)
  c:crease({ -10, -36, -13 - w, -8, -20 - w * 2.4, 22 }, -1, 1, 4, 4) c:crease({ -4, -30, -7 - w, -4, -12 - w * 1.8, 22 }, -1, 1, 4, 4)
end

local function robe(c, j, w)
  c.T = P.at(j.hip[5], j.hip[6])
  -- the long white robe, from the belt to the ankles, as wide as her step
  local L = math.min(-23 - w * 3, j.nleg.f[1] - j.hip[5] - 13)
  local R = math.max(21 - w * 2, j.fleg.f[1] - j.hip[5] + 8)
  local m = (L + R) / 2
  c:fill(c:S({ -9, -6, -12, 6, L * 0.62, 30, L * 0.88, 58, L, 70, L * 0.5 + m * 0.5, 73, m - 3, 71, m + 7, 74, R * 0.75, 71, R, 68, R * 0.74, 40, 12, 10, 9, -6 }, 0.6), WHITE, { l = 4 })
  c:side(4, 0, -1):side(-2, 0, 1)
  c:crease({ -6, 2, L * 0.4, 30, L * 0.62, 70 }, -1, 1, 4, 5) c:crease({ -9, 14, L * 0.6, 40, L * 0.8, 68 }, -1, 1, 2, 2)
  c:crease({ 8, 2, R * 0.55, 34, R * 0.75, 70 }, -1, 1, 4, 6) c:crease({ 4, 20, R * 0.34, 46, R * 0.46, 72 }, -1, 1, 3, 3)
  c:crease({ -8, 8, -12 - w, 36, -16.4 - w * 2, 66 }, 1, 1, 1.6, 1)
  -- dirt and wear at the hem
  c:shade(c:S { L - 4, 66, L * 0.4, 68, R * 0.3, 70, R + 3, 64, R + 4, 80, L - 4, 80 }, -1)
  -- the ochre panel in front, with its border
  c:fill(c:S({ -3, -4, -5 - w, 24, -8 - w * 2, 58, -2 - w * 2, 62, 4 - w * 2, 58, 6 - w, 24, 6, -4 }, 0.6), OCHRE, { l = 4 })
  c:side(2, 0, -1):side(-1, 0, 1) c:crease({ 2, 2, 1 - w, 28, -1 - w * 2, 58 }, -1, 1, 2, 2)
  c:fill(c:B({ -6.6 - w * 1.8, 50, -2 - w * 2, 53, 4 - w * 2, 50 }, 2, 2, 2), GOLD, { l = 4, line = false })
  c:stamp(-3 - w * 1.4, 34, { "...g...", ".g.g.g.", "..ggg..", "ggg.ggg", "..ggg..", ".g.g.g.", "...g..." }, { g = { GOLD, 5 } })
end

local function torso(c, j)
  c.T = j.torso
  c:fill(c:S { -10.5, -37, -11.4, -27, -8.4, -13, -10, 2, 10, 2, 8, -13, 11, -26, 9, -37, 4, -42, -4, -42 }, WHITE, { l = 4 })
  c:side(4, 0, -1):side(-1, 0, 1)
  c:shade(c:S { -9, -22, 0, -19, 5, -20, 9, -23, 9, -14, -8, -14 }, -1) c:crease({ 3, -36, 4.6, -27, 2.4, -14 }, -1)
  c:crease({ -6, -14, -5, -4 }, -1) c:crease({ 5, -13, 6, -4 }, -1)
  -- the sash
  c:fill(c:S { -9.4, -11, 0, -9, 8.6, -11, 10, -3, 0, -0.4, -10.4, -3 }, OCHRE, { l = 4 }) c:side(3, 1, -1):side(-1, -1, 1)
  c:crease({ -9, -8, 0, -6, 9, -8 }, -1) c:crease({ -10, -5, 0, -3, 9, -5 }, 1)
  c:fill(c:S { -8, -8, -4, -8, -4, -3, -6, 12, -10, 11, -9, 2 }, OCHRE, { l = 4 }) c:side(1, 0, -1)
end
local function mantle(c, j, w)
  c.T = j.torso
  c:fill(c:S({ -5, -43, -12, -40, -15, -33, -16, -25, -10, -22, -3, -18, 2, -14, 6, -19, 12, -24, 12, -34, 9, -40, 6, -43 }, 0.55), OCHRE, { l = 4 })
  c:side(3, 3, -1):side(-1, -2, 1)
  c:crease({ -9, -39, -11, -31, -11, -24 }, -1, 1, 3, 2) c:crease({ -3, -36, -3, -27, -1, -19 }, -1, 1, 2, 2) c:crease({ 6, -37, 7, -28, 5, -20 }, -1, 1, 2, 2)
  c:fill(c:B({ -15.4, -26, -9, -23, -2, -19, 2, -15.4, 6, -20, 11.6, -25 }, 1.6, 1.8, 1.6), GOLD, { l = 4, line = false })
  -- the clasp: a small sun
  c:fill(c:O(2.4, -36, 3.4), GOLD, { l = 4 }) c:side(1, 1, -1) c:set(c:O(1.8, -37, 1.3), 6)
end

local function head(c, j, mood, w)
  c.T = j.head
  -- the sun disc behind her head
  c:fill(c:O(-3, -14, 15.4), GOLD, { l = 3 }) c:side(2, 2, -1):side(-2, -2, 1)
  for i = 0, 11 do
    local a = i / 12 * 2 * math.pi
    c:shade(c:B({ -3 + math.cos(a) * 11, -14 + math.sin(a) * 11, -3 + math.cos(a) * 15.6, -14 + math.sin(a) * 15.6 }, 2, 2, 2), i % 2 == 0 and -1 or 1)
  end
  c:fill(c:S { -4, -6, -4, 4, 5, 5, 4, -5 }, SKIN, { l = 3 })
  c:shade(c:S { -5, -7, 5, -7, 4.5, -1, 0, 1, -4, -2 }, -1)
  c:fill(c:S { -8, -18, -9, -8, -7, 1, -2, 3, -2, -14 }, HAIR, { l = 3 }) c:side(-1, 0, 1)
  c:fill(c:S { -6.5, -14, -5.6, -8, -2.5, -3, 1.5, 0, 4.6, 1.4, 6.6, 0.8, 8.8, -3, 9.4, -7, 8.8, -10, 9.4, -13, 8.6, -18, 5, -21, 0, -21, -6, -19 }, SKIN, { l = 4 })
  c:shade(c:S { -8, -14, -4, -13, -2.6, -8, 0, -3.6, 5, -1, 8.8, -2, 5, 3, -2, 1, -8, -6 }, -1)
  local ink = P.flat "#180a12"
  local key = { k = { ink, 4 }, w = { P.flat "#efe6d6", 4 }, h = { P.flat "#c98a2e", 4 }, H = { P.flat "#6e3a16", 4 }, m = { P.flat "#93424a", 4 }, M = { P.flat "#b8625e", 4 }, d = { P.flat "#3a1218", 4 },
    ["3"] = { SKIN, 3 }, ["2"] = { SKIN, 2 }, ["5"] = { SKIN, 5 }, ["6"] = { SKIN, 6 }, b = { HAIR, 1 }, g = { GOLD, 5 } }
  if mood == "shut" then
    c:crease({ 0, -9.6, 2, -8.8, 3.6, -9.6 }, -3) c:crease({ 6, -9.6, 8, -9.2 }, -3) c:stamp(3, -4, { "mmm", ".M." }, key)
  elseif mood == "hurt" then
    c:stamp(0, -13, { "..bb.b..", "bb....bb", "k.......", ".kkk.kk.", "k..3..k.", "33..5533", "....55..", "....22..", "...mmm..", "...dwd..", "...MMM.." }, key)
  else
    c:stamp(0, -13, { ".bbb..bb", "b.....b.", "........", "kkkk.kkk", "kwHk5wHk", ".wh35wh.", "..3.55..", "555.56..", "55..22..", "........", "...mmmm.", "...MMM..", "....3..." }, key)
  end
  -- dark curls at the temple, then the veil over her hair with its gold band
  c:fill(c:S { -4, -16, -1, -16, 0, -13, -1, -9, -2.4, -4, -5, -2, -6, -8 }, HAIR, { l = 4, line = 2 }) c:crease({ -3, -13, -2.4, -8, -4, -4 }, 1) c:crease({ -1.6, -14, -1.4, -10 }, -1)
  c:fill(c:S({ 9.6, -15, 9.4, -19.6, 5, -23.6, -1, -24.4, -7, -22, -10.8, -16, -11.6 - w * 0.4, -7, -11 - w * 0.8, 3, -6 - w * 0.4, 5, -5, -3, -5.4, -10, -3, -16, 2, -18, 7, -17 }, 0.35), WHITE, { l = 4 })
  c:side(2, 2, -1):side(-1, -1, 1)
  c:crease({ 0, -23, -6, -19, -8.6, -10, -8.4, 2 }, -1, 1, 2, 1) c:crease({ -3, -22, -7.6, -17, -9.6, -8 }, 1)
  c:fill(c:B({ 9.6, -15.6, 6, -18, 1, -18.6, -3, -16.6, -5.6, -11 }, 2.4, 2.4, 2), GOLD, { l = 4, line = 2 }) c:side(0, 1, -1)
  c:stamp(5, -19, { "r", "r" }, { r = P.flat "#c2413a" })
  c:stamp(-5, -8, { "g", ".", "g", "g" }, key)                                          -- an earring
end

local function arm(c, a, far, w)
  local b = far and 3 or 4
  local ex, ey, hx, hy = a.e[1], a.e[2], a.h[1], a.h[2]
  c.T = a.fore
  c:fill(c:S { -3, 2, -2.6, 20, 2.6, 20, 3, 2 }, UNDER, { l = b }) c:side(2, 0, -1)
  c.T = a.up
  c:fill(c:S { -4.8, -3, -5.2, 8, -4.6, 24, 4.6, 24, 5, 8, 4.4, -3 }, WHITE, { l = b })
  c:side(3, 0, -1):side(-1, -1, 1) c:crease({ -4, 12, 0, 14, 4, 11 }, -1) c:crease({ -3, 19, 1, 20, 4, 18 }, -1)
  local dx, dy = hx - ex, hy - ey
  local l = math.sqrt(dx * dx + dy * dy)
  dx, dy = dx / l, dy / l
  local wx, wy = hx - dx * 7, hy - dy * 7
  c.T = P.at(0, 0)
  local drop = 19 + w
  c:fill(c:S { ex + dy * 4 - dx * 3, ey - dx * 4 - dy * 3, wx + dy * 4, wy - dx * 4, wx - dy * 3 + 1, wy + 5, wx - w * 2 - 2, wy + drop, wx - dx * 7 - w * 3, wy - dy * 4 + drop - 2, ex - 2, ey + 6, ex - 5, ey + 1 }, WHITE, { l = b })
  c:side(2, 2, -1):side(-1, -2, 1)
  c:crease({ ex, ey, wx - dx * 5, wy + drop * 0.7 }, -1, 1, 2, 2) c:crease({ (ex + wx) / 2, (ey + wy) / 2, wx - 1, wy + drop * 0.6 }, -1)
  c:fill(c:B({ wx + dy * 3.6, wy - dx * 3.6, wx + 0.6, wy + 5, wx - w * 2 - 1.4, wy + drop }, 2.4, 2.4, 2), OCHRE, { l = b, line = false })
end
local function hand(c, a, open)
  c.T = P.at(a.h[1], a.h[2], open or 0)
  if open then
    c:fill(c:S { -3, -2, 1, -2.4, 5, -3.6, 8.6, -5, 9, -3.6, 6, -1, 8, -0.6, 7, 1, 4, 2.4, 0, 2.6, -3, 2 }, SKIN, { l = 4 }) c:side(0, 1, -1)
  else
    c:fill(c:S { -3, -3.4, 0.6, -4, 3.2, -2.4, 3.8, 0.4, 2.6, 3.2, -0.4, 4, -3, 2.8 }, SKIN, { l = 4 })
    c:side(1, 1, -1) c:crease({ -1.6, -1.4, 4, -1.4 }, -1) c:crease({ -1.6, 1.2, 4, 1.2 }, -1)
  end
end
-- the lantern: how far it hangs, its swing, and how strongly it burns (0 to 2)
local function lantern(c, x, y, long, swing, power)
  c.T = P.at(x, y, swing)
  for k = 0, long // 3 do c:fill(c:O(0, 2 + k * 3, 1.2, 1.6), GOLD, { l = k % 2 == 0 and 4 or 5, line = 1 }) end
  local t = long + 3
  c:fill(c:O(0, t, 2.6, 2.2), IRON, { l = 4 }) c:set(c:O(0, t, 1.2, 0.9), 1)
  c:fill(c:S({ -1.6, t + 2, 1.6, t + 2, 6.4, t + 8, 7.4, t + 11, -7.4, t + 11, -6.4, t + 8 }, 0.6), IRON, { l = 4 }) c:side(2, 1, -1):side(-1, -1, 1)
  c:fill(c:G { -6, t + 11, 6, t + 11, 5.4, t + 27, -5.4, t + 27 }, LIGHT, { l = 3 })
  c:shade(c:O(0, t + 20, 4.4, 6), 1) c:shade(c:O(0, t + 21, 2.8, 4.4), 1) c:set(c:O(0, t + 21.6, 1.6, 3), 6)
  if power > 1 then c:set(c:G { -6, t + 12, 6, t + 12, 6, t + 27, -6, t + 27 }, 5) c:set(c:O(0, t + 19.6, 4, 6), 6) end
  for _, u in ipairs { -5.6, 0, 5.6 } do c:fill(c:G { u - 0.6, t + 11, u + 0.6, t + 11, u * 0.92 + 0.6, t + 27, u * 0.92 - 0.6, t + 27 }, IRON, { l = 3, line = false }) end
  c:fill(c:S({ -6.6, t + 27, 6.6, t + 27, 7, t + 30, 3, t + 32, -3, t + 32, -7, t + 30 }, 0.6), IRON, { l = 4 }) c:side(0, 1, -1)
  return P.to(P.base and P.mul(P.base, c.T) or c.T, 0, t + 19)
end
local RAY = ramp "f7b944 f7b944 ffdb7a ffeaa6 fff8d8 ffffff"

local POSES = {
  idle = function(f)
    local b = ({ 0, 1, 1, 0 })[f.frame]
    return { hip = { 112, 148 + b }, lean = 2, nh = { 119, 134 + b }, nb = -1, fh = { 146, 120 + b }, fb = -1, nf = { 102, 219 }, ff = { 124, 217 }, wind = ({ 0, 0.4, 0.9, 0.5 })[f.frame], lamp = { 6, ({ 2, 0, -2, 0 })[f.frame], 1 } }
  end,
  attack = function(f)
    return ({
      { hip = { 106, 150 }, lean = -6, head = 4, nh = { 118, 124 }, nb = -1, fh = { 132, 112 }, fb = -1, fs = 0.9, nf = { 92, 219 }, ff = { 122, 217 }, wind = -0.4, lamp = { 3, 14, 1 }, open = -40 },
      { hip = { 118, 151 }, lean = 10, head = -8, nh = { 142, 134 }, nb = -1, fh = { 162, 92 }, fb = -1, nf = { 88, 219, 6 }, ff = { 142, 217 }, wind = 2, lamp = { 3, -12, 2 }, rays = 1, open = -10 },
      { hip = { 118, 152 }, lean = 11, head = -8, nh = { 142, 136 }, nb = -1, fh = { 162, 95 }, fb = -1, nf = { 88, 219, 6 }, ff = { 142, 217 }, wind = 1.4, lamp = { 3, -4, 2 }, rays = 2, open = -6 },
    })[f.frame]
  end,
  hurt = function()
    return { hip = { 104, 151 }, lean = -15, head = -10, nh = { 112, 122 }, nb = -1, fh = { 136, 116 }, fb = -1, nf = { 90, 219 }, ff = { 120, 217, -6 }, wind = -0.9, mood = "hurt", lamp = { 6, -26, 1 } }
  end,
  dodge = function()
    return { hip = { 98, 156 }, lean = -20, head = 12, nh = { 72, 138 }, nb = -1, fh = { 124, 122 }, fb = -1, nf = { 80, 219 }, ff = { 128, 217 }, wind = -1.4, lamp = { 6, -38, 1 }, open = 150 }
  end,
  protect = function()
    return { hip = { 114, 152 }, lean = 8, head = -4, nh = { 146, 126 }, nb = -1, fh = { 152, 88 }, fb = -1, nf = { 86, 219 }, ff = { 138, 217 }, wind = 1.7, lamp = { 3, 0, 2 }, open = -50, ward = { 174, 122 } }
  end,
  dead = function()
    return { hip = { 112, 148 }, lean = -2, head = -6, nh = { 98, 152 }, nb = -1, fh = { 134, 146 }, fb = 1, nf = { 105, 219, 26 }, ff = { 117, 218, 32 }, wind = -0.6, mood = "shut", open = 90, lampat = { 196, 192 }, base = P.at(-22, 322, -90) }
  end,
}
local function draw(f)
  local p = POSES[f.anim](f)
  local c = P.new(240, 240)
  P.base = p.base
  local j = B.solve(B.woman, p)
  local w = p.wind
  veil(c, j, w)
  arm(c, j.far, true, w)
  foot(c, j.fleg, true)
  foot(c, j.nleg)
  torso(c, j)
  robe(c, j, w)
  -- light falling on her front from the lantern
  if p.lamp then
    local lx, ly = lantern(c, j.far.h[1] + 1, j.far.h[2], p.lamp[1], p.lamp[2], p.lamp[3])
    if p.rays then
      c.T = P.at(lx, ly)
      for i = 0, 11 do
        local a = math.rad(i * 30 + (p.rays == 2 and 15 or 0))
        local r1, r2 = 15, (i % 2 == 0 and 34 or 25) - (p.rays == 2 and 6 or 0)
        c:fill(c:B({ math.cos(a) * r1, math.sin(a) * r1, math.cos(a) * r2, math.sin(a) * r2 }, 1, 4.6, 0.6), RAY, { l = i % 2 == 0 and 5 or 4, line = false })
      end
    end
  end
  hand(c, j.far)
  head(c, j, p.mood, w)
  mantle(c, j, w)
  hand(c, j.near, p.open or -20)
  arm(c, j.near, false, w)
  if p.ward then
    c.T = P.at(p.ward[1], p.ward[2])
    c:fill(c:S { -8, -52, 6, -34, 12, 0, 6, 36, -8, 54, 1, 34, 6, 0, 1, -32 }, RAY, { l = 4, line = false }) c:side(-2, 0, 1) c:side(2, 0, -1)
  end
  P.base = nil
  if p.lampat then lantern(c, p.lampat[1], p.lampat[2], 0, 0, 1) end
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("sera", { path = "characters/sera", w = 240, h = 240, anchor = { 113, 226 }, draw = draw, anims = {
  idle = { frames = 4, fps = 6 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 }, dodge = { frames = 1 }, protect = { frames = 1 }, dead = { frames = 1 } } })
