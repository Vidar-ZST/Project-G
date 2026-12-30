-- The hall they fight in: a drowned cathedral under the city. Moonlight from a broken window, a few candles that somebody still lights.
local P = require("paint")
local ramp, flat = P.ramp, P.flat
local floor, sin, cos, rad = math.floor, math.sin, math.cos, math.rad

local STONE = ramp "0b0a13 181622 262336 383348 4e485f 6c667e"
local TEPID = ramp "0e0a12 1e1720 312631 4a3a42 675052 8f7468"
local MOON = ramp "0c0f1a 151c2b 212d40 30435a 48647a 7596a3"
local WARM = ramp "120b11 22161c 382327 553636 7c5242 b07f56"
local SLAB = ramp "090a12 11141f 1c2030 292f42 3a435a 566479"
local SLABT = ramp "0c0a11 17151f 262330 393441 544a54 7e6c6c"
local WET = ramp "0b101b 142031 20344a 325169 527d8f 93bcc0"
local SLABW = ramp "110b10 1f151a 332126 4d3234 714b3f a87a55"
local IRON = ramp "09080e 15141c 22212c 34333f 4d4d59 737480"
local CLOTH = ramp "10070f 230d1a 3b1523 58212b 7a3535 a35b4c"
local GOLD = ramp "1a1014 3a2420 62422a 8d6536 b8914e e0c47e"
local FIRE = ramp "b8351f e8622a ff9a3c ffc95e ffe9a8 fffbe6"
local WAX = ramp "2a1c22 584348 8f7a70 c4ac8e e6d6b4 fdf4d8"
local BONE = ramp "18121a 3a3038 5f5254 8a7b73 b3a594 d8ccb4"

local WARMED = { [STONE] = WARM, [MOON] = WARM, [SLAB] = SLABW, [WET] = SLABW, [TEPID] = WARM, [SLABT] = SLABW }
local TEPIDS = { [STONE] = TEPID, [SLAB] = SLABT }
local MOONED = { [STONE] = MOON, [SLAB] = WET }

-- the same numbers every time
local seed = 7
local function rnd(a, b)
  seed = (seed * 1103515245 + 12345) % 2147483648
  local v = (seed // 65536) / 32768
  if not a then return v end
  return a + floor(v * (b - a + 1))
end

-- all that is there changes its colours and its light, whatever part it belongs to
local function light(c, m, map, d)
  P.each(c, m, function(i)
    local r = c.R[i]
    if r then
      if map and map[r] then c.R[i] = map[r] end
      if r ~= FIRE and c.L[i] > 1 or d < 0 then c.L[i] = math.max(1, math.min(6, c.L[i] + d)) end
    end
  end)
end

-- light that fades: the steps of the fade are broken up in a fixed pattern, as older games did it
local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }
local OX, OY = 0, 0
local function pattern(x, y) return (BAYER[y % 4 * 4 + x % 4 + 1] + 0.5) / 16 end
local function candlelight(c, x, y, rx, ry)
  P.each(c, c:O(x, y, rx, ry), function(i, px, py)
    local r = c.R[i]
    if not r or not (WARMED[r] or r == WARM or r == SLABW or r == CLOTH) then return end
    local gx, gy = px + OX, py + OY
    local u, v = (gx - x) / rx, (gy - y) / ry
    local near = 1 - math.sqrt(u * u + v * v) + (pattern(gx, gy) - 0.5) * 0.16
    if near > 0.36 then c.R[i] = WARMED[r] or r elseif near > 0.06 then c.R[i] = TEPIDS[r] or r end
    local d = (near > 0.3 and 1 or 0) + (near > 0.62 and 1 or 0)
    if d > 0 and c.L[i] > 1 then c.L[i] = math.min(6, c.L[i] + d) end
  end)
end
local function dusk(c)
  P.each(c, c:G { -20, -20, 980, -20, 980, 560, -20, 560 }, function(i, px, py)
    local gx, gy = px + OX, py + OY
    local u, v = (gx - 480) / 600, (gy - 290) / (gy < 290 and 330 or 370)
    local far = math.sqrt(u * u + v * v) + (pattern(gx, gy) - 0.5) * 0.09
    local d = (far > 0.76 and 1 or 0) + (far > 0.92 and 1 or 0)
    if d > 0 and c.R[i] and c.R[i] ~= FIRE and c.R[i] ~= WAX then c.L[i] = math.max(1, c.L[i] - d) end
  end)
end

-- the outline of a pointed arch
local function arch(x0, x1, base, spring, k)
  local w, p = x1 - x0, { x0, base, x0, spring }
  for a = 10, 50, 10 do p[#p + 1] = x1 - w * cos(rad(a)); p[#p + 1] = spring - w * sin(rad(a)) * k end
  p[#p + 1] = (x0 + x1) / 2; p[#p + 1] = spring - w * sin(rad(60)) * k
  for a = 50, 10, -10 do p[#p + 1] = x0 + w * cos(rad(a)); p[#p + 1] = spring - w * sin(rad(a)) * k end
  p[#p + 1] = x1; p[#p + 1] = spring; p[#p + 1] = x1; p[#p + 1] = base
  return p
end
local function rect(x, y, w, h) return { x, y, x + w, y, x + w, y + h, x, y + h } end

local function wall(c)
  c:fill(c:G(rect(-4, -4, 968, 280)), STONE, { l = 2, line = false })
  local y, row = -8, 0
  while y < 268 do
    local h = rnd(17, 22)
    local x = -rnd(0, 40)
    while x < 964 do
      local w = rnd(30, 58)
      local l = ({ 2, 2, 3, 3, 3, 3 })[rnd(1, 6)]
      if y < 40 then l = 2 end
      local a, b = rnd(0, 2), rnd(0, 2)
      c:fill(c:G { x + 1 + a * 0.5, y + 1, x + w - 2, y + 1 + b * 0.5, x + w - 2 - a * 0.5, y + h - 2, x + 1, y + h - 2 - b * 0.5 }, STONE, { l = l, line = false })
      if l > 2 then c:side(0, -1, 1) c:side(0, 2, -1) end
      if rnd(1, 6) == 1 and y > 60 then c:crease({ x + w * 0.3, y + 2, x + w * 0.42, y + h * 0.5, x + w * 0.3, y + h - 3 }, -1) end
      if rnd(1, 9) == 1 and y > 60 then c:shade(c:O(x + w * 0.6, y + h * 0.6, 4, 2.4), -1) end
      x = x + w
    end
    y = y + h; row = row + 1
  end
end

local function window(c)
  local SKY = ramp "0b1220 142238 213a55 3a607c 6f9bad c9e6de"
  local PANES = { ramp "0b1220 12222f 1b3a47 2b5c64 4a8a86 93c4b0", ramp "120c18 241628 40243a 653a4a 946057 c79a78", ramp "15121a 2c2523 4d3f2e 7a6540 aa9258 d9c88a", SKY }
  -- the deep frame
  c:fill(c:G(arch(376, 584, 214, 108, 1)), STONE, { l = 4 }) c:side(5, 0, -1):side(-3, -3, 1)
  c:fill(c:G(arch(386, 574, 214, 110, 1)), STONE, { l = 2 })
  c:fill(c:G(arch(391, 569, 214, 111, 1)), STONE, { l = 3 }) c:side(4, 0, -1)
  -- the night behind it, a moon low in it
  c:fill(c:G(arch(398, 562, 208, 112, 1)), SKY, { l = 3, line = 1 })
  local sky = c.last
  c:shade(c:O(512, 92, 66, 60), 1) c:shade(c:O(512, 92, 40, 36), 1) c:fill(c:O(512, 92, 21, 21), SKY, { l = 6, line = false, on = { [sky] = true } }) c:side(4, 4, -1)
  c:on(sky) c:shade(c:S { 398, 150, 430, 138, 470, 146, 520, 136, 564, 148, 564, 160, 500, 156, 440, 162, 398, 160 }, -1)
  -- what is left of the glass: three lancets and a rose above
  local on = { [sky] = true }
  local function glass(m, x0, y0, x1, y1, holes)
    for gy = y0, y1, 15 do
      for gx = x0, x1, 13 do
        local dx, dy = gx + 6.5 - (holes[1] or 0), gy + 7.5 - (holes[2] or 0)
        local broken = dx * dx / (holes[3] * holes[3]) + dy * dy / (holes[4] * holes[4]) < 1 or rnd(1, 9) == 1
        local r = PANES[({ 1, 1, 2, 1, 3, 1, 4 })[rnd(1, 7)]]
        local l = rnd(3, 4)
        if not broken then
          c:fill(c:G { gx + 6.5, gy - 1, gx + 13.4, gy + 7.5, gx + 6.5, gy + 15.6, gx - 0.4, gy + 7.5 }, r, { l = l, line = 1, ink = IRON, on = on })
          c:side(-1, -2, 1)
        end
      end
    end
  end
  glass(nil, 394, 96, 452, 206, { 440, 176, 17, 26 }) glass(nil, 452, 60, 508, 206, { 496, 112, 26, 40 }) glass(nil, 508, 84, 566, 206, { 520, 104, 26, 34 })
  -- stone ribs between them
  local T = {}
  local function rib(pts, w) c:fill(c:B(pts, w, w, w), STONE, { l = 4, join = T }) T[c.last] = true c:side(2, 1, -1) end
  rib({ 453, 210, 453, 118 }, 6) rib({ 507, 210, 507, 118 }, 6)
  rib({ 398, 122, 404, 104, 425, 88, 446, 104, 453, 122 }, 5) rib({ 453, 122, 460, 104, 480, 86, 500, 104, 507, 122 }, 5) rib({ 507, 122, 514, 104, 535, 88, 556, 104, 562, 122 }, 5)
  c:fill(c:O(480, 48, 27, 27), STONE, { l = 4 }) c:side(2, 2, -1) local ring = c.last
  c:fill(c:O(480, 48, 21, 21), SKY, { l = 4, line = 1 }) c:shade(c:O(488, 56, 14, 14), 1) local eye = c.last
  for k = 0, 7 do
    local a = rad(k * 45 + 22)
    if k ~= 1 and k ~= 6 then c:fill(c:O(480 + cos(a) * 13.4, 48 + sin(a) * 13.4, 5.4, 5.4), PANES[k % 3 + 1], { l = 4, line = 1, ink = IRON, on = { [eye] = true } }) c:side(-1, -1, 1) end
  end
  c:fill(c:O(480, 48, 5.6, 5.6), PANES[2], { l = 4, line = 1, ink = IRON })
  -- the sill
  c:fill(c:G { 380, 208, 580, 208, 588, 220, 372, 220 }, STONE, { l = 5 }) c:side(0, 4, -2) c:fill(c:G(rect(384, 221, 192, 8)), STONE, { l = 3 }) c:side(0, 2, -1)
end

-- a clustered column; w: how wide
local function column(c, x, w, toward)
  local h = w / 2
  -- the ribs of the vault rise out of it
  for k = -1, 1 do
    c:fill(c:B({ x + k * h * 0.5, 40, x + k * h * 0.9, 14, x + k * h * 2.2, -20 }, 9, 10, 11), STONE, { l = 3 }) c:side(3 * toward, 0, 1):side(-3 * toward, 0, -1)
  end
  for _, q in ipairs { { -h * 0.62, h * 0.42 }, { h * 0.62, h * 0.42 }, { 0, h * 0.58 } } do
    local a, r = x + q[1], q[2]
    c:fill(c:G { a - r, 44, a + r, 44, a + r, 240, a - r, 240 }, STONE, { l = 4 })
    c:side(-r * 0.7 * toward, 0, -1) c:side(-r * 1.4 * toward, 0, -1) c:side(2.4 * toward, 0, 1)
    c:shade(c:G(rect(a - r, 44, r * 2, 26)), -1)
  end
  for _, y in ipairs { 108, 176 } do c:fill(c:G { x - h - 1, y, x + h + 1, y, x + h + 1, y + 6, x - h - 1, y + 6 }, STONE, { l = 4 }) c:side(-h * 0.8 * toward, 0, -1) c:side(0, 2, -1) end
  -- capital
  c:fill(c:S({ x - h - 9, 30, x + h + 9, 30, x + h + 7, 38, x + h, 50, x - h, 50, x - h - 7, 38 }, 0.6), STONE, { l = 4 }) c:side(-h * toward, 0, -1) c:side(0, 4, -1)
  for k = -2, 2 do c:crease({ x + k * h * 0.44, 48, x + k * h * 0.52, 40, x + k * h * 0.6 + 3, 35 }, -1, 1, 3, 1) end
  c:fill(c:G { x - h - 11, 24, x + h + 11, 24, x + h + 11, 31, x - h - 11, 31 }, STONE, { l = 4 }) c:side(0, 3, -1) c:side(-h * toward, 0, -1)
  -- base
  c:fill(c:G { x - h - 3, 234, x + h + 3, 234, x + h + 6, 246, x - h - 6, 246 }, STONE, { l = 4 }) c:side(0, 4, -1) c:side(-h * toward, 0, -1)
  c:fill(c:G { x - h - 10, 246, x + h + 10, 246, x + h + 12, 272, x - h - 12, 272 }, STONE, { l = 3 }) c:side(0, -3, 2) c:side(-h * 1.1 * toward, 0, -1) c:side(0, 5, -1)
end

local function chain(c, x, y)
  local k = 0
  for j = -6, y, 7 do
    k = k + 1
    if k % 2 == 0 then c:fill(c:B({ x, j, x, j + 8 }, 2.4, 2.4, 2.4), IRON, { l = 4 })
    else c:fill(c:O(x, j + 4, 3.4, 5), IRON, { l = 5 }) c:side(1, 1, -1) c:set(c:O(x, j + 4, 1.2, 2.6), 1) end
  end
end
local function cage(c, x0, y0, s)
  chain(c, x0, y0 - 8)
  local was, x, y = c.T, 0, 0
  c.T = P.at(x0, y0, 0, s)
  c:fill(c:S({ x - 17, y + 12, x - 12, y + 2, x, y - 4, x + 12, y + 2, x + 17, y + 12 }, 0.5), IRON, { l = 4 }) c:side(4, 2, -1)
  -- somebody was left in it
  c:fill(c:S { x - 6, y + 34, x, y + 29, x + 7, y + 32, x + 8, y + 40, x + 3, y + 45, x - 4, y + 44, x - 7, y + 40 }, BONE, { l = 3 }) c:side(2, 2, -1) c:set(c:O(x - 2, y + 39, 1.6, 1.8), 1) c:set(c:O(x + 4, y + 38, 1.6, 1.8), 1)
  c:fill(c:B({ x - 10, y + 58, x, y + 50, x + 10, y + 57 }, 4, 5, 4), BONE, { l = 2 }) c:fill(c:B({ x - 2, y + 45, x, y + 60 }, 3, 3, 3), BONE, { l = 3 })
  for k = 0, 4 do local q = x - 16 + k * 8; c:fill(c:B({ q * 0.9 + x * 0.1, y + 10, q, y + 36, q, y + 62 }, 2.2, 2.2, 2.2), IRON, { l = 5 }) c:side(1, 0, -1) end
  c:fill(c:G { x - 19, y + 60, x + 19, y + 60, x + 17, y + 67, x - 17, y + 67 }, IRON, { l = 4 }) c:side(0, 3, -1) c:fill(c:G(rect(x - 18, y + 34, 36, 3)), IRON, { l = 4 }) c:side(0, 1, -1)
  c.T = was
end

local function niche(c, x0, x1, kind)
  local m = (x0 + x1) / 2
  c:fill(c:G(arch(x0 - 10, x1 + 10, 252, 118, 0.9)), STONE, { l = 4 }) c:side(5, 0, -1):side(-3, -3, 1)
  c:fill(c:G(arch(x0, x1, 252, 120, 0.9)), STONE, { l = 1 }) c:fill(c:G(arch(x0 + 5, x1 + 5, 252, 122, 0.9)), STONE, { l = 2, line = false, on = { [c.last] = true } })
  if kind == "saint" then
    -- a saint of stone whose head is gone
    c:fill(c:G { m - 26, 232, m + 26, 232, m + 29, 252, m - 29, 252 }, STONE, { l = 3 }) c:side(0, -3, 1):side(-10, 0, -1)
    c:fill(c:S({ m - 12, 128, m + 12, 128, m + 21, 144, m + 19, 180, m + 23, 232, m - 23, 232, m - 19, 180, m - 21, 144 }, 0.4), STONE, { l = 3 })
    c:side(12, 0, 1) c:side(-10, 0, -1)
    for _, q in ipairs { { -12, 1 }, { -4, -1 }, { 5, -1 }, { 13, -1 } } do c:crease({ m + q[1] * 0.6, 168, m + q[1], 200, m + q[1] * 1.2, 230 }, q[2], 1, 3, 2) end
    c:fill(c:S({ m - 6, 128, m - 7, 119, m - 2, 116, m + 3, 119, m + 7, 117, m + 6, 128 }, 0.8), STONE, { l = 4 }) c:side(-3, 0, -1)
    -- hands on the hilt of a stone sword
    c:fill(c:G { m - 3, 158, m + 3, 158, m + 2.4, 226, m, 231, m - 2.4, 226 }, STONE, { l = 4 }) c:side(-2, 0, -1) c:fill(c:G(rect(m - 12, 157, 24, 5)), STONE, { l = 4 }) c:side(0, 2, -1)
    c:fill(c:S { m - 19, 142, m - 20, 158, m - 8, 158, m - 3, 150, m + 4, 150, m + 9, 158, m + 20, 158, m + 19, 142, m + 12, 150, m, 145, m - 12, 150 }, STONE, { l = 4 }) c:side(-12, 0, -1) c:side(0, 4, -1)
  elseif kind == "cage" then
    c:fill(c:G { m - 44, 236, m + 48, 236, m + 48, 252, m - 44, 252 }, STONE, { l = 2, line = 1 }) c:side(0, -2, 1)
    cage(c, m, 74, 1.5)
  else
    -- a gate nobody opens
    for k = 0, 6 do local x = x0 + 8 + k * (x1 - x0 - 16) / 6; c:fill(c:G(rect(x - 2, 60, 4, 192)), IRON, { l = 4, on = nil }) c:side(-1.4, 0, -1) end
    c:fill(c:G(rect(x0, 150, x1 - x0, 6)), IRON, { l = 4 }) c:side(0, 3, -1) c:fill(c:G(rect(x0, 206, x1 - x0, 6)), IRON, { l = 4 }) c:side(0, 3, -1)
    for k = 0, 6 do local x = x0 + 8 + k * (x1 - x0 - 16) / 6; c:fill(c:O(x, 153, 1.6, 1.6), IRON, { l = 6, line = false }) c:fill(c:O(x, 209, 1.6, 1.6), IRON, { l = 6, line = false }) end
    c:fill(c:G { m - 8, 174, m + 8, 174, m + 8, 190, m - 8, 190 }, IRON, { l = 5 }) c:side(3, 3, -1) c:set(c:O(m, 181, 2, 2), 1) c:set(c:G(rect(m - 1, 181, 2, 5)), 1)
  end
end

local function banner(c, x, w, len, tear)
  c:fill(c:G(rect(x - w / 2 - 7, 44, w + 14, 4)), IRON, { l = 5 }) c:side(0, 2, -1)
  local h, b = w / 2, 48 + len
  c:fill(c:S({ x - h, 48, x + h, 48, x + h - 1, b - 30, x + h + 1, b - 6 + tear, x + h * 0.6, b - 18, x + h * 0.3, b + 4, x, b - 10, x - h * 0.35, b + 10 - tear, x - h * 0.6, b - 8, x - h, b }, 0.7), CLOTH, { l = 4 })
  c:side(3, 0, -1):side(-2, 0, 1)
  c:crease({ x - h * 0.5, 50, x - h * 0.3, 90, x - h * 0.6, b - 20 }, -1, 1, 6, 3) c:crease({ x + h * 0.5, 50, x + h * 0.6, 100, x + h * 0.3, b - 20 }, -1, 1, 7, 3) c:crease({ x, 50, x + h * 0.12, 90, x, b - 20 }, 1, 1, 3, 2)
  -- a sun gone dull
  local on = c.last
  for k = 0, 7 do local a = rad(k * 45); c:fill(c:B({ x + cos(a) * 8, 90 + sin(a) * 8, x + cos(a) * 15, 90 + sin(a) * 15 }, 3, 2, 0.8), GOLD, { l = 4, line = false, on = { [on] = true } }) end
  c:fill(c:O(x, 90, 6.4, 6.4), GOLD, { l = 4, line = false }) c:side(2, 2, -1) c:fill(c:O(x, 90, 3, 3), CLOTH, { l = 2, line = false })
  c:shade(c:G(rect(x - h, 48, w, 10)), -1)
  c:fill(c:S { x + h * 0.3, 122, x + h * 0.6, 128, x + h * 0.4, 140 }, STONE, { l = 2, line = false })
end

local function ground(c)
  c:fill(c:G(rect(-4, 268, 968, 276)), SLAB, { l = 1, line = false })
  local ys = { 268 }
  local step = 13
  while ys[#ys] < 548 do ys[#ys + 1] = ys[#ys] + step; step = step * 1.24 end
  local function X(u, y) return 480 + u * (y + 90) / 630 end
  for r = 1, #ys - 1 do
    local y0, y1 = ys[r] + 0.6, ys[r + 1] - 1.2
    local at = {}
    for k = -8, 9 do at[k] = k * 128 + (r % 2) * 64 + rnd(-16, 16) end
    for k = -8, 8 do
      local u, u1, g = at[k], at[k + 1], 1.6
      local a, b, d, e = X(u + g, y0), X(u1 - g, y0), X(u1 - g, y1), X(u + g, y1)
      local l = rnd(1, 4) == 1 and 2 or 3
      if b > -10 and a < 970 then
        c:fill(c:G { a, y0, b, y0 + rnd(0, 1), d - rnd(0, 3), y1, e, y1 - rnd(0, 1) }, SLAB, { l = l, line = false })
        c:side(0, -1, 1) c:side(0, 2, -1)
        local w = b - a
        if rnd(1, 3) == 1 then c:crease({ a + w * 0.2, y0 + 1, a + w * 0.36, (y0 + y1) / 2, a + w * 0.3, y1 }, -1, 1, 1.4, 1) c:crease({ a + w * 0.36, (y0 + y1) / 2, a + w * 0.6, y0 + (y1 - y0) * 0.64 }, -1) end
        if rnd(1, 3) == 1 then c:crease({ a + w * 0.55, y0 + (y1 - y0) * 0.3, a + w * 0.7, y0 + (y1 - y0) * 0.35 }, 1) end
        if rnd(1, 3) == 1 then local q = a + w * rnd(2, 8) / 10; c:shade(c:G { q, y1 + 1, q + w * 0.04, y1 - (y1 - y0) * 0.24, q + w * 0.1, y1 - (y1 - y0) * 0.16, q + w * 0.15, y1 + 1 }, -2) end
        for _ = 1, 3 do local q, t = a + w * rnd(1, 9) / 10, y0 + (y1 - y0) * rnd(2, 8) / 10; c:crease({ q, t, q + rnd(1, 4), t }, rnd(0, 1) * 2 - 1) end
      end
    end
  end
  -- the foot of the wall throws a shadow
  light(c, c:G(rect(-4, 268, 968, 5)), nil, -1)
end

local function rubble(c, x, y, s, n, base)
  for k = 1, n do
    local a, b = x + rnd(-30, 30) * s, y + rnd(-5, 5) * s
    local r = rnd(5, 13) * s
    c:fill(c:G { a - r, b, a - r * 0.7, b - r * 0.8, a + r * 0.1, b - r * 1.05, a + r * 0.8, b - r * 0.6, a + r, b, a + r * 0.3, b + r * 0.28, a - r * 0.6, b + r * 0.24 }, base or STONE, { l = 4 })
    c:side(r * 0.8, r * 0.5, -1) c:shade(c:G { a - r, b - r * 0.3, a + r * 0.2, b - r * 0.3, a + r * 0.4, b + r, a - r, b + r }, -1)
  end
end

local function candle(c, x, y, h, w)
  c:fill(c:S({ x - w, y - h, x + w, y - h, x + w, y, x - w, y }, 0.8), WAX, { l = 4 }) c:side(-w, 0, -1) c:set(c:G(rect(x - w, y - h, w * 2, 2)), 6)
  if h > 8 then c:crease({ x - w + 1, y - h + 2, x - w + 1, y - h * 0.4 }, 1) end
  c:fill(c:S({ x, y - h - 11, x + 2.6, y - h - 4, x, y - h - 1, x - 2.6, y - h - 4 }, 0.3), FIRE, { l = 3, line = false }) c:set(c:S { x, y - h - 7, x + 1.2, y - h - 4, x, y - h - 2, x - 1.2, y - h - 4 }, 6)
end

local function altar(c)
  -- two steps and the stone table under the window
  c:fill(c:G { 372, 258, 588, 258, 600, 276, 360, 276 }, STONE, { l = 4 }) c:side(0, 9, -2) c:side(0, -2, 1)
  c:fill(c:G { 396, 246, 564, 246, 570, 262, 390, 262 }, STONE, { l = 4 }) c:side(0, 8, -2) c:side(0, -2, 1)
  c:fill(c:G(rect(432, 214, 96, 36)), STONE, { l = 3 }) c:side(5, 0, -1):side(-4, 0, 1)
  for k = 0, 2 do c:fill(c:G(arch(440 + k * 28, 460 + k * 28, 246, 230, 0.7)), STONE, { l = 2, line = false }) c:side(-2, -2, -1) end
  c:fill(c:G { 422, 204, 538, 204, 540, 215, 420, 215 }, STONE, { l = 5 }) c:side(0, 5, -2)
  -- a cloth left on it
  c:fill(c:S({ 462, 203, 500, 203, 502, 216, 499, 236, 492, 230, 484, 240, 475, 232, 466, 238, 461, 216 }, 0.6), CLOTH, { l = 4 }) c:side(0, 9, 1) c:side(3, 0, -1) c:crease({ 474, 214, 472, 232 }, -1, 1, 3, 2) c:crease({ 490, 214, 492, 230 }, -1, 1, 3, 2)
  -- a skull that keeps watch
  c:fill(c:S { 474, 193, 480, 188, 488, 190, 490, 196, 487, 200, 486, 204, 477, 204, 476, 200, 473, 198 }, BONE, { l = 4 }) c:side(2, 2, -1) c:set(c:O(478.4, 197, 1.8, 2), 1) c:set(c:O(485, 197, 1.8, 2), 1) c:set(c:G(rect(481, 200, 1, 2)), 1)
end

local function hall(c)
  seed = 7
  c.T = P.at(0, 0)
  wall(c)
  niche(c, 172, 268, "saint") niche(c, 692, 788, "cage")
  -- the outermost bays are open passages
  for _, q in ipairs { { -46, 62 }, { 898, 1006 } } do
    c:fill(c:G(arch(q[1] - 10, q[2] + 10, 268, 128, 0.9)), STONE, { l = 4 }) c:side(5, 0, -1):side(-3, -3, 1) c:fill(c:G(arch(q[1], q[2], 268, 130, 0.9)), STONE, { l = 1 })
  end
  window(c) altar(c)
  ground(c)
  altar(c)
  column(c, 118, 46, 1) column(c, 842, 46, -1) column(c, 322, 54, 1) column(c, 638, 54, -1)
  banner(c, 322, 44, 118, 5) banner(c, 638, 44, 104, -5)
  chain(c, 236, 58) chain(c, 560, 18)
  rubble(c, 706, 284, 1, 7) rubble(c, 60, 286, 0.9, 6) rubble(c, 900, 292, 1.1, 6) rubble(c, 390, 284, 0.7, 5)

  -- moonlight: down the wall, over the altar, long across the floor
  local M = MOONED
  light(c, c:G { 380, 214, 580, 214, 620, 268, 340, 268 }, M, 0) light(c, c:G { 404, 214, 556, 214, 580, 268, 380, 268 }, nil, 1)
  light(c, c:G { 330, 268, 630, 268, 800, 540, 160, 540 }, M, 0)
  for _, q in ipairs { { 400, 450, 312, 402, 330 }, { 457, 503, 430, 530, 480 }, { 510, 560, 558, 648, 630 } } do
    local a0, b0, a1, b1, tip = q[1], q[2], q[3], q[4], q[5]
    local k = 0.86
    light(c, c:G { a0, 278, b0, 278, b0 + (b1 - b0) * k, 430, b0 + (b1 - b0) * 0.96, 462, tip, 498, a0 + (a1 - a0) * 0.96, 462, a0 + (a1 - a0) * k, 430 }, nil, 1)
  end
  -- the light inside the frame, and on the sides of the columns that face it
  light(c, c:G { 349, 60, 372, 60, 372, 268, 349, 268 }, M, 0) light(c, c:G { 588, 60, 611, 60, 611, 268, 588, 268 }, M, 0)
  light(c, c:G(arch(376, 584, 214, 108, 1)), M, 0)

  -- water stands in the hollows of the floor
  for _, q in ipairs { { 480, 340, 92, 11 }, { 586, 392, 70, 9 }, { 372, 452, 104, 12 }, { 660, 486, 120, 13 }, { 250, 330, 44, 5 }, { 860, 440, 70, 9 }, { 120, 486, 80, 10 } } do
    local x, y, a, b = q[1], q[2], q[3], q[4]
    local m = c:S { x - a, y - b * 0.2, x - a * 0.86, y - b * 0.7, x - a * 0.4, y - b * 0.6, x - a * 0.1, y - b * 0.95, x + a * 0.5, y - b * 0.9, x + a * 0.7, y - b * 0.4, x + a * 0.96, y - b * 0.3, x + a, y + b * 0.3, x + a * 0.6, y + b * 0.8, x + a * 0.1, y + b * 0.7, x - a * 0.4, y + b, x - a * 0.8, y + b * 0.6 }
    c:fill(m, WET, { l = 3, line = 1 }) c:side(0, -2, -1) c:side(0, 2, 1)
    local near = math.abs(x - 480) < 150
    for k = -2, 2 do local w = a * (0.5 - math.abs(k) * 0.14); c:shade(c:G(rect(x - w + k * a * 0.12, y + k * b * 0.24, w * 1.4, 1)), near and 2 or 1) end
    if near then c:shade(c:S { x - a * 0.4, y - b * 0.1, x, y - b * 0.4, x + a * 0.4, y, x, y + b * 0.35 }, 1) end
  end

  -- candles, and the warmth around them
  local spots = { { 352, 268 }, { 608, 268 }, { 26, 288 }, { 934, 286 }, { 436, 204 }, { 524, 204 } }
  for _, q in ipairs(spots) do
    local x, y = q[1], q[2]
    if y > 230 then candlelight(c, x, y - 24, 92, 78) else candlelight(c, x, y - 8, 36, 28) end
  end
  for _, q in ipairs(spots) do
    local x, y = q[1], q[2]
    if y > 230 then
      candle(c, x - 11, y - 2, 12, 3) candle(c, x + 10, y - 3, 17, 3.4) candle(c, x, y - 1, 26, 3.8) candle(c, x - 5, y + 5, 8, 3) candle(c, x + 6, y + 5, 11, 3)
      c:fill(c:S { x - 18, y + 5, x - 6, y + 2, x + 10, y + 3, x + 18, y + 6, x + 8, y + 9, x - 8, y + 9 }, WAX, { l = 3, line = 1, under = false }) c:side(0, 2, -1)
    else candle(c, x, y, 10, 2.6) candle(c, x + (x < 480 and 9 or -9), y, 6, 2.4) end
  end

  dusk(c)
  -- dust in the light
  for _ = 1, 46 do
    local y = rnd(90, 440); local s = 90 + (y - 90) * 0.35; local x = 480 + rnd(-100, 100) / 100 * s
    c:stamp(x, y, { "." }, { ["."] = rnd(1, 3) == 1 and "#93bcc0" or "#527d8f" })
  end
end

-- pixelart.studio takes pictures up to 512 pixels, so the hall is four quarters; render.py joins them
local M = 16
sprite.sheet("dungeon", { path = "backgrounds/dungeon", single = true, tiles = 2, w = 480, h = 270, anchor = { 0, 0 }, anims = { idle = { frames = 4 } },
  draw = function(f)
    local k = f.frame - 1
    local ox, oy = k % 2 * 480, k // 2 * 270
    local c = P.new(480 + M * 2, 270 + M * 2)
    local was = P.base
    P.base = P.at(M - ox, M - oy)
    OX, OY = ox - M, oy - M
    hall(c)
    P.base = was
    c:tidy()
    c:draw(-M, -M, 480, 270)
  end })
