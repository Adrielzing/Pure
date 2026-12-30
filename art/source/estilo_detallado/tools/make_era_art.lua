-- Era postcards (56x44): one framed landscape per era, laid out horizontally.
local root = app.params["root"]
local px = app.pixelColor
local floor, sin, cos, abs, max, min = math.floor, math.sin, math.cos, math.abs, math.max, math.min
local W, H = 56, 44
local img
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function dot(x, y, v)
  x, y = floor(x + .5), floor(y + .5)
  if x >= 0 and y >= 0 and x < W and y < H then img:drawPixel(x, y, rgb(v)) end
end
local function rect(x1, y1, x2, y2, v) for y = y1, y2 do for x = x1, x2 do dot(x, y, v) end end end
local function disc(cx, cy, r, f)
  for y = floor(cy - r), floor(cy + r + 1) do for x = floor(cx - r), floor(cx + r + 1) do
    local d = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2) / r
    if d <= 1 then local v = type(f) == "function" and f(x - cx, y - cy, d) or f if v then dot(x, y, v) end end
  end end
end
local bayer = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }
local function sky(colors, bottom)
  for y = 0, H - 1 do for x = 0, W - 1 do
    local t = min(y / bottom, 1) * (#colors - 1)
    local i = min(floor(t), #colors - 2)
    if t - i > (bayer[y % 4 + 1][x % 4 + 1] + .5) / 16 then i = i + 1 end
    dot(x, y, colors[i + 1])
  end end
end
local function ridge(f, light, dark)
  for x = 0, W - 1 do local top = floor(f(x)) for y = top, H - 1 do dot(x, y, y == top and light or dark) end end
end

local function medieval()
  sky({ 0x24305e, 0x3f5a9c, 0x7f8fc8, 0xe8a88a, 0xffd9a0 }, 32)
  disc(43, 11, 5, function(x, y, d) return x + y < -3 and 0xffffff or d > .8 and 0xffe9b8 or 0xfff6d8 end)
  for _, s in ipairs({ { 8, 6 }, { 15, 10 }, { 33, 5 }, { 50, 7 }, { 5, 14 } }) do dot(s[1], s[2], 0xf4f8ff) end
  ridge(function(x) return 25 - abs((x + 4) % 22 - 11) * .7 end, 0x8f8fc0, 0x6a70a8)
  ridge(function(x) return 31 + sin(x * .22) * 2 end, 0x4f7a5a, 0x35604c)
  local function tower(x1, x2, top, bottom, roof)
    for y = top, bottom do for x = x1, x2 do
      local t = (x - x1) / (x2 - x1)
      local v = t < .25 and 0xe0d8d0 or t < .7 and 0xb4aab4 or 0x7e7690
      if (y - top) % 4 == 3 and (x + (y // 4) * 2) % 5 ~= 0 and t < .8 then v = 0x9a90a2 end
      dot(x, y, v)
    end end
    if roof then
      local c, h = (x1 + x2) / 2, floor((x2 - x1) * 1.1) + 2
      for i = 0, h do local w = i / h * ((x2 - x1) / 2 + 1.4)
        for x = floor(c - w + .5), floor(c + w + .5) do dot(x, top - h - 1 + i, x < c - w * .2 and 0xe06a50 or x > c + w * .5 and 0x7c2434 or 0xb8403c) end end
      return c, top - h - 1
    end
    for x = x1, x2 do if (x - x1) % 3 ~= 2 then rect(x, top - 2, x, top - 1, x < (x1 + x2) / 2 and 0xe0d8d0 or 0x9a90a2) end end
  end
  local function flag(x, y, v) rect(x, y - 5, x, y, 0x3a2c44) rect(x + 1, y - 5, x + 4, y - 4, v) rect(x + 1, y - 3, x + 2, y - 3, v) end
  tower(14, 38, 26, 37)
  local a, b = tower(10, 16, 20, 38, true) flag(a, b, 0xffd35a)
  a, b = tower(36, 42, 20, 38, true) flag(a, b, 0xffd35a)
  a, b = tower(21, 31, 16, 37, true) flag(a, b, 0x6fa8ff)
  for _, w in ipairs({ { 13, 24 }, { 39, 24 }, { 24, 20 }, { 28, 20 }, { 18, 30 }, { 34, 30 } }) do rect(w[1], w[2], w[1], w[2] + 2, 0xffd35a) dot(w[1], w[2], 0xfff3b0) end
  rect(23, 30, 29, 38, 0x4a3038) rect(24, 29, 28, 29, 0x4a3038) for x = 24, 28, 2 do rect(x, 30, x, 38, 0x8a5c3a) end rect(23, 34, 29, 34, 0x2b1a24)
  ridge(function(x) return 38 + sin(x * .3 + 1) end, 0x7fae5a, 0x3f7048)
  for y = 38, H - 1 do local w = (y - 36) * .8 + 2 for x = floor(26 - w), floor(26 + w) do dot(x, y, (x + y) % 4 == 0 and 0xa88258 or 0xd0a870) end end
  for _, t in ipairs({ 6, 47, 51 }) do for i = 0, 7 do rect(t - i // 3, 32 + i, t + i // 3, 32 + i, i % 3 == 2 and 0x1f4238 or 0x2f5c44) end end
end

local function inca()
  sky({ 0xc8453a, 0xf07a3c, 0xffb347, 0xffe08a }, 26)
  for i = 0, 15 do local a = i * math.pi / 8 for r = 10, i % 2 == 0 and 15 or 13 do dot(28 + cos(a) * r, 13 + sin(a) * r, 0xfff0a8) end end
  disc(28, 13, 8, function(x, y, d) return d > .86 and 0xffc93c or x + y < -5 and 0xffffff or 0xfff3b0 end)
  local function peak(c, top, s, light, mid, dark)
    for x = 0, W - 1 do local t = floor(top + abs(x - c) * s + sin(x * 1.1) * .9)
      for y = max(t, 0), H - 1 do dot(x, y, y < top + 4 and 0xfff6e0 or x < c - (y - top) * .2 and light or (x + y) % 5 == 0 and mid or dark) end end
  end
  peak(8, 11, 1.1, 0xa86a68, 0x8a5060, 0x74405a) peak(49, 9, 1.2, 0xa86a68, 0x8a5060, 0x74405a)
  ridge(function(x) return 31 + sin(x * .25 + 2) * 1.5 end, 0x7fae4a, 0x3f7a48)
  local widths = { 7, 11, 15, 19, 23 }
  for i, w in ipairs(widths) do
    local y = 15 + i * 4
    for yy = y, y + 3 do for x = 28 - w, 28 + w do
      local v = x < 28 - w * .4 and 0xf0c890 or x > 28 + w * .5 and 0x9a6448 or 0xd09a64
      if yy == y then v = x > 28 + w * .5 and 0xc98a50 or 0xffe8b0
      elseif yy == y + 3 or (x + i * 2 + (yy % 2) * 2) % 5 == 0 then v = x > 28 + w * .5 and 0x7c4a3c or 0xa87048 end
      dot(x, yy, v)
    end end
  end
  rect(23, 13, 33, 18, 0xd09a64) rect(23, 13, 25, 18, 0xf0c890) rect(31, 13, 33, 18, 0x9a6448)
  rect(21, 11, 35, 12, 0xffd35a) rect(21, 12, 35, 12, 0xb87c22) rect(26, 14, 30, 18, 0x3f1e28) rect(27, 13, 29, 13, 0x3f1e28) rect(27, 16, 29, 18, 0xff9a3c)
  for y = 19, 38 do rect(25, y, 31, y, y % 2 == 0 and 0xffe8b0 or 0x8a5442) dot(24, y, 0xc8453a) dot(32, y, 0xc8453a) end
  ridge(function(x) return x > 21 and x < 35 and 44 or 39 + sin(x * .5) end, 0xa8c84a, 0x4a8a48)
  for _, p in ipairs({ { 5, 38 }, { 45, 38 } }) do
    local x, y = p[1], p[2]
    rect(x, y - 3, x + 5, y - 1, 0xf6ead6) rect(x + 5, y - 7, x + 5, y - 3, 0xf6ead6) rect(x + 5, y - 7, x + 7, y - 6, 0xf6ead6) dot(x + 5, y - 8, 0xd8c0a0)
    rect(x + 1, y - 3, x + 3, y - 2, 0xc8453a) dot(x + 2, y - 3, 0x2f9a90) rect(x, y, x, y + 1, 0xd8c0a0) rect(x + 5, y, x + 5, y + 1, 0xd8c0a0)
  end
end

local function future()
  sky({ 0x140c34, 0x2a1660, 0x5a2494, 0xc03ca8, 0xff8ac0 }, 33)
  for i = 0, 22 do dot((i * 17 + 5) % W, (i * 7 + 3) % 18, i % 4 == 0 and 0xffffff or 0x9a86e0) end
  disc(41, 12, 7, function(x, y, d) return y % 3 == 0 and 0xff8ae0 or x + y < -4 and 0xffd0f4 or x + y > 5 and 0x7a2fb0 or 0xd060d0 end)
  for i = -12, 12 do local y = 12 - i * .28 if i < -5 or i > 5 or i % 1 == 0 and abs(i) <= 6 then dot(41 + i, y + 1, 0x8ff6ff) end end
  local function block(x1, x2, top, body, side, lit)
    for y = top, H - 1 do for x = x1, x2 do
      local v = x > x1 + (x2 - x1) * .65 and side or body
      if (x - x1) % 2 == 1 and (y - top) % 3 == 2 and (x * 7 + y * 5) % 11 < 6 then v = lit end
      dot(x, y, v)
    end end
    rect(x1, top, x2, top, lit)
  end
  for i, b in ipairs({ { 2, 7, 24 }, { 9, 13, 20 }, { 15, 19, 25 }, { 33, 38, 22 }, { 40, 44, 26 }, { 46, 53, 21 } }) do block(b[1], b[2], b[3], 0x4a2484, 0x361a68, 0x9a4cd0) end
  block(4, 11, 29, 0x22184e, 0x170f3a, 0x5ff2f4) block(43, 50, 28, 0x22184e, 0x170f3a, 0xff9df0) block(13, 18, 31, 0x2a1c5c, 0x1b1244, 0xffd35a) block(37, 42, 32, 0x2a1c5c, 0x1b1244, 0x5ff2f4)
  for y = 9, H - 1 do
    local w = y < 14 and 0 or 2 + max(0, (y - 22) * .12) + (y > 34 and (y - 34) * .5 or 0)
    for x = floor(27 - w + .5), floor(27 + w + .5) do dot(x, y, x < 27 and 0xb8d8f4 or x == 27 and 0x5ff2f4 or 0x4a5a94) end
  end
  for y = 19, 23 do local w = ({ 5, 8, 9, 8, 4 })[y - 18] rect(27 - w, y, 27 + w, y, y == 19 and 0xf4f8ff or y == 21 and 0x5ff2f4 or y > 21 and 0x4a5a94 or 0xb8d8f4) end
  for x = 20, 34, 3 do dot(x, 21, 0xffffff) end dot(27, 8, 0xff4f6d)
  for _, c in ipairs({ { 12, 13, 1 }, { 44, 24, -1 }, { 17, 27, 1 } }) do
    rect(c[1], c[2], c[1] + 4, c[2], 0xe6ecf5) rect(c[1] + 1, c[2] - 1, c[1] + 3, c[2] - 1, 0x5ff2f4) rect(c[1] + 1, c[2] + 1, c[1] + 3, c[2] + 1, 0x596378)
    for i = 1, 4 do dot(c[3] > 0 and c[1] - i or c[1] + 4 + i, c[2], i < 3 and 0xff9df0 or 0xa040c0) end
  end
  rect(0, 40, W - 1, H - 1, 0x120a2c) rect(0, 40, W - 1, 40, 0x5ff2f4)
  for i = -7, 7 do for y = 41, H - 1 do dot(28 + i * (3 + (y - 40) * 1.3), y, 0x8a3cc8) end end
end

-- Frames: worked stone, stepped gold and neon plate.
local function border(f)
  for y = 0, H - 1 do for x = 0, W - 1 do
    local e = min(x, y, W - 1 - x, H - 1 - y)
    if e < 3 then dot(x, y, f(x, y, e, x == e or y == e)) end
  end end
end
local function corners(f) for _, x in ipairs({ 2, W - 3 }) do for _, y in ipairs({ 2, H - 3 }) do f(x, y) end end end
local frames = {
  function()
    border(function(x, y, e, lit)
      if e == 2 then return 0x2a2c40 end
      if ((y < 3 or y > H - 4) and (x + e * 4) % 8 or (y + e * 4) % 8) == 0 then return 0x5a6480 end
      return e == 0 and (lit and 0xe4eaf4 or 0x8d97aa) or lit and 0xaab6cc or 0x6d7688
    end)
    corners(function(x, y) rect(x - 2, y - 2, x + 2, y + 2, 0x3b60b4) rect(x - 2, y - 2, x + 2, y - 2, 0x8fb4ff) rect(x - 1, y, x + 1, y, 0xffe07a) rect(x, y - 1, x, y + 1, 0xffe07a) end)
  end,
  function()
    border(function(x, y, e, lit)
      if e == 2 then return 0x54261f end
      local k = ((y < 3 or y > H - 4) and x or y) % 6
      if e == 1 and k < 3 then return k == 1 and 0x2f9a90 or 0xc8453a end
      return lit and 0xffe07a or 0xc98a26
    end)
    corners(function(x, y) rect(x - 2, y - 2, x + 2, y + 2, 0xffd35a) for _, a in ipairs({ -2, 2 }) do for _, b in ipairs({ -2, 2 }) do dot(x + a, y + b, 0x8a5a1c) end end dot(x, y, 0xc8453a) rect(x - 1, y - 1, x + 1, y - 1, 0xfff3b0) end)
  end,
  function()
    border(function(x, y, e)
      if e == 1 then return ((x + y) % 14 < 2) and 0xffffff or 0x4df0ff end
      return e == 0 and 0x3a4668 or 0x1a1440
    end)
    corners(function(x, y) rect(x - 2, y - 2, x + 2, y + 2, 0x596378) rect(x - 2, y - 2, x + 2, y - 2, 0xe6ecf5) rect(x - 1, y - 1, x + 1, y + 1, 0xd84dff) dot(x, y, 0xffffff) end)
  end,
}

local sheet = Image(W * 3, H, ColorMode.RGB)
for i, paint in ipairs({ medieval, inca, future }) do
  img = Image(W, H, ColorMode.RGB)
  paint()
  frames[i]()
  sheet:drawImage(img, Point((i - 1) * W, 0))
end
local spr = Sprite(W * 3, H, ColorMode.RGB)
spr.layers[1].name = "eras"
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/eras.aseprite")
spr:saveCopyAs(root .. "/art/relics/eras.png")
