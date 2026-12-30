local root = app.params["root"]
local px = app.pixelColor
local floor, sin, cos, abs = math.floor, math.sin, math.cos, math.abs
local function rgb(v, a) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, a or 255) end
local N = 48
local img, glow
local function dot(x, y, v, lit)
  x, y = floor(x + .5), floor(y + .5)
  if x >= 0 and y >= 0 and x < N and y < N then
    img:drawPixel(x, y, rgb(v))
    glow:drawPixel(x, y, lit and rgb(v) or rgb(0))
  end
end
local function rect(x1, y1, x2, y2, v, lit) for y = y1, y2 do for x = x1, x2 do dot(x, y, v, lit) end end end
local function line(x1, y1, x2, y2, v, w, lit)
  local n = math.max(abs(x2 - x1), abs(y2 - y1), 1)
  for i = 0, n do for k = 0, (w or 1) - 1 do dot(x1 + (x2 - x1) * i / n + k, y1 + (y2 - y1) * i / n, v, lit) end end
end
local function disc(cx, cy, r, f)
  for y = floor(cy - r), floor(cy + r + 1) do for x = floor(cx - r), floor(cx + r + 1) do
    local d = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2)
    if d <= r then local v, lit = f(x - cx, y - cy, d / r) dot(x, y, v, lit) end
  end end
end
local function outline()
  local src = img:clone()
  for y = 0, N - 1 do for x = 0, N - 1 do
    if px.rgbaA(src:getPixel(x, y)) == 0 then
      for _, d in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
        local a, b = x + d[1], y + d[2]
        if a >= 0 and b >= 0 and a < N and b < N then
          local v = src:getPixel(a, b)
          if px.rgbaA(v) > 0 then
            local g = glow:getPixel(a, b)
            if px.rgbaR(g) + px.rgbaG(g) + px.rgbaB(g) > 0 then
              img:drawPixel(x, y, px.rgba(px.rgbaR(v) // 3, px.rgbaG(v) // 3, px.rgbaB(v) // 2, 255))
              glow:drawPixel(x, y, px.rgba(px.rgbaR(v) // 4, px.rgbaG(v) // 4, px.rgbaB(v) // 4, 255))
            else
              img:drawPixel(x, y, px.rgba(px.rgbaR(v) * 28 // 100 + 8, px.rgbaG(v) * 22 // 100 + 6, px.rgbaB(v) * 28 // 100 + 16, 255))
              glow:drawPixel(x, y, rgb(0))
            end
            break
          end
        end
      end
    end
  end end
end

local function mirror(d, y, l, r, lit) dot(24 - d, y, l, lit) dot(24 + d, y, r or l, lit) end
local function gem(x, y, light, main, dark) rect(x - 1, y - 1, x + 1, y + 1, main) dot(x - 1, y - 1, light) dot(x + 1, y + 1, dark) end

local art = {}
art.stick_medieval = function()
  local steel = { 0xf4f8ff, 0xd3dcea, 0x7f8ca8, 0xaab6cc, 0x66728e }
  for y = 7, 29 do for i = 1, 5 do dot(21 + i, y, steel[i]) end end
  rect(23, 5, 25, 6, 0xd3dcea) dot(23, 6, 0xf4f8ff) dot(25, 6, 0x66728e) dot(24, 4, 0xf4f8ff)
  rect(24, 7, 24, 10, 0xc0cadb)
  for _, y in ipairs({ 14, 18, 22 }) do dot(24, y, 0xffe07a) dot(24, y + 1, 0xd59a2e) end
  line(22, 13, 25, 10, 0xffffff) dot(26, 9, 0xd3dcea)
  rect(21, 28, 27, 29, 0xe9b949) rect(23, 27, 25, 27, 0xe9b949) rect(25, 28, 27, 29, 0xa87a2c)
  rect(16, 30, 32, 31, 0xe9b949) rect(17, 30, 30, 30, 0xffe89a) rect(18, 32, 30, 32, 0xa87a2c)
  rect(14, 28, 16, 30, 0xe9b949) rect(32, 28, 34, 30, 0xd59a2e) dot(14, 28, 0xfff3c0) dot(32, 28, 0xffe89a) dot(16, 30, 0xa87a2c) dot(34, 30, 0x8a5a1c)
  gem(24, 31, 0xffc0c8, 0xe0344c, 0x7c1430)
  for y = 33, 38 do for x = 22, 26 do
    local k = (x + y) % 3
    dot(x, y, k == 0 and 0x3a1a1c or x < 24 and 0xa04a38 or x > 25 and 0x54261f or 0x7a3b2c)
  end end
  disc(24, 41, 2.6, function(x, y) return x + y < -1 and 0xffe89a or x + y > 1 and 0xa87a2c or 0xe9b949 end)
  dot(24, 41, 0x6fa8ff)
end
art.stick_inca = function()
  local function half(y) return y < 6 and 3 or y < 8 and 5 or 7 - (y - 8) * .17 end
  for _, y in ipairs({ 9, 14, 19, 24 }) do
    local w = floor(half(y) + .5)
    for k = 0, 2 do
      for j = 0, 3 - k do mirror(w + k, y + j, j == 0 and 0xfff3b0 or 0xffd35a, j == 0 and 0xffd35a or 0xb87c22) end
    end
  end
  for y = 5, 29 do
    local w = floor(half(y) + .5)
    for x = 24 - w, 24 + w do
      local g = sin(x * 2.1 + sin(y * .3) * 1.3)
      local v = g > .5 and 0x8c5136 or g < -.6 and 0x5a2e20 or 0x733f2a
      if x == 24 - w then v = 0xb0704a elseif x == 24 + w then v = 0x3f1e18 end
      dot(x, y, v)
    end
  end
  for i = 0, 7 do local a = i * math.pi / 4 dot(24 + cos(a) * 4.4, 12 + sin(a) * 4.4, 0xffd35a) end
  disc(24, 12, 3.3, function(x, y, d) return (abs(x) == 1 and y == -1) and 0x5a2e20 or (y == 1 and abs(x) <= 1) and 0xa8303c or d > .8 and 0xc98a26 or 0xffe07a end)
  for j, r in ipairs({ "..#..", ".#o#.", "#oxo#", ".#o#.", "..#.." }) do for i = 1, 5 do
    local c = r:sub(i, i)
    if c ~= "." then dot(21 + i, 18 + j, c == "#" and 0xffd35a or c == "o" and 0xc8453a or 0x54c8bc) end
  end end
  rect(21, 26, 27, 26, 0x2f9a90) for x = 21, 27, 2 do dot(x, 26, 0xf3e3c0) end
  rect(20, 29, 28, 31, 0xe9b949) rect(20, 29, 28, 29, 0xfff3b0) rect(20, 31, 28, 31, 0x9a6418) for x = 21, 27, 2 do dot(x, 30, 0x9a6418) end
  local c = { 0xc8453a, 0xf3e3c0, 0x2f9a90, 0xffd35a, 0xc8453a, 0x2f9a90, 0xf3e3c0 }
  for y = 32, 38 do for x = 22, 26 do dot(x, y, (x == 24 and y % 2 == 0) and 0x3f1e18 or c[y - 31]) end end
  line(22, 39, 18, 43, 0xc8453a, 2) line(24, 39, 24, 44, 0xffd35a) line(23, 39, 22, 43, 0xf09a2e) line(26, 39, 29, 43, 0x2f9a90, 2)
  dot(18, 44, 0xff8a6a) dot(24, 45, 0xfff3b0) dot(30, 44, 0x8fe8dc)
end
art.stick_present = function()
  local function limb(x1, y1, x2, y2, w)
    line(x1, y1, x2, y2, 0x7a4d30, w) line(x1, y1, x2, y2, 0xb0834f) line(x1 + w - 1, y1, x2 + w - 1, y2, 0x54331f)
  end
  limb(23, 41, 21, 29, 5) limb(21, 29, 23, 18, 4) limb(23, 18, 22, 7, 3)
  line(26, 22, 31, 16, 0x7a4d30, 2) line(26, 22, 31, 16, 0xa87a4c) line(21, 27, 16, 22, 0x7a4d30, 2) line(24, 12, 28, 8, 0x7a4d30)
  for _, d in ipairs({ { 23, 38 }, { 24, 35 }, { 23, 31 }, { 24, 26 }, { 25, 21 }, { 24, 15 } }) do dot(d[1], d[2], 0x54331f) dot(d[1], d[2] + 1, 0x54331f) end
  disc(24, 32, 1.5, function(x, y) return x == 0 and y == 0 and 0x2e1a14 or 0x98693f end)
  rect(23, 41, 27, 41, 0xd8b07a) dot(25, 41, 0x98693f)
  local function leaf(x, y, w)
    rect(x, y, x + 3 * w, y, 0x6c9a48) for i = 0, 2 do dot(x + (i + 1) * w, y - 1, 0x9abf5e) dot(x + (i + 1) * w, y + 1, 0x4a7a3c) end
    dot(x + 4 * w, y, 0x9abf5e)
  end
  for _, l in ipairs({ { 32, 14, 1 }, { 29, 7, 1 }, { 15, 21, -1 } }) do
    if l[3] > 0 then leaf(l[1], l[2], 1) else
      for i = 0, 3 do dot(l[1] - i, l[2], 0x6c9a48) end
      for i = 1, 3 do dot(l[1] - i, l[2] - 1, 0x9abf5e) dot(l[1] - i, l[2] + 1, 0x4a7a3c) end
      dot(l[1] - 4, l[2], 0x9abf5e)
    end
  end
  leaf(31, 18, 1) dot(22, 6, 0xd8b07a) dot(23, 6, 0xd8b07a)
end
art.stick_future = function()
  for y = 4, 28 do
    local v = { 0x1fa6e8, 0x7df6ff, 0xffffff, 0x7df6ff, 0x1fa6e8 }
    for i = 1, 5 do if y > 5 or (i > 1 and i < 5) then dot(21 + i, y, v[i], true) end end
  end
  dot(24, 3, 0x7df6ff, true)
  for _, y in ipairs({ 10, 17, 23 }) do dot(22, y, 0x7df6ff, true) dot(26, y + 2, 0x7df6ff, true) end
  rect(20, 27, 21, 30, 0xe6ecf5) rect(27, 27, 28, 30, 0x8792a8) dot(20, 26, 0xffffff) dot(28, 26, 0xb9c3d4)
  rect(20, 30, 28, 32, 0xc3ccdc) rect(20, 30, 28, 30, 0xffffff) rect(26, 31, 28, 32, 0x7d879c) rect(22, 31, 24, 31, 0x4df0ff, true)
  for y = 33, 40 do
    local v = y % 2 == 0 and { 0x7d879c, 0x596378, 0x424b60, 0x343b4d, 0x23293a } or { 0x424b60, 0x2b3246, 0x23293a, 0x1c2233, 0x161a28 }
    for i = 1, 5 do dot(21 + i, y, v[i]) end
  end
  rect(23, 34, 24, 35, 0xff4f6d, true) dot(23, 34, 0xffc0c8, true) rect(27, 33, 27, 36, 0xffd35a) rect(26, 38, 26, 39, 0x4df0ff, true)
  rect(21, 41, 27, 42, 0xc3ccdc) rect(21, 41, 23, 41, 0xffffff) rect(26, 41, 27, 42, 0x7d879c) dot(24, 43, 0x4df0ff, true)
end
art.stone_medieval = function()
  for y = 19, 41 do for i = 0, 4 do dot(20 + i, y, ({ 0xb98a55, 0x98693f, 0x7a4d30, 0x6a4028, 0x4a2c1c })[i + 1]) end end
  for y = 31, 38 do for x = 20, 24 do dot(x, y, (x + y) % 3 == 0 and 0x2b1416 or x < 22 and 0xa8443c or 0x7a2c30) end end
  for _, y in ipairs({ 17, 28, 40 }) do rect(19, y, 25, y + 2, 0x8d97aa) rect(19, y, 23, y, 0xe4eaf4) rect(24, y + 1, 25, y + 2, 0x4e566a) dot(22, y + 1, 0xffd35a) end
  for i, p in ipairs({ { 22, 14 }, { 24, 11 }, { 27, 10 } }) do
    disc(p[1], p[2], 1.8, function(x, y, d) if d < .4 then return 0x2b2e3c end return x + y < 0 and 0xe4eaf4 or 0x6d7688 end)
  end
  for i = 0, 7 do
    local a = i * math.pi / 4
    for r = 6, 10 do
      local x, y = 33 + cos(a) * r, 14 + sin(a) * r
      if r < 8 then dot(x - sin(a), y + cos(a), 0x6d7688) end
      dot(x, y, r > 8 and 0xffffff or 0xb9c3d4)
    end
  end
  disc(33, 14, 6.4, function(x, y)
    local l = x + y * 1.2
    if x == -3 and y == -3 then return 0xffffff end
    return l < -6 and 0xc9d3e2 or l < -1 and 0x8d97aa or l < 4 and 0x646c80 or 0x3a4052
  end)
  for _, p in ipairs({ { 33, 14 }, { 30, 16 }, { 36, 12 }, { 34, 18 }, { 32, 10 } }) do dot(p[1], p[2], 0xe4eaf4) dot(p[1] + 1, p[2] + 1, 0x2b2e3c) end
end
art.stone_inca = function()
  local cols = { 0xc8453a, 0xffd35a, 0xf3e3c0, 0x2f9a90 }
  for s = -1, 1, 2 do for i = 0, 60 do
    local t = i / 60
    local x, y = 24 + s * (6 + sin(t * math.pi * .82) * 6.5 - t * 5), 13 + t * 23
    local c = cols[(i // 5) % 4 + 1]
    dot(x, y, c) dot(x + s, y, (i // 3) % 2 == 0 and c or 0x7a2430)
  end end
  disc(24, 9, 5.4, function(x, y)
    local l = x * .7 + y
    if (x == 1 and y == -1) or (x == 2 and y == 0) or (x == -2 and y == 1) then return 0x4a4550 end
    return l < -3 and 0xd6cdd0 or l < 0 and 0xa79ea4 or 0x77707a
  end)
  for y = 12, 16 do
    local w = 9 - math.max(0, y - 13) * 1.5
    for x = floor(24 - w), floor(24 + w + .5) do
      dot(x, y, y == 12 and 0xd89a5c or y == 16 and 0x6a3a28 or ((x + y) % 4 == 0) and 0xffd35a or ((x - y) % 4 == 0) and 0xc8453a or 0xa8693f)
    end
  end
  rect(22, 35, 26, 38, 0x2f9a90) rect(22, 35, 26, 35, 0xffe07a) rect(22, 38, 26, 38, 0xc98a26) dot(24, 36, 0xf3e3c0) dot(23, 37, 0xc8453a) dot(25, 37, 0xc8453a)
  for i, c in ipairs({ 0xc8453a, 0xffd35a, 0xf3e3c0, 0x2f9a90, 0xc8453a }) do line(21 + i, 39, 18 + i * 2, 43 - abs(i - 3) % 2, c) end
end
art.stone_present = function()
  for _, b in ipairs({ { 24, 31, 7.4 }, { 20, 33, 5.6 }, { 29, 33, 5.2 } }) do
    disc(b[1], b[2], b[3], function(x, y)
      local X, Y = b[1] + x - 24, b[2] + y - 31
      local l = X * .55 + Y + sin(X * 1.3) * .8
      return l < -5 and 0xcfc6c8 or l < -2 and 0xaaa1a7 or l < 2 and 0x8a828a or l < 5 and 0x69626c or 0x4c4652
    end)
  end
  line(24, 27, 26, 30, 0x4c4652) line(26, 30, 25, 33, 0x4c4652) line(26, 30, 29, 31, 0x4c4652) dot(27, 31, 0xcfc6c8)
  dot(19, 32, 0x69626c) dot(20, 33, 0x69626c) dot(21, 36, 0x4c4652) dot(30, 35, 0x8a828a)
  for _, m in ipairs({ { 17, 29 }, { 18, 28 }, { 19, 28 }, { 18, 29 }, { 19, 29 }, { 20, 27 }, { 21, 27 }, { 17, 30 }, { 20, 28 }, { 31, 36 }, { 32, 36 }, { 32, 35 } }) do dot(m[1], m[2], (m[1] + m[2]) % 3 == 0 and 0xa8c866 or 0x6c9a48) end
end
art.stone_future = function()
  local function ring(front, tilt, rx, ry, light, dark)
    for i = 0, 140 do
      local a = i / 140 * 2 * math.pi
      local u, v = cos(a) * rx, sin(a) * ry
      if (v > 0) == front then
        local x, y = 24 + u * cos(tilt) - v * sin(tilt), 26 + u * sin(tilt) + v * cos(tilt)
        dot(x, y, u < 0 and light or dark) dot(x, y + 1, dark)
      end
    end
  end
  ring(false, -.35, 15, 4.5, 0x8792a8, 0x596378) ring(false, 1.15, 14, 4, 0xb87c22, 0x8a5a1c)
  disc(24, 26, 8.6, function(x, y, d)
    local s = sin(math.atan(y, x) * 3 + d * 6)
    if d < .3 then return 0xffffff, true elseif d < .48 then return 0xffc8f8, true end
    if d > .9 then return 0x6a28c8, true end
    return s > .45 and 0xff9df0 or s < -.5 and 0x9a35e8 or 0xd84dff, true
  end)
  dot(20, 21, 0xffffff, true) dot(21, 20, 0xffffff, true) dot(20, 22, 0xffc8f8, true)
  ring(true, 1.15, 14, 4, 0xffe07a, 0xb87c22) ring(true, -.35, 15, 4.5, 0xf4f8ff, 0x8792a8)
  gem(10, 31, 0xffffff, 0xc3ccdc, 0x596378) gem(38, 21, 0xffffff, 0xc3ccdc, 0x596378) dot(10, 31, 0x4df0ff, true) dot(38, 21, 0x4df0ff, true)
  for _, p in ipairs({ { 24, 10 }, { 35, 34 }, { 13, 17 } }) do dot(p[1], p[2], 0xff9df0, true) end
end
art.board_medieval = function()
  local function width(y) local t = (y - 9) / 31 return t < .42 and 12 or 12 * math.sqrt(math.max(0, 1 - ((t - .42) / .6) ^ 2)) end
  for y = 9, 40 do
    local w = width(y)
    for x = floor(24 - w + .5), floor(24 + w + .5) do
      local dx, edge = x - 24, math.min(w - abs(x - 24), y - 9, (width(math.min(y + 1, 40)) - abs(x - 24)) + .4)
      local v
      if edge < 1 then v = dx < 0 and 0xf4f8ff or 0x8d97aa
      elseif edge < 2.1 then v = dx < 0 and 0xaab6cc or 0x5a6480
      elseif abs(dx) <= 1 or abs(y - 21) <= 1 then v = (dx == -1 or y == 20) and 0xffe89a or (dx == 1 or y == 22) and 0xb87c22 or 0xf0bd45
      elseif (dx < 0) == (y < 21) then v = (dx + y) % 7 == 0 and 0x4a74cc or dx < 0 and 0x3b60b4 or 0x2c4788
      else v = dx > 0 and 0xd8d2c4 or 0xf4eedd end
      dot(x, y, v)
    end
  end
  local lis = { "..#..", "#.#.#", "#####", "..#..", ".###." }
  for _, q in ipairs({ { 15, 13, 0xffe07a }, { 28, 25, 0xffd35a }, { 28, 13, 0xc8453a }, { 16, 25, 0xc8453a } }) do
    for j, r in ipairs(lis) do for i = 1, 5 do if r:sub(i, i) == "#" then dot(q[1] + i - 1, q[2] + j - 1, q[3]) end end end
  end
  disc(24, 21, 3.6, function(x, y, d) return d > .8 and 0x5a6480 or x + y < -1 and 0xffffff or x + y > 1 and 0x8d97aa or 0xd3dcea end)
  dot(24, 21, 0xe0344c)
  for _, p in ipairs({ { 13, 10 }, { 24, 10 }, { 35, 10 }, { 13, 21 }, { 35, 21 }, { 24, 38 } }) do dot(p[1], p[2], 0xffe07a) end
end
art.board_inca = function()
  local c = { 0xc8453a, 0xffd35a, 0xf3e3c0, 0x2f9a90 }
  for i = -4, 4 do
    local x, top = 24 + i * 2.6, 4 + abs(i) * .8
    local v = c[(i + 4) % 4 + 1]
    line(x, 11, x + i * .4, top, v, 2) dot(x + i * .4, top, 0xffffff) dot(x + i * .4 + 1, top + 1, 0x54261f)
  end
  for y = 11, 35 do
    local w = 11 - (y - 11) * .06
    for x = floor(24 - w + .5), floor(24 + w + .5) do
      local e = math.min(w - abs(x - 24), y - 11, 35 - y)
      local v
      if e < 1 then v = (x < 24 or y == 11) and 0xffe89a or 0xa86e1e
      elseif e < 4 then
        local k = ((x // 3) + (y // 3)) % 4 + 1
        v = (x % 3 == 1 and y % 3 == 1) and c[(k + 1) % 4 + 1] or c[k]
      elseif e < 5 then v = 0x54261f
      else v = x < 24 and 0xa8303c or 0x8a2434 end
      dot(x, y, v)
    end
  end
  for i = 0, 11 do local a = i * math.pi / 6 for r = 5, i % 2 == 0 and 7 or 6 do dot(24 + cos(a) * r, 23 + sin(a) * r, i % 2 == 0 and 0xffd35a or 0xf09a2e) end end
  disc(24, 23, 4.7, function(x, y, d)
    if abs(x) == 2 and y == -1 then return 0x54261f end
    if (y == 2 and abs(x) <= 1) or (x == 0 and y == 0) then return 0xa8303c end
    return d > .84 and 0xb87c22 or x + y < -2 and 0xfff3b0 or 0xffd35a
  end)
  for i = 0, 10 do
    local x = 14 + i * 2
    line(x, 36, x, 40 + (i % 2) * 2, c[i % 4 + 1]) dot(x, 41 + (i % 2) * 2, 0xffe07a)
  end
end
art.board_present = function()
  for y = 7, 41 do for x = 16, 32 do
    local X = x - 16
    local kx, ky = x - 21, (y - 27) * .6
    local g = sin(x * 1.5 + sin(y * .28) * 1.6 + 3 / (1 + kx * kx * .3 + ky * ky * .3))
    local v = g > .65 and 0xc79a62 or g > 0 and 0xa87a4c or g < -.75 and 0x7a5034 or 0x98693f
    if X == 8 then v = 0x4a2c1c elseif X == 9 then v = 0xc79a62 end
    if x == 16 then v = 0xd8b07a elseif x == 32 then v = 0x6a452f end
    local top, low = ({ 1, 0, 0, 1, 0, 2, 1, 0, 3, 3, 2, 2, 3, 2, 2, 4, 5 })[X + 1], ({ 2, 1, 1, 0, 0, 1, 0, 0, 2, 0, 0, 0, 1, 0, 1, 3, 3 })[X + 1]
    if y >= 7 + top and y <= 41 - low then dot(x, y, v) end
  end end
  disc(21, 27, 1.9, function(x, y, d) return d < .5 and 0x2e1a14 or 0x5a3824 end)
  for _, y in ipairs({ 13, 34 }) do
    rect(15, y, 33, y + 3, 0x8a5c3a) rect(15, y, 33, y, 0xc79a62) rect(15, y + 3, 33, y + 3, 0x54331f)
    for _, x in ipairs({ 18, 30 }) do dot(x, y + 1, 0xc9d3e2) dot(x + 1, y + 1, 0x596378) dot(x, y + 2, 0x3e3b46) end
  end
  line(28, 38, 27, 41, 0x54331f) line(29, 10, 28, 12, 0x54331f)
end
art.board_future = function()
  local function hex(x, y, r) x, y = abs(x), abs(y) return math.max(x * .866 + y * .5, y) - r end
  for y = 7, 41 do for x = 7, 41 do
    local d = hex(x - 24, y - 24, 14.5)
    if d <= 0 then
      local row = floor((y - 24) / 6 + .5)
      local hx = ((x - 24 + (row % 2) * 3.5 + 3.5) % 7) - 3.5
      local hy = (y - 24) - row * 6
      local q = abs(hx) > 2.9 or (abs(hy) + abs(hx) * .55 > 3.5)
      local v = d > -1.2 and 0xe6ffff or d > -2.6 and 0x4df0ff or q and 0x46c4f0 or ((x - 24) + (y - 24) < -8) and 0x2f86d0 or 0x1c5aa4
      if d < -3 and (x + y == 38 or x + y == 39 or x + y == 42) then v = 0xa8f4ff end
      dot(x, y, v, true)
    end
  end end
  for i = 0, 5 do
    local a = i * math.pi / 3
    local x, y = floor(24 + cos(a) * 15.5 + .5), floor(24 + sin(a) * 15.5 + .5)
    rect(x - 1, y - 1, x + 1, y + 1, 0x596378) rect(x - 1, y - 1, x, y - 1, 0xe6ecf5) dot(x, y, 0xffd35a, true)
  end
  disc(24, 24, 5.4, function(x, y, d)
    if d < .34 then return 0xffffff, true elseif d < .56 then return 0x4df0ff, true end
    if x == 0 or y == 0 then return 0x23293a end
    return x + y < 0 and 0xe6ecf5 or 0x6d7688
  end)
end

local kinds, eras = { "stick", "stone", "board" }, { "medieval", "inca", "present", "future" }
local spr = Sprite(N * 4, N * 3, ColorMode.RGB)
spr.layers[1].name = "relics"
local sheet, light = Image(N * 4, N * 3, ColorMode.RGB), Image(N * 4, N * 3, ColorMode.RGB)
light:clear(rgb(0))
for r, k in ipairs(kinds) do for c, e in ipairs(eras) do
  img, glow = Image(N, N, ColorMode.RGB), Image(N, N, ColorMode.RGB)
  glow:clear(rgb(0))
  art[k .. "_" .. e]()
  outline()
  sheet:drawImage(img, Point((c - 1) * N, (r - 1) * N))
  light:drawImage(glow, Point((c - 1) * N, (r - 1) * N))
end end
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/relics.aseprite")
spr:saveCopyAs(root .. "/art/relics/relics.png")
light:saveAs(root .. "/art/relics/relics_glow.png")

local W, H = 44, 30
local eye = Sprite(W, H, ColorMode.RGB)
eye.layers[1].name = "eye"
for f, open in ipairs({ .8, 4, 8, 10.5 }) do
  if f > 1 then eye:newEmptyFrame(f) end
  local i = Image(W, H, ColorMode.RGB)
  for y = 0, H - 1 do for x = 0, W - 1 do
    local u, v = (x - 21.5) / 19, y - 15
    local lid = (1 - u * u) * open
    if abs(u) <= 1 and abs(v) <= lid + 1.6 then
      local c = 0xffd35a
      if abs(v) <= lid then
        local d = math.sqrt((x - 21.5) ^ 2 + (v * 1.0) ^ 2)
        c = d < 2.2 and 0x241036 or d < 3.4 and 0xffffff or d < 8 and ((math.atan(v, x - 21.5) * 6 / math.pi) % 1 < .32 and 0xfff0a8 or 0xffa62e) or d < 9.2 and 0x8a4a12 or 0xfff6e0
        if v < -lid + 1.6 then c = 0xb98a5a end
      end
      i:drawPixel(x, y, rgb(c))
    end
  end end
  if open > 5 then
    for _, r in ipairs({ { 5, 5, 3, 2 }, { 21, 1, 21, 0 }, { 38, 5, 40, 2 }, { 13, 2, 12, 0 }, { 30, 2, 31, 0 } }) do
      i:drawPixel(r[1], r[2], rgb(0xffd35a)) i:drawPixel(r[3], r[4], rgb(0xffd35a))
    end
  end
  eye:newCel(eye.layers[1], f, i, Point(0, 0))
end
eye:saveAs(root .. "/art/source/time_eye.aseprite")
app.command.ExportSpriteSheet { ui = false, askOverwrite = false, type = SpriteSheetType.HORIZONTAL, textureFilename = root .. "/art/relics/time_eye.png" }
