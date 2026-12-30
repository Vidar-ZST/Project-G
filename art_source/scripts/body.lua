-- The skeleton every person stands on: about seven and a half heads tall, joints from a pose, limbs of fixed length.
local P = require("paint")
local B = {}

-- d: the measures of a body in pixels. All of it counts from the middle of the hips.
B.man = { thigh = 38, shin = 36, up = 26, fore = 22, sn = { -13, -39 }, sf = { 11, -40 }, hn = { -5, 1 }, hf = { 6, 0 }, neck = { 1, -45 } }
B.woman = { thigh = 36, shin = 34, up = 24, fore = 21, sn = { -10.5, -36 }, sf = { 9, -37 }, hn = { -5, 1 }, hf = { 5.5, 0 }, neck = { 1, -43 } }

-- p: hip {x, y}, lean, head (degrees), nh and fh (near and far hand), nf and ff (feet, on the ankle), and how the joints bend
function B.solve(d, p)
  local j = {}
  local x, y = p.hip[1], p.hip[2]
  j.hip = P.at(x, y, (p.lean or 0) * 0.35)
  j.torso = P.at(x, y, p.lean or 0)
  local nx, ny = P.to(j.torso, d.neck[1], d.neck[2])
  j.head = P.at(nx, ny, (p.lean or 0) * 0.5 + (p.head or 0))
  local function arm(s, h, bend, short)
    short = short or 1
    local ax, ay = P.to(j.torso, s[1], s[2])
    local ex, ey, hx, hy = P.ik(ax, ay, h[1], h[2], d.up * short, d.fore * short, bend)
    return { s = { ax, ay }, e = { ex, ey }, h = { hx, hy }, up = P.bone(ax, ay, ex, ey, d.up), fore = P.bone(ex, ey, hx, hy, d.fore) }
  end
  local function leg(s, f, bend)
    local ax, ay = P.to(j.hip, s[1], s[2])
    local kx, ky, fx, fy = P.ik(ax, ay, f[1], f[2], d.thigh, d.shin, bend)
    return { s = { ax, ay }, k = { kx, ky }, f = { fx, fy }, up = P.bone(ax, ay, kx, ky, d.thigh), low = P.bone(kx, ky, fx, fy, d.shin), foot = P.at(fx, fy, f[3] or 0) }
  end
  j.near = arm(d.sn, p.nh, p.nb or -1, p.ns)
  j.far = arm(d.sf, p.fh, p.fb or -1, p.fs)
  j.nleg = leg(d.hn, p.nf, p.nk or 1)
  j.fleg = leg(d.hf, p.ff, p.fk or 1)
  return j
end
local ARC = P.ramp "8fa3b0 8fa3b0 b7c7cc d8e4e0 f4f7ee ffffff"
function B.slash(c, s)
  -- the trail of the blade: outer and inner radius, from angle to angle
  c.T = P.at(0, 0)
  local x, y, ro, ri, a, b = s[1], s[2], s[3], s[4], math.rad(s[5]), math.rad(s[6])
  local p = {}
  for i = 0, 12 do local t = a + (b - a) * i / 12; p[#p + 1] = x + math.cos(t) * ro; p[#p + 1] = y + math.sin(t) * ro * 0.92 end
  for i = 12, 0, -1 do local t = a + (b - a) * i / 12; local r = ro - (ro - ri) * (i / 12) ^ 1.5; p[#p + 1] = x + math.cos(t) * r; p[#p + 1] = y + math.sin(t) * r * 0.92 end
  c:fill(c:S(p), s.ramp or ARC, { l = 4, line = false })
  c:side(-3, 5, -1):side(-6, 9, -1):side(1, -2, 1)
end
return B
