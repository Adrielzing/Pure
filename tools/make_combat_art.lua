local root = app.params["root"]
local px = app.pixelColor
local floor, sin, cos, abs = math.floor, math.sin, math.cos, math.abs
local N = 32
local img
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function dot(x, y, v)
  x, y = floor(x + .5), floor(y + .5)
  if x >= 0 and y >= 0 and x < N and y < N then img:drawPixel(x, y, rgb(v)) end
end
local function rect(x1, y1, x2, y2, v) for y = y1, y2 do for x = x1, x2 do dot(x, y, v) end end end
local function oval(cx, cy, rx, ry, f)
  for y = 0, N - 1 do for x = 0, N - 1 do
    local u, v = (x - cx) / rx, (y - cy) / ry
    if u * u + v * v <= 1 then local c = type(f) == "function" and f(u, v) or f if c then dot(x, y, c) end end
  end end
end
local function outline(v)
  local src = img:clone()
  for y = 0, N - 1 do for x = 0, N - 1 do
    if px.rgbaA(src:getPixel(x, y)) == 0 then
      for _, d in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
        local a, b = x + d[1], y + d[2]
        if a >= 0 and b >= 0 and a < N and b < N and px.rgbaA(src:getPixel(a, b)) > 0 then img:drawPixel(x, y, rgb(v)) break end
      end
    end
  end end
end
local function slime(w, h, face)
  oval(16, 29 - h, w, h, function(u, v)
    if v > .72 then return 0x3f3a8c end
    if u * .7 + v < -.75 then return 0xc9b8ff end
    if u * .7 + v < -.25 then return 0x9a83ee end
    return u * .5 + v > .55 and 0x5547b0 or 0x7763d4
  end)
  local y = floor(29 - h * .95)
  dot(16 - w * .5, 29 - h * 1.55, 0xffffff) dot(17 - w * .5, 29 - h * 1.55, 0xffffff)
  if face == "hurt" then
    for _, x in ipairs({ 11, 19 }) do dot(x, y, 0x1c1430) dot(x + 2, y, 0x1c1430) dot(x + 1, y + 1, 0x1c1430) dot(x, y + 2, 0x1c1430) dot(x + 2, y + 2, 0x1c1430) end
  else
    rect(11, y, 13, y + 3, 0xffffff) rect(19, y, 21, y + 3, 0xffffff) rect(12, y + 1, 13, y + 3, 0x1c1430) rect(19, y + 1, 20, y + 3, 0x1c1430)
    rect(10, y - 2, 12, y - 2, 0x3f3a8c) rect(20, y - 2, 22, y - 2, 0x3f3a8c)
    rect(15, y + 5, 17, y + 5, 0x1c1430)
  end
  outline(0x231a45)
end
local function plant(lean, mouth)
  oval(8, 28, 6, 2.4, 0x3d7a42) oval(24, 28, 6, 2.4, 0x2f6238) oval(16, 29, 7, 2, 0x4f9a4c)
  for y = 17, 28 do rect(15 + floor(lean * (28 - y) / 11 + .5), y, 17 + floor(lean * (28 - y) / 11 + .5), y, 0x4f9a4c) dot(17 + floor(lean * (28 - y) / 11 + .5), y, 0x2f6238) end
  local cx = 16 + lean
  for i = 0, 6 do local a = math.pi + i * math.pi / 6 oval(cx + cos(a) * 8, 12 + sin(a) * 7, 3, 3, i % 2 == 0 and 0xffc93c or 0xf09a2e) end
  oval(cx, 12, 8, 7, function(u, v) return u + v < -.7 and 0xff9a8a or u + v > .7 and 0xa8303c or 0xd84a4a end)
  dot(cx - 5, 9, 0xffe3d0) dot(cx + 4, 7, 0xffe3d0) dot(cx + 5, 12, 0xffe3d0)
  rect(cx - 4, 9, cx - 3, 11, 0x1c1430) rect(cx + 3, 9, cx + 4, 11, 0x1c1430)
  if mouth == 0 then rect(cx - 2, 15, cx + 2, 15, 0x4a1424)
  elseif mouth == 1 then oval(cx, 15, 2, 1.6, 0x4a1424)
  else oval(cx, 14.5, 3.6, 3.4, 0x4a1424) rect(cx - 2, 12, cx + 2, 12, 0xfff3e0) end
  outline(0x2a1626)
end
local function heart(fill)
  local rows = { ".xx...xx.", "xxxx.xxxx", "xxxxxxxxx", "xxxxxxxxx", "xxxxxxxxx", ".xxxxxxx.", "..xxxxx..", "...xxx...", "....x...." }
  for j, r in ipairs(rows) do for i = 1, 9 do if r:sub(i, i) == "x" then
    local on = i <= fill
    local c = on and ((j <= 3 and i <= 3) and 0xff9a9a or (i + j > 12) and 0xb02838 or 0xe8404a) or 0x43314e
    rect(6 + i * 2, 5 + j * 2, 7 + i * 2, 6 + j * 2, c)
  end end end
  outline(0x1c1430)
end
local cells = {
  { function() slime(9.5, 8.5) end, function() slime(11, 7) end, function() slime(8, 10.5) end, function() slime(11, 6.5, "hurt") end },
  { function() plant(0, 0) end, function() plant(1, 0) end, function() plant(-2, 1) end, function() plant(1, 2) end },
  {
    function() oval(16, 16, 4.5, 4.5, function(u, v) return u + v < -.5 and 0xc9e07a or u + v > .5 and 0x4a6e2c or 0x86a846 end) outline(0x23301a) end,
    function() oval(16, 16, 4, 3.6, function(u, v) return u + v < -.5 and 0xd6cdd0 or u + v > .5 and 0x5c5660 or 0x978e94 end) outline(0xffd35a) end,
    function()
      for y = 2, 29 do for x = 0, 31 do
        local a, b = math.sqrt((x - 10) ^ 2 + (y - 16) ^ 2), math.sqrt((x - 4) ^ 2 + (y - 16) ^ 2)
        if a <= 13 and b > 14.5 then dot(x, y, a > 11.6 and 0xf2ffff or b > 17 and 0x9ff8ff or 0x4df0ff) end
      end end
    end,
    function() oval(16, 16, 8, 8, function(u, v) local d = math.sqrt(u * u + v * v) return d < .4 and 0xffffff or d < .7 and 0xff9df0 or 0xd84dff end) outline(0x7a2fd0) end,
  },
  { function() heart(9) end, function() heart(5) end, function() heart(0) end, function()
    for i = 0, 2 do local x, y = 7 + i * 9, i == 1 and 14 or 17
      rect(x - 2, y, x + 2, y, 0xffd35a) rect(x, y - 2, x, y + 2, 0xffd35a) dot(x, y, 0xffffff) end
    outline(0x8a4a12)
  end },
}
local sheet = Image(N * 4, N * 4, ColorMode.RGB)
for r, row in ipairs(cells) do for c, f in ipairs(row) do
  img = Image(N, N, ColorMode.RGB)
  f()
  sheet:drawImage(img, Point((c - 1) * N, (r - 1) * N))
end end
local spr = Sprite(N * 4, N * 4, ColorMode.RGB)
spr.layers[1].name = "combat"
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/combat.aseprite")
spr:saveCopyAs(root .. "/art/combat/combat.png")
