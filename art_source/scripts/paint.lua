-- The paintbrush: hard-edged shapes on a pixel grid, shaded in whole steps, one dark line round every part.
local P = {}
P.__index = P
local floor, ceil, max, min, abs, sqrt = math.floor, math.ceil, math.max, math.min, math.abs, math.sqrt

-- A material: six steps, "line deep shade base light glint".
function P.ramp(s)
  local r = {}
  for c in s:gmatch("%x%x%x%x%x%x") do r[#r + 1] = "#" .. c end
  while #r < 6 do r[#r + 1] = r[#r] end
  return r
end
function P.flat(c) return { c, c, c, c, c, c } end

function P.new(w, h)
  local c = setmetatable({ w = w, h = h, R = {}, L = {}, I = {}, box = {}, n = 0 }, P)
  c.T = { 1, 0, 0, 1, 0, 0 }
  return c
end

-- places: at (origin, turn in degrees, scale) and bone (from a joint to the next: x is forward, y runs down the bone)
function P.at(x, y, deg, s, base)
  local a = math.rad(deg or 0)
  s = s or 1
  local ca, sa = math.cos(a) * s, math.sin(a) * s
  local t = { ca, sa, -sa, ca, x, y }
  if base then return P.mul(base, t) end
  return t
end
function P.mul(p, q)
  return { p[1] * q[1] + p[3] * q[2], p[2] * q[1] + p[4] * q[2], p[1] * q[3] + p[3] * q[4], p[2] * q[3] + p[4] * q[4],
    p[1] * q[5] + p[3] * q[6] + p[5], p[2] * q[5] + p[4] * q[6] + p[6] }
end
function P.to(t, x, y) return t[1] * x + t[3] * y + t[5], t[2] * x + t[4] * y + t[6] end
function P.bone(ax, ay, bx, by, len, wide)
  local dx, dy = bx - ax, by - ay
  local d = sqrt(dx * dx + dy * dy)
  if d < 0.01 then d = 0.01 end
  local k = 1 / (len or d)
  wide = wide or 1
  return { dy / d * wide, -dx / d * wide, dx * k, dy * k, ax, ay }
end
-- the joint between a and b; bend 1 pushes it forward (right for a hanging limb), -1 back
function P.ik(ax, ay, bx, by, l1, l2, bend)
  local dx, dy = bx - ax, by - ay
  local d = sqrt(dx * dx + dy * dy)
  local far = (l1 + l2) * 0.999
  if d > far then bx, by = ax + dx / d * far, ay + dy / d * far; dx, dy = bx - ax, by - ay; d = far end
  local a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
  local h = sqrt(max(0, l1 * l1 - a * a)) * bend
  return ax + dx / d * a + dy / d * h, ay + dy / d * a - dx / d * h, bx, by
end

-- A run of points made smooth. Where it turns sharply it keeps its corner.
local function dense(pts, closed, T, keep)
  if P.base then T = P.mul(P.base, T) end
  local n = #pts // 2
  local X, Y = {}, {}
  for i = 1, n do
    local x, y = pts[i * 2 - 1], pts[i * 2]
    X[i], Y[i] = T[1] * x + T[3] * y + T[5], T[2] * x + T[4] * y + T[6]
  end
  local TX, TY = {}, {}
  for i = 1, n do
    local a, b = i - 1, i + 1
    if closed then a = (a - 1) % n + 1; b = (b - 1) % n + 1 end
    if a >= 1 and b <= n then
      local ux, uy, vx, vy = X[i] - X[a], Y[i] - Y[a], X[b] - X[i], Y[b] - Y[i]
      local lu, lv = sqrt(ux * ux + uy * uy), sqrt(vx * vx + vy * vy)
      if lu > 0.01 and lv > 0.01 and (ux * vx + uy * vy) / (lu * lv) > (keep or 0.2) then
        local wx, wy = ux / lu * lv + vx / lv * lu, uy / lu * lv + vy / lv * lu
        local l = sqrt(wx * wx + wy * wy)
        if l > 0.01 then TX[i], TY[i] = wx / l, wy / l end
      end
    end
  end
  local out = {}
  for i = 1, closed and n or n - 1 do
    local j = i % n + 1
    local dx, dy = X[j] - X[i], Y[j] - Y[i]
    local d = sqrt(dx * dx + dy * dy)
    if d > 0.01 then
      local m1x, m1y, m2x, m2y
      if TX[i] then m1x, m1y = TX[i] * d, TY[i] * d end
      if TX[j] then m2x, m2y = TX[j] * d, TY[j] * d end
      if not m1x and not m2x then
        out[#out + 1] = X[i]; out[#out + 1] = Y[i]
      else
        if not m1x then m1x, m1y = 1.5 * dx - 0.5 * m2x, 1.5 * dy - 0.5 * m2y end
        if not m2x then m2x, m2y = 1.5 * dx - 0.5 * m1x, 1.5 * dy - 0.5 * m1y end
        local steps = max(2, ceil(d / 2.5))
        for k = 0, steps - 1 do
          local t = k / steps
          local t2, t3 = t * t, t * t * t
          local a, b, c, e = 2 * t3 - 3 * t2 + 1, t3 - 2 * t2 + t, 3 * t2 - 2 * t3, t3 - t2
          out[#out + 1] = a * X[i] + b * m1x + c * X[j] + e * m2x
          out[#out + 1] = a * Y[i] + b * m1y + c * Y[j] + e * m2y
        end
      end
    end
  end
  if not closed then out[#out + 1] = X[n]; out[#out + 1] = Y[n] end
  return out
end

-- a filled outline as spans of whole pixels
local function spans(poly)
  local n = #poly // 2
  local y0, y1 = math.huge, -math.huge
  for i = 1, n do local y = poly[i * 2]; if y < y0 then y0 = y end; if y > y1 then y1 = y end end
  y0, y1 = ceil(y0 - 0.5), ceil(y1 - 0.5) - 1
  local cross = {}
  for y = y0, y1 do cross[y] = {} end
  for i = 1, n do
    local j = i % n + 1
    local ax, ay, bx, by = poly[i * 2 - 1], poly[i * 2], poly[j * 2 - 1], poly[j * 2]
    if ay ~= by then
      local dir = 1
      if ay > by then ax, ay, bx, by, dir = bx, by, ax, ay, -1 end
      local k = (bx - ax) / (by - ay)
      for y = ceil(ay - 0.5), ceil(by - 0.5) - 1 do
        local r = cross[y]
        r[#r + 1] = { ax + (y + 0.5 - ay) * k, dir }
      end
    end
  end
  local m = { y0 = y0, y1 = y1 }
  for y = y0, y1 do
    local r = cross[y]
    table.sort(r, function(a, b) return a[1] < b[1] end)
    local row, wind, from = {}, 0, 0
    for i = 1, #r do
      if wind == 0 then from = r[i][1] end
      wind = wind + r[i][2]
      if wind == 0 then
        local a, b = ceil(from - 0.5), ceil(r[i][1] - 0.5) - 1
        if b >= a then
          if #row > 0 and row[#row] >= a - 1 then row[#row] = max(row[#row], b) else row[#row + 1] = a; row[#row + 1] = b end
        end
      end
    end
    m[y] = row
  end
  return m
end

function P:S(pts, keep) return spans(dense(pts, true, self.T, keep)) end          -- smooth
function P:G(pts) return spans(dense(pts, true, self.T, 2)) end                    -- straight edges
function P:O(x, y, rx, ry)                                                        -- an oval
  ry = ry or rx
  local p, n = {}, max(12, floor((rx + ry) * 2))
  for i = 0, n - 1 do
    local a = i / n * 2 * math.pi
    local px, py = P.to(P.base and P.mul(P.base, self.T) or self.T, x + math.cos(a) * rx, y + math.sin(a) * ry)
    p[#p + 1] = px; p[#p + 1] = py
  end
  return spans(p)
end
-- a brush stroke along points: thin at the start, wa wide in the middle, wb at the end
function P:B(pts, w0, wa, wb)
  local d = dense(pts, false, self.T)
  local n = #d // 2
  wa = wa or w0; wb = wb or 0
  local left, right = {}, {}
  for i = 1, n do
    local a, b = max(1, i - 1), min(n, i + 1)
    local dx, dy = d[b * 2 - 1] - d[a * 2 - 1], d[b * 2] - d[a * 2]
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.01 then l = 1 end
    local t = (i - 1) / max(1, n - 1)
    local w = (t < 0.5 and w0 + (wa - w0) * t * 2 or wa + (wb - wa) * (t * 2 - 1)) / 2
    left[#left + 1] = d[i * 2 - 1] - dy / l * w; left[#left + 1] = d[i * 2] + dx / l * w
    right[#right + 1] = d[i * 2 - 1] + dy / l * w; right[#right + 1] = d[i * 2] - dx / l * w
  end
  for i = n, 1, -1 do left[#left + 1] = right[i * 2 - 1]; left[#left + 1] = right[i * 2] end
  return spans(left)
end
-- a line one pixel wide, without doubled corners
function P:N(pts)
  local d = dense(pts, false, self.T)
  local px, list = {}, {}
  local lx, ly
  local function add(x, y)
    if x == lx and y == ly then return end
    list[#list + 1] = { x, y }; lx, ly = x, y
    local n = #list
    if n >= 3 then
      local a, b = list[n - 2], list[n]
      if abs(a[1] - b[1]) == 1 and abs(a[2] - b[2]) == 1 then table.remove(list, n - 1) end
    end
  end
  for i = 1, #d // 2 - 1 do
    local x1, y1, x2, y2 = d[i * 2 - 1], d[i * 2], d[i * 2 + 1], d[i * 2 + 2]
    local s = max(1, ceil(max(abs(x2 - x1), abs(y2 - y1)) * 2))
    for k = 0, s do add(floor(x1 + (x2 - x1) * k / s), floor(y1 + (y2 - y1) * k / s)) end
  end
  local m = { y0 = math.huge, y1 = -math.huge }
  for _, q in ipairs(list) do
    local y = q[2]
    m[y] = m[y] or {}
    local r = m[y]
    r[#r + 1] = q[1]; r[#r + 1] = q[1]
    m.y0 = min(m.y0, y); m.y1 = max(m.y1, y)
  end
  for y = m.y0, m.y1 do m[y] = m[y] or {} end
  return m
end

local function each(self, m, f)
  local w, h = self.w, self.h
  for y = max(0, m.y0), min(h - 1, m.y1) do
    local r = m[y]
    for k = 1, #r, 2 do
      for x = max(0, r[k]), min(w - 1, r[k + 1]) do f(y * w + x + 1, x, y) end
    end
  end
end
P.each = each

-- Paint a part. o: l (step, 4 is the base), line (false: none, or the step of its line), under (behind what is there),
-- on (only over these parts), join (parts it grows out of: no line between them)
function P:fill(m, ramp, o)
  o = o or {}
  local R, L, I, w, h = self.R, self.L, self.I, self.w, self.h
  self.n = self.n + 1
  local id, l = self.n, o.l or 4
  local under, on, join = o.under, o.on, o.join
  local function free(i) return (not under or not I[i]) and (not on or on[I[i] or 0]) end
  if o.line ~= false then
    local ll = o.line or 1
    local lr = o.ink or ramp
    local function put(y, a, b)
      if y < 0 or y >= h then return end
      for x = max(0, a), min(w - 1, b) do
        local i = y * w + x + 1
        if free(i) and not (join and join[I[i] or 0]) then R[i], L[i], I[i] = lr, ll, -id end
      end
    end
    for y = m.y0, m.y1 do
      local r = m[y]
      for k = 1, #r, 2 do
        put(y - 1, r[k], r[k + 1]); put(y + 1, r[k], r[k + 1])
        put(y, r[k] - 1, r[k + 1] + 1)
      end
    end
  end
  local x0, x1 = w, 0
  each(self, m, function(i, x)
    if free(i) or I[i] == -id then
      R[i], L[i], I[i] = ramp, l, id
      if x < x0 then x0 = x end
      if x > x1 then x1 = x end
    end
  end)
  self.box[id] = { x0, max(0, m.y0), x1, min(h - 1, m.y1) }
  self.cur = { [id] = true }
  self.last = id
  return id
end
-- what the shading below touches: the last part, until told otherwise
function P:on(...) self.cur = {}; for _, id in ipairs { ... } do self.cur[id] = true end return self end

function P:shade(m, d)
  local L, I, cur = self.L, self.I, self.cur
  each(self, m, function(i) if cur[I[i]] then L[i] = max(2, min(6, L[i] + d)) end end)
  return self
end
function P:set(m, l)
  local L, I, cur = self.L, self.I, self.cur
  each(self, m, function(i) if cur[I[i]] then L[i] = l end end)
  return self
end
-- what lies within (dx, dy) of the part's own border on that side becomes d steps lighter or darker
function P:side(dx, dy, d)
  local L, I, w, h, cur = self.L, self.I, self.w, self.h, self.cur
  for id in pairs(cur) do
    local b = self.box[id]
    for y = b[2], b[4] do
      for x = b[1], b[3] do
        local i = y * w + x + 1
        if I[i] == id then
          local u, v = x + dx, y + dy
          if u >= 0 and v >= 0 and u < w and v < h and not cur[I[v * w + u + 1]] then L[i] = max(2, min(6, L[i] + d)) end
        end
      end
    end
  end
  return self
end
function P:crease(pts, d, w0, wa, wb)
  return self:shade(w0 and self:B(pts, w0, wa, wb) or self:N(pts), d)
end
-- pixels set by hand; key: a letter is { ramp, step } or a colour; T places the corner, the pixels stay upright
function P:stamp(x, y, rows, key, flip)
  local sx, sy = P.to(P.base and P.mul(P.base, self.T) or self.T, x, y)
  sx, sy = floor(sx + 0.5), floor(sy + 0.5)
  local w = self.w
  for r = 1, #rows do
    local row = rows[r]
    for k = 1, #row do
      local ch = row:sub(k, k)
      local v = key[ch]
      if v then
        local px, py = sx + (flip and #row - k or k - 1), sy + r - 1
        if px >= 0 and py >= 0 and px < w and py < self.h then
          local i = py * w + px + 1
          if type(v) == "number" then
            if self.L[i] then self.L[i] = max(1, min(6, self.L[i] + v)) end
          elseif type(v) == "string" then
            self.R[i], self.L[i], self.I[i] = P.flat(v), 4, 0
          else
            self.R[i], self.L[i], self.I[i] = v[1], v[2], 0
          end
        end
      end
    end
  end
end
-- light along the edge of the whole figure on one side
function P:rim(dx, dy, d, only)
  local L, I, w, h = self.L, self.I, self.w, self.h
  local hit = {}
  for y = 2, h - 3 do
    for x = 2, w - 3 do
      local i = y * w + x + 1
      local id = I[i]
      if id and id > 0 and (not only or only[id]) then
        local a = i + dy * w + dx
        local b = a + dy * w + dx
        if (I[a] or 0) < 0 and not I[b] then hit[#hit + 1] = i end
      end
    end
  end
  for _, i in ipairs(hit) do L[i] = max(2, min(6, L[i] + d)) end
end
-- single pixels that belong to nothing are taken in by what surrounds them
function P:tidy()
  local L, R, I, w, h = self.L, self.R, self.I, self.w, self.h
  for y = 1, h - 2 do
    for x = 1, w - 2 do
      local i = y * w + x + 1
      if I[i] and I[i] > 0 then
        local a, b, c, d = i - 1, i + 1, i - w, i + w
        local l = L[i]
        if R[a] == R[i] and R[b] == R[i] and R[c] == R[i] and R[d] == R[i] and L[a] ~= l and L[b] ~= l and L[c] ~= l and L[d] ~= l
          and L[i - w - 1] ~= l and L[i - w + 1] ~= l and L[i + w - 1] ~= l and L[i + w + 1] ~= l then
          L[i] = L[a]
        end
      end
    end
  end
end
-- into a picture vw by vh (its own size, until told otherwise)
function P:draw(x0, y0, vw, vh)
  vw, vh = vw or self.w, vh or self.h
  local R, L, w = self.R, self.L, self.w
  for y = 0, self.h - 1 do
    local x = 0
    while x < w do
      local i = y * w + x + 1
      local c = R[i] and R[i][L[i]]
      if c then
        local e = x + 1
        while e < w and R[i + e - x] and R[i + e - x][L[i + e - x]] == c do e = e + 1 end
        local a, b = max(0, x0 + x), min(vw, x0 + e)
        if b > a and y0 + y >= 0 and y0 + y < vh then gfx.rect(a, y0 + y, b - a, 1, c) end
        x = e
      else
        x = x + 1
      end
    end
  end
end
return P
