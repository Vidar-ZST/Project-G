-- What the large portraits share: a head 68 pixels high, turned a little to the right. The point under the chin is 0, 0.
local P = require("paint")
local U = {}
local flat = P.flat

-- an eye: x, y its middle, w its width, h how far it is open; far: the one that turns away
function U.eye(c, o)
  local x, y, w, h, far = o.x, o.y, o.w, o.h, o.far
  local L, R = x - w / 2, x + w / 2
  local lash = o.lash
  local tl = o.tilt or 0
  -- the white, in the shade of the lid
  c:fill(c:S({ L, y + 1 + tl, L + w * 0.28, y - h * 0.5, x + w * 0.12, y - h * 0.62, R - w * 0.12, y - h * 0.3, R, y + 0.6 - tl, R - w * 0.25, y + h * 0.42, x, y + h * 0.5, L + w * 0.25, y + h * 0.36 }, 0.1), o.white, { l = 4, line = false })
  local white = c.last
  c:shade(c:G { L - 1, y - h, R + 1, y - h, R + 1, y - h * 0.22, L - 1, y - h * 0.1 }, -1)
  -- the iris and what shines in it
  local ix, ir = x + (o.look or 1.2), o.ir or h * 0.52
  local on = { [white] = true }
  c:fill(c:O(ix, y - h * 0.06, ir * 0.92, ir * 1.1), o.iris, { l = 3, line = false, on = on })
  on[c.last] = true
  c:shade(c:G { L, y - h, R, y - h, R, y - h * 0.12, L, y - h * 0.12 }, -1)
  c:shade(c:O(ix, y + h * 0.26, ir * 0.7, ir * 0.5), 2)
  c:fill(c:O(ix, y - h * 0.04, ir * 0.36, ir * 0.55), flat(o.pupil or "#140a14"), { line = false, on = on })
  c:stamp(math.floor(ix - ir * 0.7), y - h * 0.36, far and { "w" } or { "ww", "w." }, { w = flat "#ffffff" })
  -- the lid: heavy, thickest at the outer corner; then the lower lashes and the fold above
  if far then
    c:fill(c:B({ L - 0.6, y - h * 0.08 + tl, L + w * 0.28, y - h * 0.52, x + w * 0.14, y - h * 0.66, R, y - h * 0.34, R + 1.4, y + 0.4 - tl }, 1.2, o.lid or 2.2, 1.6), lash, { l = 2, line = false })
  else
    c:fill(c:B({ L - 1.8, y + 0.8 + tl, L + w * 0.2, y - h * 0.42, x + w * 0.08, y - h * 0.64, R - w * 0.14, y - h * 0.38, R + 0.6, y + 0.8 - tl }, 1.8, o.lid or 2.6, 1.2), lash, { l = 2, line = false })
  end
end
-- two pixels wide strokes on the skin (its own part), step d
function U.strokes(c, list)
  for _, s in ipairs(list) do c:crease(s[1], s[2], s[3], s[4], s[5]) end
end
function U.hair(c, ramp, l, pts, keep, o) o = o or {}; o.l = l; c:fill(c:S(pts, keep or 0.35), ramp, o); return c.last end
-- one lock of hair: a brush stroke with a dark edge below and light along its upper side
function U.lock(c, ramp, l, pts, w0, wa, wb, o)
  o = o or {}; o.l = l; if o.line == nil then o.line = 2 end
  c:fill(c:B(pts, w0, wa, wb), ramp, o); c:side(o.dx or 1.4, o.dy or 1.4, -1)
  if o.glow then local q = {}; for i = 1, #pts, 2 do q[i] = pts[i] + (o.gx or -0.8); q[i + 1] = pts[i + 1] + (o.gy or -0.8) end c:crease(q, o.glow, 0.5, wa * 0.42, 0.4) end
  return c.last
end

-- a woman's face, from the brow to the chin. o: skin, lip, iris, brow (ramps), look, open (how wide the eyes are), tilt (outer corners up), age (lines, 0 to 1)
function U.woman(c, o)
  local SKIN, tl, open = o.skin, o.tilt or 0, o.open or 1
  local W = o.white or P.ramp "7d5f74 a78c98 d6c8c6 f6efe6 ffffff ffffff"
  local LASH = o.lash or P.ramp "1c0f18 1c0f18 2c1820 3a2228 3a2228 3a2228"
  c:fill(c:S { -17, -42, -17, -27, -15, -17, -9, -7, -1, -1, 4, 0.8, 9, -0.6, 13.6, -6, 17, -15, 19.2, -24, 18.4, -31, 20.4, -38, 20.2, -50, 13, -62, -2, -66, -13, -58 }, SKIN, { l = 4 })
  local face = c.last
  -- the planes, softer than a man's
  c:shade(c:S { -20, -34, -14, -28, -12, -20, -6, -11, 1, -5, 9, -2, 6, 4, -4, 2, -14, -8, -20, -20 }, -1)
  if o.gaunt then c:shade(c:S { -11.5, -21, -7, -17, -4, -11, -6, -9, -11, -15 }, -1) end
  c:shade(c:S { -12, -41, -4, -42, 3, -39.6, 5, -36, 3, -33, -4, -34, -12, -34 }, -1)
  c:shade(c:S { 9.6, -39.6, 15, -41, 21, -39, 20, -34, 14, -34.6, 9, -35 }, -1)
  c:shade(c:S { 16.4, -26, 21, -27, 19, -14, 13, 0, 10, 1, 13.4, -8, 16, -17 }, -1)
  c:shade(c:S { -8, -26, -2, -27, 4, -25, 3, -20.6, -4, -20.6 }, 1) c:shade(c:S { -5, -25, 0, -25.4, 1.4, -23, -3, -22.6 }, 1)
  c:shade(c:S { -7, -58, 4, -60, 12, -56, 13.6, -48, 4, -45, -7, -46 }, 1) c:shade(c:S { 13.6, -26, 16.4, -26.4, 16.4, -22, 13.8, -21.6 }, 1)
  -- the nose: narrow
  c:shade(c:S { 7, -37, 9.4, -37, 10, -30, 12.4, -23.4, 12, -20.6, 9.8, -20.4, 9, -26 }, 1)
  c:shade(c:S { 5.6, -38, 7, -35, 7.6, -29, 6.8, -23.6, 5, -22, 4.8, -27, 5, -33 }, -1)
  c:shade(c:S { 6.4, -20.6, 9, -19.4, 12, -19.6, 12.4, -20.4, 11.6, -17.6, 7.6, -17.4 }, -1)
  c:crease({ 5.6, -21.8, 6, -19.6, 7.6, -19 }, -2) c:crease({ 8.6, -18.9, 9.8, -19.2 }, -2) c:crease({ 12.8, -21.6, 12, -19.4 }, -1)
  c:set(c:S { 10, -24, 11.6, -23.4, 11.6, -21.6, 10.2, -21.6 }, 6)
  -- the mouth
  local ids = { [face] = true }
  local LIP = o.lip
  c:fill(c:S({ 0.6, -11.4, 4, -13.8, 7.2, -14.8, 8.8, -14, 10.4, -14.7, 12.6, -13.6, 14.6, -11.5, 12, -8.6, 9, -7.5, 5, -8 }, 0.2), LIP, { l = 4, line = false, on = ids })
  c:shade(c:S { 0, -11.2, 4, -14.6, 9, -15.6, 13, -14.6, 15, -11.4, 8.6, -11 }, -1) c:shade(c:S { 5, -10.2, 9, -10.2, 11, -9.6, 8, -8.6 }, 1)
  c:crease({ 0.4, -11.4, 4, -11, 8.6, -11.3, 11, -11, 14.8, -11.5 }, -3, 0.8, 1.4, 0.6)
  c:on(face)
  c:crease({ 5.6, -6.4, 9, -6.2 }, -1, 1, 1.8, 0.8) c:shade(c:S { 5, -4.4, 9, -4.4, 9, -1.8, 5.6, -1.6 }, 1)
  if (o.age or 0) > 0 then c:crease({ 0.4, -19, -1.6, -15.4, -1.6, -12 }, -1, 0.6, 1.4, 0.4) c:crease({ -9, -29, -4, -27.6, 0, -28.4 }, -1, 0.6, 1.2, 0.6) end
  -- the eyes
  U.eye(c, { x = -4, y = -32.6, w = 13.2, h = 7 * open, look = o.look or 1.8, ir = 3.3 * (0.7 + 0.3 * open), iris = o.iris, white = W, lash = LASH, lid = 2.8, tilt = -tl })
  U.eye(c, { x = 14.4, y = -33, w = 8.4, h = 6.4 * open, look = o.look2 or 1, ir = 2.9 * (0.7 + 0.3 * open), iris = o.iris, white = W, lash = LASH, far = true, lid = 2.6, tilt = tl })
  c:fill(c:B({ -9.6, -34.6 - tl, -11.6, -36 - tl, -13.4, -37.8 - tl }, 2, 1.4, 0.6), LASH, { l = 2, line = false })
  c.cur = ids
  c:crease({ -10, -37.6 - tl, -4, -39 - tl * 0.4, 2, -36.6 }, -1, 0.8, 1.4, 0.6) c:crease({ -8, -28.6, -3, -27.8, 1, -28.8 }, -1, 0.6, 1.2, 0.6)
  -- the brows
  local b = o.frown or 0
  c:fill(c:B({ -13, -41.6 - tl, -8, -45 - tl * 0.6 + b * 0.4, -2, -44.4 + b * 0.8, 4, -41.6 + b }, 1.2, 2.6, 2), o.brow, { l = 3, line = false, on = ids }) c:side(0, 1.2, -1)
  c:fill(c:B({ 9.8, -41.6 + b, 14, -44.6 + b * 0.6, 18, -44.6, 20.4, -42 - tl * 0.5 }, 1.8, 2.2, 1), o.brow, { l = 3, line = false, on = ids }) c:side(0, 1.2, -1)
  c.cur = ids
  return ids, face
end
return U
