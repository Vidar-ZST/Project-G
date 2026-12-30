-- The first three things that live down here. Drawn looking right, then turned round: enemies look left.
local P, B = require("paint"), require("body")
local ramp = P.ramp
local MIRROR = { -1, 0, 0, 1, 240, 0 }

---------------------------------------------------------------- Bone Knight
local PLATE = ramp "101118 1e222b 333b45 52605f 81918a c4d0bd"
local BONE = ramp "1c161a 463a38 7c6a5b b09c80 d8c8a4 f6eccd"
local NAVY = ramp "0b0e1a 141a2c 202b45 334463 526789 8ca0b8"
local RUST = ramp "150e10 2e1b19 512c22 7a432b a5663c cf9a62"
local SOUL = ramp "123a5c 1d6a94 34a3cc 7bdcf0 c8f8fb ffffff"
local IRON = ramp "121219 24262f 3d424c 5e6770 8a959a c2ccc6"
local big = { thigh = 43, shin = 41, up = 30, fore = 27, sn = { -17, -46 }, sf = { 14, -47 }, hn = { -6, 1 }, hf = { 7, 0 }, neck = { 3, -53 } }

local function bone(c, x1, y1, x2, y2, r, l)      -- a long bone between two joints, thicker at its ends
  local keep = c.T
  c.T = P.mul(keep, P.bone(x1, y1, x2, y2))
  local n = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
  c:fill(c:S { -r * 1.5, -1, 0, -2, r * 1.5, -1, r * 1.3, 3, r * 0.7, 7, r * 0.7, n - 7, r * 1.4, n - 2, r, n + 2, 0, n + 1, -r, n + 2, -r * 1.4, n - 2, -r * 0.7, n - 7, -r * 0.7, 7, -r * 1.3, 3 }, BONE, { l = l or 4 })
  c:side(-1, 1, -1)
  c.T = keep
end

local function kleg(c, l, far)
  local b = far and 3 or 4
  c.T = l.up
  bone(c, 0, -2, 0, 43, 3, b)
  c:fill(c:S { -7, -4, -8, 10, -6, 26, -2, 30, 3, 29, 7, 25, 9, 10, 8, -4 }, PLATE, { l = b })
  c:side(-4, 1, -1):side(2, -1, 1) c:crease({ -7, 9, 0, 11, 8, 8 }, -2) c:crease({ -6, 19, 0, 21, 8, 18 }, -2)
  c:shade(c:S { -3, 14, 0, 13, 1, 17, -2, 19 }, -1) c:set(c:O(4, 5, 0.8), 6)
  c.T = l.low
  bone(c, -2.6, 0, -2, 40, 2.4, b - 1) bone(c, 1.6, 0, 1, 41, 3, b)
  if far then
    c:fill(c:S { -5, 4, 0, 2, 6, 4, 7, 14, 5, 34, 0, 37, -4, 34, -5, 14 }, PLATE, { l = b }) c:side(-3, 0, -1):side(2, 0, 1) c:crease({ -5, 12, 1, 14, 7, 12 }, -2)
  else
    c:fill(c:S({ -4, 14, 1, 11, 6, 15, 6, 30, 3, 38, -1, 33, -2, 37, -5, 30 }, 0.5), PLATE, { l = b }) c:side(-3, 0, -1):side(2, 0, 1) c:crease({ -4, 22, 0, 24, 6, 21 }, -2)
    c:fill(c:G { -5, 25, 6, 23, 6, 25, -5, 27 }, RUST, { l = 4, line = false })
  end
  c:fill(c:S { -5, -5, 1, -8, 7, -5, 9, 0, 6, 6, 1, 8, -4, 5, -6, 0 }, PLATE, { l = b }) c:side(-3, 3, -1):side(2, -2, 1)
  c:fill(c:G { 3, -3, 13, -1, 4, 3 }, IRON, { l = b })
  c.T = l.foot
  c:fill(c:S { -5, -5, -7, 1, -6, 7, 14, 7, 18, 6, 14, 3, 8, 0, 5, -5 }, PLATE, { l = b }) c:side(-2, 2, -1):side(1, -1, 1)
  c:crease({ 1, 5, 4, -1 }, -2) c:crease({ 6, 6, 8, 1 }, -2) c:crease({ 11, 6, 12, 2 }, -2) c:set(c:G { -9, 5.6, 20, 5.6, 20, 9, -9, 9 }, 2)
end

local function karm(c, a, far)
  local b = far and 3 or 4
  c.T = a.up
  bone(c, 0, 0, 0, 30, 3, b)
  c:fill(c:S { -6, 0, -6.6, 12, -4, 19, 0, 17, 5, 20, 7, 11, 6, 0 }, PLATE, { l = b }) c:side(-3, 0, -1):side(2, 0, 1)
  c.T = a.fore
  bone(c, -2, 0, -1.6, 26, 2, b - 1) bone(c, 2, 0, 1.6, 26, 2.4, b)
  c:fill(c:S { -5, 9, 0, 7, 6, 9, 5, 22, 0, 24, -5, 22 }, IRON, { l = b }) c:side(-3, 0, -1):side(2, 0, 1) c:crease({ -5, 13, 0, 14, 6, 13 }, -2)
  c.T = P.at(a.h[1], a.h[2])
  c:fill(c:S { -4, -4, 1, -5, 5, -3, 5, 3, 1, 5, -4, 4 }, BONE, { l = b }) c:crease({ -3, -2, 5, -2 }, -2) c:crease({ -3, 1, 5, 1 }, -2)
end

local function ksword(c, x, y, deg)
  c.T = P.at(x, y, deg)
  c:fill(c:G { 9, -4, 30, -4.4, 33, -2.6, 36, -4.4, 62, -3.6, 65, -1.6, 68, -3.2, 80, -2.4, 90, 0.4, 78, 3, 52, 4, 50, 2.4, 47, 4.2, 9, 4.4 }, IRON, { l = 4 })
  c:side(0, 2, -1):side(0, -2, 1)
  c:shade(c:G { 9, -1, 80, -0.6, 80, 0.8, 9, 1 }, -1)
  for _, q in ipairs { { 22, 1, 5, 2 }, { 44, -1, 4, 2 }, { 66, 1, 5, 1.4 }, { 14, -2, 3, 1.4 } } do c:fill(c:O(q[1], q[2], q[3], q[4]), RUST, { l = 4, line = false, on = { [c.last] = true } }) end
  c:fill(c:G { -14, -2, 7, -2, 7, 2, -14, 2 }, RUST, { l = 3 }) c:crease({ -10, -2, -8, 2 }, 1) c:crease({ -5, -2, -3, 2 }, 1)
  c:fill(c:O(-16, 0, 3.2), IRON, { l = 4 }) c:side(-1, 1, -1)
  c:fill(c:S { 5, -13, 10, -14, 9, -4, 10, 0, 9, 4, 10, 14, 5, 13, 6, 4, 5, 0, 6, -4 }, IRON, { l = 4 }) c:side(-1, 1, -1):side(1, -1, 1)
end

local function kshield(c, x, y, deg)
  c.T = P.at(x, y, deg)
  c:fill(c:S({ -15, -31, -4, -34, 8, -33, 15, -29, 17, -6, 14, 14, 6, 30, 1, 37, -6, 29, -14, 12, -17, -8 }, 0.4), IRON, { l = 4 })
  c:side(-2, 2, -1):side(2, -2, 1)
  local face = c:S({ -12, -28, -3, -30, 7, -29, 12, -26, 13.6, -6, 11, 12, 4, 26, 1, 31, -4, 26, -11, 11, -13.6, -8 }, 0.4)
  c:fill(face, NAVY, { l = 4, line = 2 }) c:side(-5, 4, -1):side(3, -3, 1)
  c:crease({ -4, -30, -5, 24 }, -1) c:crease({ 5, -29, 5, 22 }, -1)
  -- a crowned tower, nearly worn away
  c:fill(c:G { -5, 10, -4, -6, -7, -8, -7, -14, -4, -14, -4, -11, -1.6, -11, -1.6, -14, 1.6, -14, 1.6, -11, 4, -11, 4, -14, 7, -14, 7, -8, 4, -6, 5, 10 }, BONE, { l = 3, line = 1 }) c:side(-2, 1, -1)
  c:fill(c:G { -1.6, 3, 0, 0, 1.6, 3, 1.6, 10, -1.6, 10 }, NAVY, { l = 2, line = false })
  c:fill(c:G { -17, -10, -8, -5, 2, -8, -2, -3, -9, -1, -17, -5 }, IRON, { l = 2, line = false })           -- a deep cut
  c:crease({ 12, 2, 5, 12, 8, 20 }, -2)
  for _, q in ipairs { { -13, -28 }, { 12, -27 }, { 14.6, -4 }, { -14.8, -6 }, { 7, 26 }, { -8, 23 } } do c:fill(c:O(q[1], q[2], 1.5), RUST, { l = 5, line = 2 }) end
end

local function kbody(c, j, w)
  c.T = j.torso
  -- what is inside: spine, ribs and the cold light
  c:fill(c:S { -12, -44, -13, -20, -8, -12, 8, -12, 13, -22, 12, -44 }, P.ramp "05060d 080b16 0f1a2e 163252 1d6a94 34a3cc", { l = 3 })
  c:shade(c:O(3, -26, 9, 10), 1) c:shade(c:O(3.6, -26, 5.4, 6), 1) c:shade(c:O(4, -26, 3, 3.4), 1)
  bone(c, -1, -44, 0, 0, 3)
  for k = 0, 4 do
    local y = -40 + k * 5.6
    c:fill(c:B({ -10, y - 2, 0, y + 2.4, 8, y + 1.6, 12.4 - k * 0.5, y - 2 }, 1.6, 2.8, 1.6), BONE, { l = 4 }) c:side(-1, 1, -1)
  end
  -- half a breastplate
  c:fill(c:S({ -15, -48, -17, -34, -14, -18, -10, -12, -2, -11, 2, -17, -2, -22, 1, -28, -3, -33, 2, -40, 0, -48 }, 0.45), PLATE, { l = 4 })
  c:side(-4, 2, -1):side(2, -2, 1) c:crease({ -14, -26, -7, -23, -1, -25 }, -1) c:crease({ -10, -44, -11, -34, -8, -28 }, -2)
  c:shade(c:S { -12, -42, -7, -44, -5, -38, -9, -34 }, 1)
  -- waist: bone, a girdle, mail
  c:fill(c:S { -11, -6, 0, -4, 10, -6, 12, 2, 0, 5, -13, 2 }, RUST, { l = 4 }) c:side(-1, 1, -1):side(1, -1, 1)
  c:fill(c:O(5, -1, 4), IRON, { l = 4 }) c:side(-1, 1, -1) c:set(c:O(5.6, -2, 1.4), 6)
  c.T = j.hip
  c:fill(c:S({ -13, 2, -16 - w, 16, -17 - w, 27, -12 - w, 22, -8 - w, 30, -4 - w, 23, 0 - w, 28, 4, 21, 9, 27, 14 - w, 20, 13, 2 }, 0.5), IRON, { l = 3 })
  for k = 0, 5 do c:crease({ -16, 6 + k * 4, 0, 9 + k * 4, 14, 6 + k * 4 }, k % 2 == 0 and -1 or 1) end
  c:fill(c:S({ -4, 3, -6 - w, 22, -8 - w * 2, 40, -3 - w * 2, 36, 0 - w * 2, 46, 4 - w * 2, 37, 8 - w * 2, 41, 8 - w, 22, 7, 3 }, 0.5), NAVY, { l = 4 })
  c:side(-2, 0, -1):side(1, 0, 1) c:crease({ 0, 6, -1 - w, 24, -2 - w * 2, 42 }, -1, 1, 2, 2)
end

local function kcloak(c, j, w)
  c.T = j.torso
  local s = w * 3
  c:fill(c:S({ -12, -52, -23, -42, -31 - s, -10, -38 - s * 2, 24, -47 - s * 3, 62, -40 - s * 2.6, 58, -39 - s * 2.4, 74, -31 - s * 2, 62, -27 - s * 2, 80, -19 - s, 64, -13 - s, 82, -7 - s, 62, 0, 70, 4, 40, 8, -10, 8, -48 }, 0.5), NAVY, { l = 3 })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:crease({ -17, -36, -27 - s, 6, -36 - s * 2, 60 }, -1, 1, 6, 7) c:crease({ -9, -30, -15 - s, 16, -23 - s, 72 }, -1, 1, 6, 8) c:crease({ -1, -10, -5, 24, -9, 70 }, -1, 1, 6, 8)
  c:crease({ -21, -30, -32 - s, 12, -41 - s * 2.2, 56 }, 1, 1, 2, 1) c:crease({ -12, -24, -21 - s, 20, -29 - s * 2, 66 }, 1, 1, 2, 1)
  c:fill(c:S { -30 - s, 10, -26 - s, 6, -25 - s, 16, -29 - s, 20 }, NAVY, { l = 2, line = false })
end

local function kskull(c, j, open)
  c.T = j.head
  bone(c, -2, 4, 1, -8, 3, 3)
  -- the jaw
  c:fill(c:S { -3, -6 + open, 2, -3 + open, 8, -1 + open, 12, -2 + open, 12, -6 + open, 6, -7 + open, 0, -10 + open }, BONE, { l = 4 }) c:side(-1, 1, -1)
  c:stamp(6, -9 + open, { "t.t.t", "ttttt" }, { t = { BONE, 6 } })
  -- the skull
  c:fill(c:S { -8, -18, -7, -11, -3, -8, 2, -8, 6, -6, 12, -7, 12, -11, 13, -14, 12, -20, 8, -25, 0, -26, -6, -23 }, BONE, { l = 4 })
  c:side(-3, 2, -1):side(2, -2, 1)
  c:shade(c:S { -4, -13, 2, -11, 6, -9, 6, -5, 0, -7, -5, -9 }, -1)                      -- under the cheekbone
  c:set(c:S { 0.6, -18.6, 4, -19.4, 7.6, -17, 7.4, -13.4, 4, -12.4, 0.8, -14 }, 1) c:set(c:S { 9.2, -17, 13, -19, 13.4, -15, 11, -13, 9.2, -13.6 }, 1)
  c:set(c:G { 8.4, -12.6, 10.4, -9.4, 7, -9.4 }, 1)
  c:crease({ 0, -20, 4, -20.6, 8, -18 }, 1) c:crease({ -3, -21, -1, -24 }, -1) c:crease({ 3, -25, 4, -22, 2, -20 }, -2)
  c:stamp(4, -8, { "kkkkkkk", "tktktkt", "tktktkt" }, { k = { BONE, 1 }, t = { BONE, 5 } })
  -- cold fire in the eyes, and its trail
  c:fill(c:O(5, -15.6, 1.5), SOUL, { l = 3, line = false }) c:fill(c:O(11.6, -15.6, 1.2), SOUL, { l = 3, line = false })
  c:stamp(5, -16, { "o" }, { o = { SOUL, 6 } }) c:stamp(11.6, -16, { "o" }, { o = { SOUL, 6 } })
  -- the helmet: a broken crown of iron
  c:fill(c:S({ -10, -10, -12, -18, -9, -26, -2, -30, 6, -30, 12, -26, 14, -20, 10, -21, 6, -22, 0, -21, -2, -14, -3, -4, -8, -2 }, 0.4), PLATE, { l = 4 })
  c:side(-3, 2, -1):side(2, -2, 1) c:crease({ -10, -20, 0, -24, 13, -22 }, -1)
  for i, q in ipairs { { -9, -25, -13, -38, -4, -29 }, { -4, -29, -4, -43, 2, -30 }, { 2, -30, 6, -42, 8, -29 }, { 8, -29, 15, -35, 12, -25 } } do
    c:fill(c:G { q[1], q[2], q[3], q[4], q[5], q[6] }, PLATE, { l = 4 }) c:side(-1, 0, -1)
  end
  c:fill(c:B({ -10, -22, 0, -26, 13, -23 }, 2.6, 2.6, 2.6), RUST, { l = 4, line = 2 })
end

local function kshoulder(c, j)
  c.T = P.at(j.near.s[1], j.near.s[2], j.lean)
  c:fill(c:S { -9, 6, -11, 14, -3, 17, 6, 15, 9, 7 }, PLATE, { l = 3 }) c:side(0, -2, 1)
  c:fill(c:S { -14, 6, -13, -2, -8, -8, 0, -11, 8, -8, 12, -1, 12, 6, 6, 8, -2, 9, -9, 9 }, PLATE, { l = 4 })
  c:side(-5, 4, -1):side(-2, 1, -1):side(2, -3, 1) c:crease({ -13, 4, -1, 6, 12, 4 }, -2)
  for _, q in ipairs { { -7, -7, -15, -22 }, { 1, -10, -3, -27 }, { 8, -7, 10, -21 } } do c:fill(c:G { q[1] - 3, q[2] + 1, q[3], q[4], q[1] + 3, q[2] }, IRON, { l = 4 }) c:side(-1, 0, -1) end
end

local KP = {
  idle = function(f)
    local b = ({ 0, 1, 1, 0 })[f.frame]
    return { hip = { 116, 137 + b }, lean = 6, nh = { 98, 146 + b }, nb = -1, fh = { 149, 124 + b }, fb = -1, nf = { 100, 219 }, ff = { 139, 217 }, wind = ({ 0, 0.4, 0.9, 0.5 })[f.frame], blade = 122, shield = { 154, 126 + b, 2 }, jaw = b }
  end,
  attack = function(f)
    return ({
      { hip = { 112, 143 }, lean = -8, head = 6, nh = { 90, 84 }, nb = 1, fh = { 138, 116 }, fb = -1, nf = { 88, 219 }, ff = { 136, 217 }, wind = 0.2, blade = -140, shield = { 148, 122, -4 }, jaw = 3 },
      { hip = { 108, 146 }, lean = 22, head = -10, nh = { 148, 124 }, nb = -1, fh = { 118, 128 }, fb = -1, nf = { 72, 219, 6 }, ff = { 142, 217 }, wind = 1.6, blade = 24, shield = { 108, 134, 14 }, jaw = 4, back = true,
        slash = { 122, 110, 98, 62, -128, 30, ramp = ramp "33507a 33507a 4f86b0 86c6dc c8f8fb ffffff" } },
      { hip = { 108, 148 }, lean = 26, head = -12, nh = { 142, 146 }, nb = -1, fh = { 118, 132 }, fb = -1, nf = { 72, 219, 6 }, ff = { 142, 217 }, wind = 1.2, blade = 46, shield = { 108, 138, 16 }, jaw = 2, back = true },
    })[f.frame]
  end,
  hurt = function()
    return { hip = { 106, 141 }, lean = -14, head = -12, nh = { 88, 140 }, nb = -1, fh = { 134, 118 }, fb = -1, nf = { 90, 219 }, ff = { 130, 217, -6 }, wind = -0.8, blade = 150, shield = { 140, 122, -16 }, jaw = 5 }
  end,
}
local function kdraw(f)
  local p = KP[f.anim](f)
  local c = P.new(240, 240)
  P.base = MIRROR
  local j = B.solve(big, p)
  j.lean = p.lean
  kcloak(c, j, p.wind)
  if f.anim == "attack" and f.frame == 1 then ksword(c, j.near.h[1], j.near.h[2], p.blade) end
  karm(c, j.far, true)
  if p.back then kshield(c, p.shield[1], p.shield[2], p.shield[3]) end
  kleg(c, j.fleg, true)
  kleg(c, j.nleg)
  kbody(c, j, p.wind)
  kskull(c, j, p.jaw)
  if not p.back then kshield(c, p.shield[1], p.shield[2], p.shield[3]) end
  if p.slash then B.slash(c, p.slash) end
  if not (f.anim == "attack" and f.frame == 1) then ksword(c, j.near.h[1], j.near.h[2], p.blade) end
  karm(c, j.near)
  kshoulder(c, j)
  P.base = nil
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("bone_knight", { path = "enemies/bone_knight", w = 240, h = 240, anchor = { 120, 226 }, draw = kdraw, anims = {
  idle = { frames = 4, fps = 5 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 } } })

---------------------------------------------------------------- Ash Hound
local ASH = ramp "0e0b0f 1c171b 2f282b 4b4142 73645f aa9886"
local EMBER = ramp "5a1712 9c2816 dd4f1e ff8f35 ffd27a fff6d0"
local MAW = ramp "2a0a0c 5a1414 9c2816 dd4f1e ff8f35 ffd27a"

local function leg4(c, x, y, fx, fy, l1, l2, bend, far, hind)
  local b = far and 3 or 4
  local kx, ky, ax, ay = P.ik(x, y, fx, fy - 13, l1, l2, bend)
  c.T = P.at(fx, fy)
  c:fill(c:S { -5, -6, -6.4, 0, -4, 2, 3, 2, 9, 2, 11.4, -1, 8.6, -5, 2, -8 }, ASH, { l = b }) c:side(-1, 2, -1):side(1, -1, 1)
  c:crease({ 3, 1, 4, -4 }, -2) c:crease({ 7, 1, 8, -3 }, -2)
  local joined = { [c.last] = true }
  c.T = P.bone(ax, ay, fx, fy - 2, 11)
  c:fill(c:S { -3.6, -2, -3, 5, -4, 9, 4.6, 9, 3.4, 4, 3.6, -2 }, ASH, { l = b, join = joined }) c:side(-2, 0, -1):side(1, 0, 1)
  joined[c.last] = true
  c.T = P.bone(kx, ky, ax, ay, l2)
  c:fill(c:S { hind and -6 or -5, -3, hind and -7 or -5.4, 4, -3.4, l2 - 8, hind and -5 or -3.8, l2 - 1, -3, l2 + 3, 3.6, l2 + 1, 3, l2 - 7, 5, 5, 5, -3 }, ASH, { l = b, join = joined }) c:side(-3, 0, -1):side(1, 0, 1)
  c:crease({ 0, 4, -0.6, l2 - 4 }, -1)
  joined[c.last] = true
  c.T = P.bone(x, y, kx, ky, l1)
  if hind then c:fill(c:S { -12, -10, -14, 3, -10, 15, -6, l1 + 1, -1, l1 + 5, 5, l1 + 1, 9, 14, 12, 0, 8, -11 }, ASH, { l = b, join = joined })
  else c:fill(c:S { -9, -8, -10, 6, -7, 17, -5, l1 + 1, 0, l1 + 5, 5, l1 + 1, 7.6, 14, 10, 2, 7, -9 }, ASH, { l = b, join = joined }) end
  c:side(-5, 1, -1):side(2, -1, 1) c:crease({ -3, 2, 1, 12, 0, l1 - 1 }, -1, 1, 3, 1) c:crease({ 4, -4, 5, 8, 2, 20 }, 1, 1, 2, 1)
  c.T = P.at(fx, fy)
  for i = 0, 2 do c:fill(c:G { 2 + i * 4, 0, 5 + i * 4, 0, 5.4 + i * 4, 3 }, P.flat "#c9b69a", { line = false }) end
end

local function hound(f)
  local p = ({
    idle = function() local b = ({ 0, 1, 1, 0 })[f.frame]; return { y = b, front = { 158, 144 }, rear = { 96, 148 }, head = { 184, 124 + b, 6 }, jaw = 8 + b * 3, ff = { 170, 222 }, fn = { 154, 226 }, hf = { 96, 222 }, hn = { 78, 226 }, tail = b } end,
    attack = function() return ({
      { y = 8, front = { 150, 160 }, rear = { 92, 146 }, head = { 178, 150, 12 }, jaw = 10, ff = { 172, 222 }, fn = { 152, 226 }, hf = { 92, 222 }, hn = { 70, 226 }, tail = 4 },
      { y = -14, front = { 164, 128 }, rear = { 98, 146 }, head = { 195, 112, -8 }, jaw = 24, ff = { 206, 164 }, fn = { 196, 178 }, hf = { 76, 218 }, hn = { 60, 222 }, tail = -4, leap = true },
      { y = -8, front = { 164, 140 }, rear = { 100, 144 }, head = { 196, 132, 14 }, jaw = 6, ff = { 192, 212 }, fn = { 176, 218 }, hf = { 84, 222 }, hn = { 66, 226 }, tail = -2 },
    })[f.frame] end,
    hurt = function() return { y = 2, front = { 150, 148 }, rear = { 94, 152 }, head = { 168, 118, -34 }, jaw = 14, ff = { 170, 222 }, fn = { 144, 226 }, hf = { 98, 222 }, hn = { 74, 226 }, tail = 5 } end,
  })[f.anim]()
  local c = P.new(240, 240)
  P.base = MIRROR
  local sx, sy, rx, ry = p.front[1], p.front[2], p.rear[1], p.rear[2]
  c.T = P.at(0, 0)
  -- the tail: burnt to the bone, its end still glowing
  c:fill(c:B({ rx - 10, ry - 8, rx - 26, ry - 12 + p.tail, rx - 42, ry - 2 + p.tail, rx - 54, ry + 8 + p.tail * 2 }, 7, 5, 1.6), ASH, { l = 3 }) c:side(-1, 1, -1):side(1, -1, 1)
  c:shade(c:G { 0, 0, 0, 0, 0, 0 }, 0)
  leg4(c, sx + 2, sy + 2, p.ff[1], p.ff[2], 32, 28, -1, true)
  leg4(c, rx + 6, ry + 2, p.hf[1], p.hf[2], 30, 28, 1, true, true)
  -- the body: deep chest, starved belly
  c.T = P.at(0, 0)
  local mx, my = (sx + rx) / 2, (sy + ry) / 2
  local body = c:S { sx + 14, sy - 14, sx + 16, sy + 4, sx + 6, sy + 20, sx - 12, sy + 22, mx - 2, my + 12, rx + 8, ry + 8, rx - 8, ry + 8, rx - 16, ry - 2, rx - 12, ry - 14, rx, ry - 20, mx, my - 18, sx - 8, sy - 26, sx + 6, sy - 24 }
  c:fill(body, ASH, { l = 4 })
  local trunk = c.last
  c:side(-4, 6, -1):side(-2, 3, -1):side(1, -3, 1)
  c:shade(c:S { mx + 10, my + 2, mx - 6, my + 1, rx + 12, ry + 1, rx + 4, ry + 12, mx, my + 18 }, -1)
  for k = 0, 4 do c:crease({ sx - 4 - k * 8, sy - 12 + k, sx - 8 - k * 8, sy + 2 + k * 0.4, sx - 4 - k * 8, sy + 15 - k * 2 }, -1, 1, 3, 1) c:crease({ sx - 1 - k * 8, sy - 10 + k, sx - 5 - k * 8, sy + 2 + k * 0.4 }, 1) end
  -- cracks with the fire still in them
  local function crack(pts, w) c:fill(c:B(pts, w * 0.5, w + 1.4, 0.6), EMBER, { l = 2, line = false, on = { [trunk] = true } }) c:fill(c:B(pts, 0.4, w, 0.4), EMBER, { l = 4, line = false, on = { [c.last] = true } }) end
  crack({ sx - 2, sy - 22, sx - 8, sy - 10, sx - 2, sy - 2, sx - 10, sy + 12 }, 2) crack({ sx - 8, sy - 10, sx - 18, sy - 6, sx - 24, sy + 4 }, 1.6)
  crack({ mx - 4, my - 16, mx - 10, my - 6, mx - 4, my + 2, mx - 12, my + 10 }, 1.6) crack({ rx + 4, ry - 18, rx - 2, ry - 8, rx + 4, ry + 2 }, 1.8) crack({ rx - 2, ry - 8, rx - 12, ry - 4 }, 1.2)
  leg4(c, rx, ry + 4, p.hn[1], p.hn[2], 31, 29, 1, false, true)
  local thigh = c.last
  local TH = { rx, ry }
  c.T = P.at(0, 0)
  trunk = thigh
  crack({ rx - 4, ry - 6, rx + 4, ry + 4, rx - 1, ry + 14, rx + 5, ry + 24 }, 1.8) crack({ rx + 4, ry + 4, rx + 10, ry + 2 }, 1.2)
  leg4(c, sx - 4, sy + 4, p.fn[1], p.fn[2], 33, 29, -1)
  trunk = c.last
  c.T = P.at(0, 0)
  crack({ sx - 8, sy + 2, sx - 2, sy + 14, sx - 7, sy + 24, sx - 3, sy + 34 }, 1.6)
  -- the neck
  local hx, hy = p.head[1], p.head[2]
  c:fill(c:S { hx - 6, hy - 10, hx + 2, hy + 10, sx + 14, sy + 6, sx, sy + 8, sx - 12, sy - 8, sx - 8, sy - 26 }, ASH, { l = 4 }) c:side(-3, 5, -1):side(1, -3, 1)
  trunk = c.last
  crack({ hx - 4, hy - 4, (hx + sx) / 2, (hy + sy) / 2 - 6, sx + 2, sy - 4 }, 1.8) crack({ (hx + sx) / 2, (hy + sy) / 2 - 6, sx + 10, sy + 2 }, 1.2)
  -- a mane of cinders along the spine
  local spine = { { hx - 8, hy - 10 }, { hx - 16, hy - 8 }, { sx - 2, sy - 23 }, { sx - 12, sy - 23 }, { mx + 4, my - 17 }, { mx - 8, my - 17 }, { rx + 6, ry - 19 }, { rx - 6, ry - 18 } }
  for i, q in ipairs(spine) do
    local h = (i < 5 and 15 or 10) + ((i + f.frame) % 2) * 3
    c:fill(c:G { q[1] - 5, q[2] + 4, q[1] - 8 - h * 0.5, q[2] - h, q[1] + 5, q[2] + 3 }, ASH, { l = i % 2 == 0 and 3 or 4 }) c:side(-1, 1, -1)
    c:fill(c:G { q[1] - 5 - h * 0.34, q[2] - h * 0.62, q[1] - 8 - h * 0.5, q[2] - h, q[1] - 2 - h * 0.3, q[2] - h * 0.55 }, EMBER, { l = i % 2 == 0 and 3 or 4, line = false })
  end
  -- the head
  c.T = P.at(hx, hy, p.head[3])
  c:fill(c:S({ -8, -8, -16, -24, -4, -14, 0, -10 }, 0.4), ASH, { l = 3 })
  local ja = P.at(hx, hy, p.head[3] + p.jaw)
  local up = c.T
  c.T = ja                                         -- the lower jaw, with what glows behind it
  c:fill(c:S { -6, 2, 0, 0, 14, 3, 26, 5, 30, 8, 24, 11, 10, 11, -2, 11, -8, 8 }, ASH, { l = 3 }) c:side(-1, 2, -1)
  c:fill(c:S { 0, 1, 14, 3, 26, 5.6, 24, 7.4, 8, 6, 0, 5 }, MAW, { l = 4, line = false })
  for i = 0, 4 do c:fill(c:G { 9 + i * 4, 5 + i * 0.5, 11 + i * 4, 0.6 + i * 0.4 - (i == 4 and 3 or 0), 13 + i * 4, 5.4 + i * 0.5 }, P.flat "#d9c9a8", { line = false }) end
  c.T = up
  c:fill(c:S { -4, 0, 12, 1, 22, 2, 6, 7, -4, 7 }, MAW, { l = 5, line = false })
  c:fill(c:S { -12, 2, -13, -8, -6, -14, 4, -14, 12, -9, 22, -7, 31, -5, 34, -1, 31, 3, 20, 3, 10, 3, 2, 5, -6, 7 }, ASH, { l = 4 })
  c:side(-3, 4, -1):side(1, -2, 1)
  c:crease({ 12, -8, 18, -3, 26, -3 }, -1) c:crease({ 14, -7, 20, -5 }, 1) c:crease({ 16, 0, 22, -1, 28, 0 }, -1) c:crease({ -8, -6, -4, 2 }, -1, 1, 3, 1)
  c:set(c:S { 30, -5, 34, -3, 33, 0, 30, -1 }, 1)
  for i, q in ipairs { { 12, 3, 5 }, { 17, 3, 4 }, { 22, 3, 5 }, { 28, 2.6, 8 } } do c:fill(c:G { q[1] - 1.6, q[2] - 1, q[1] + 1.8, q[2] - 1, q[1] + 0.6, q[2] + q[3] }, P.flat "#e8dab8", { line = false }) end
  c:set(c:S { 3, -9, 9, -7, 11, -4, 5, -5 }, 1)
  c:fill(c:G { 4.4, -8, 8.4, -6.6, 9.4, -5, 5.4, -5.8 }, EMBER, { l = 5, line = false })
  c:fill(c:S({ -6, -10, -12, -28, 1, -16, 4, -12 }, 0.4), ASH, { l = 4 }) c:side(-2, 1, -1) c:shade(c:G { -6, -13, -9.6, -23, -1, -14 }, -1)
  -- sparks that come off it
  c.T = P.at(0, 0)
  for i = 0, 12 do
    local life = ((i * 0.618) % 1 + f.t) % 1                     -- each rises, leans back and goes out
    local x, y = rx - 16 + (i * 41 % 97) - life * 14, my - 24 - (i * 29 % 17) - life * 34
    local r = life < 0.5 and 1 or 0.6
    c:fill(c:G { x - r, y - r, x + r, y - r, x + r, y + r, x - r, y + r }, EMBER, { l = life < 0.35 and 5 or life < 0.7 and 4 or 3, line = false })
  end
  P.base = nil
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("ash_hound", { path = "enemies/ash_hound", w = 240, h = 240, anchor = { 118, 227 }, draw = hound, anims = {
  idle = { frames = 4, fps = 6 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 } } })

---------------------------------------------------------------- Gloom Wisp
local SHROUD = ramp "0b0816 171130 281d4c 432f72 6d50a0 a98cd2"
local GHOST = ramp "1a1238 33246a 5a429e 8f74cf c8b2f0 f4eaff"
local MASK = ramp "150f20 4a4058 82768a b8aca8 e0d6c4 fbf4e4"
local EYE = ramp "4a1470 7a24a8 b44ae0 e48cff f8d8ff ffffff"

local function claw(c, x, y, deg, l)
  c.T = P.at(x, y, deg)
  for i, q in ipairs { { -34, 13 }, { -12, 17 }, { 8, 17 }, { 30, 13 } } do
    local a, n = math.rad(q[1]), q[2]
    local ux, uy = math.cos(a), math.sin(a)
    c:fill(c:B({ ux * 2, uy * 2, ux * n * 0.55 - uy * 1.6, uy * n * 0.55 - ux * 1.6, ux * n, uy * n + 2.4 }, 2.6, 2.4, 0.6), GHOST, { l = l })
  end
  c:fill(c:S { -5, -3, 1, -4.6, 5, -2, 5, 3, 1, 4.6, -5, 3 }, GHOST, { l = l }) c:side(-1, 1, -1):side(1, -1, 1)
end
local function wisp(f)
  local p = ({
    idle = function() local s = math.sin(f.t * 2 * math.pi); return { y = 0, lean = 4, s = s, near = { 150, 132 + s * 2, 40 }, far = { 172, 112 - s * 2, 8 }, open = 0 } end,
    attack = function() return ({
      { y = 4, lean = -12, s = 0.6, near = { 86, 92, -70 }, far = { 132, 78, -60 }, open = 3 },
      { y = -2, lean = 20, s = -1, near = { 182, 110, 0 }, far = { 184, 86, -10 }, open = 7, blast = true },
      { y = 0, lean = 16, s = -0.6, near = { 178, 122, 12 }, far = { 180, 94, 0 }, open = 5 },
    })[f.frame] end,
    hurt = function() return { y = 2, lean = -18, s = 1, near = { 138, 96, -30 }, far = { 154, 86, -50 }, open = 6 } end,
  })[f.anim]()
  local c = P.new(240, 240)
  P.base = MIRROR
  local s, T = p.s, P.at(116, 118 + p.y, p.lean)
  -- the shreds that trail behind and below, each on its own wave
  local function shred(x, y, len, w, dx, l, k)
    c.T = T
    local q = s * k
    c:fill(c:B({ x, y, x + dx * 0.3 + q * 2, y + len * 0.35, x + dx * 0.6 - q * 3, y + len * 0.7, x + dx + q * 6, y + len }, w, w * 0.8, 0.8), SHROUD, { l = l })
    c:side(-2, 0, -1):side(1, 0, 1)
  end
  shred(-16, -4, 84, 15, -36, 3, 1) shred(14, 4, 78, 13, -6, 3, -1) shred(-8, 6, 98, 15, -26, 3, -0.7) shred(4, 8, 96, 14, -14, 3, 0.8)
  -- the far arm
  local fx, fy = P.to(T, 12, -30)
  local function arm(ax, ay, h, l)
    local ex, ey, hx, hy = P.ik(ax, ay, h[1], h[2], 36, 34, -1)
    claw(c, hx, hy, h[3], l)
    c.T = P.at(0, 0)
    c:fill(c:B({ ex, ey, (ex + hx) / 2, (ey + hy) / 2, hx, hy }, 4.4, 3.6, 3), GHOST, { l = l - 1 }) c:side(0, 1, -1)
    c:fill(c:S({ ax - 4, ay - 7, ex + 2, ey - 6, ex + (hx - ex) * 0.6, ey + (hy - ey) * 0.6 - 4, ex + (hx - ex) * 0.62, ey + (hy - ey) * 0.6 + 4, ex + 8, ey + 14 + s * 2, ex + 3, ey + 12, ex - 2, ey + 26 + s * 3, ex - 6, ey + 10, ax - 6, ay + 14 }, 0.5), SHROUD, { l = l })
    c:side(-2, 3, -1):side(1, -2, 1) c:crease({ ax, ay, ex, ey + 4, ex + 2, ey + 14 }, -1, 1, 3, 1)
  end
  arm(fx, fy, p.far, 3)
  -- the body of the shroud
  c.T = T
  c:fill(c:S({ -4, -50, -17, -42, -22, -26, -20, 0, -24 + s, 24, -17, 20, -16 + s * 2, 44, -8, 28, -3 - s * 2, 52, 3, 28, 9 + s, 42, 12, 18, 19 - s, 26, 17, 0, 18, -26, 12, -42 }, 0.5), SHROUD, { l = 4 })
  c:side(-6, 3, -1):side(-3, 1, -1):side(2, -2, 1)
  c:crease({ -12, -34, -14, -6, -18, 18 }, -1, 1, 4, 3) c:crease({ -2, -28, -5, 0, -10, 36 }, -1, 1, 5, 4) c:crease({ 7, -28, 6, 0, 2, 36 }, -1, 1, 5, 3) c:crease({ 13, -24, 12, 0, 12, 14 }, -1, 1, 3, 2)
  c:crease({ 3, -26, 1, 0, -3, 34 }, 1, 1, 2, 1) c:crease({ 10, -26, 10, -4, 8, 26 }, 1, 1, 2, 1)
  -- a cage of ribs with the light it has eaten
  c:fill(c:O(5, -16, 7, 9), P.ramp "170c30 2a1258 4a1470 7a24a8 b44ae0 e48cff", { l = 3 }) c:shade(c:O(5, -16, 4.6, 6), 1) c:shade(c:O(5, -16, 2.6, 3.4), 1) c:set(c:O(5, -16, 1.3, 1.8), 6)
  for k = 0, 2 do c:fill(c:B({ -3, -22 + k * 6, 5, -19.6 + k * 6, 13, -22 + k * 6 }, 1, 1.6, 1), MASK, { l = 3, line = 1 }) end
  -- the hood
  c.T = P.mul(T, P.at(4, -46, -p.lean * 0.4))
  c:fill(c:S({ 16, -12, 14, -24, 4, -33, -8, -33, -20, -24, -27, -8, -22, -10, -24, 4, -18, 2, -14, 14, -4, 10, 4, 15, 12, 8, 15, 0 }, 0.4), SHROUD, { l = 4 })
  c:side(-5, 3, -1):side(2, -3, 1) c:crease({ 2, -30, -10, -24, -17, -8, -15, 6 }, -1, 1, 4, 2) c:crease({ 8, -28, -3, -22, -9, -8 }, 1, 1, 2, 1)
  c:fill(c:S { 15, -12, 12, -23, 4, -26, -4, -20, -6, -8, -3, 4, 4, 9, 11, 5, 14, -2 }, P.ramp "05040c 05040c 0a0818 120d26 1a1238 1a1238", { l = 3 })
  -- the pale mask that is its face
  local o = p.open
  c:fill(c:S { 0, -17, 7, -20, 13, -16, 15, -9, 13.6, -2, 11, 4 + o * 0.6, 7.6, 6 + o, 3.6, 4 + o * 0.6, 0, -2, -1.6, -9 }, MASK, { l = 4 })
  c:side(-3, 2, -1):side(2, -2, 1)
  c:set(c:S { -0.4, -12.6, 3, -12, 6.6, -9.4, 6.8, -5.4, 4, -4, 1, -5.6 }, 1) c:set(c:S { 9, -9.4, 12, -12, 14.6, -12.6, 14, -6.6, 12, -4, 9.4, -5.4 }, 1)
  c:fill(c:O(4.2, -7.6, 1), EYE, { l = 3, line = false }) c:fill(c:O(11.4, -7.8, 1), EYE, { l = 3, line = false })
  c:stamp(4, -8, { "o" }, { o = { EYE, 5 } }) c:stamp(11.4, -8, { "o" }, { o = { EYE, 5 } })
  c:crease({ 2.4, -4, 2.4, 0, 4, 3 }, -2) c:crease({ 12, -4, 11.8, 1 }, -2)              -- tear lines
  c:crease({ 8, -20, 6.4, -15, 9, -12, 7.6, -7 }, -2)                                   -- a crack
  if o > 0 then c:set(c:S { 6, -0.6, 9.6, -0.6, 10, 2 + o * 0.5, 7.8, 4 + o * 0.7, 5.4, 2 + o * 0.5 }, 1) else c:set(c:S { 6, 0, 9.4, 0, 9.4, 3, 7.8, 4.4, 6, 3 }, 1) end
  local nx, ny = P.to(T, -12, -30)
  arm(nx, ny, p.near, 4)
  if p.blast then
    c.T = P.at(200, 98)
    c:fill(c:O(6, 0, 13), EYE, { l = 2, line = false }) c:fill(c:O(6, 0, 10), EYE, { l = 3, line = false }) c:fill(c:O(7, 0, 6.6), EYE, { l = 4, line = false }) c:fill(c:O(8, 0, 3.6), EYE, { l = 6, line = false })
    for _, q in ipairs { { -14, -12, -24, -20 }, { -14, 10, -26, 16 }, { 2, -17, -4, -28 }, { 2, 16, -4, 27 } } do c:fill(c:B({ q[1], q[2], q[3], q[4] }, 3, 2, 0.4), EYE, { l = 3, line = false }) end
  end
  P.base = nil
  c:tidy()
  c:draw(0, 0)
end
sprite.sheet("gloom_wisp", { path = "enemies/gloom_wisp", w = 240, h = 240, anchor = { 122, 220 }, draw = wisp, anims = {
  idle = { frames = 6, fps = 6 }, attack = { frames = 3, fps = 10, loop = false }, hurt = { frames = 1 } } })
