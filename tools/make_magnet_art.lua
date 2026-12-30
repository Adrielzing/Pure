local root = app.params["root"]
local px = app.pixelColor
local img
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function dot(x, y, v) if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, rgb(v)) end end
local function rect(x1, y1, x2, y2, v) for y = y1, y2 do for x = x1, x2 do dot(x, y, v) end end end
local function outline(v)
  local src = img:clone()
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    if px.rgbaA(src:getPixel(x, y)) == 0 then
      for _, d in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
        local a, b = x + d[1], y + d[2]
        if a >= 0 and b >= 0 and a < img.width and b < img.height and px.rgbaA(src:getPixel(a, b)) > 0 then img:drawPixel(x, y, rgb(v)) break end
      end
    end
  end end
end
local poles = { { 0xe2453f, 0x9c2434, 0xff8a7a }, { 0x3f7fe8, 0x2348a0, 0x8ec4ff } }
local function horseshoe(cx, cy, r, w, c)
  for y = 0, 31 do for x = 0, 31 do
    local d = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2)
    if y >= cy and d <= r and d > r - w then dot(x, y, (x - cx) + (y - cy) > r * .5 and c[2] or c[1]) end
  end end
  for _, s in ipairs({ -1, 1 }) do
    local a, b = cx + s * r, cx + s * (r - w + 1)
    local x1, x2 = math.ceil(math.min(a, b)), math.floor(math.max(a, b))
    rect(x1, cy - r, x2, cy, c[1])
    rect(x1, cy - r - 2, x2, cy - r + 1, 0xe6ecf5) rect(x2, cy - r - 2, x2, cy - r + 1, 0x97a2b8)
  end
end
local function glove(c)
  rect(10, 23, 21, 27, 0xaab4c6) rect(10, 23, 21, 23, 0xe6ecf5) rect(10, 27, 21, 27, 0x66718a) rect(18, 24, 21, 27, 0x7c879e)
  rect(9, 12, 22, 22, c[1]) rect(20, 12, 22, 22, c[2]) rect(9, 12, 10, 20, c[3])
  for i = 0, 3 do rect(9 + i * 4 - (i > 1 and 1 or 0), 5 + (i % 3 == 0 and 2 or 0), 11 + i * 4 - (i > 1 and 1 or 0), 12, i == 3 and c[2] or c[1]) rect(9 + i * 4 - (i > 1 and 1 or 0), 5 + (i % 3 == 0 and 2 or 0), 11 + i * 4 - (i > 1 and 1 or 0), 6 + (i % 3 == 0 and 2 or 0), 0xe6ecf5) end
  rect(23, 14, 25, 19, c[2]) rect(23, 13, 25, 14, 0xe6ecf5)
  rect(13, 14, 14, 19, 0xf4f8ff) rect(17, 14, 18, 19, 0xf4f8ff) rect(13, 18, 18, 19, 0xf4f8ff)
end
local cells = {
  function() glove(poles[1]) outline(0x2a1626) end, function() glove(poles[2]) outline(0x1c1640) end,
  function() horseshoe(15.5, 16, 10, 5, poles[1]) outline(0x2a1626) end, function() horseshoe(15.5, 16, 10, 5, poles[2]) outline(0x1c1640) end,
}
local sheet = Image(128, 32, ColorMode.RGB)
for i, f in ipairs(cells) do img = Image(32, 32, ColorMode.RGB) f() sheet:drawImage(img, Point((i - 1) * 32, 0)) end
local spr = Sprite(128, 32, ColorMode.RGB)
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/magnet.aseprite")
spr:saveCopyAs(root .. "/art/magnet/magnet.png")

local decks = { { 0x3f62b0, 0x2c4788, 0xffd35a }, { 0xd59a2e, 0x9a6420, 0xc8453a }, { 0xb5854f, 0x7a5034, 0xd8b07a }, { 0x35b9e6, 0x1c5fa8, 0xeaffff } }
local skate = Image(128, 32, ColorMode.RGB)
for i, d in ipairs(decks) do
  img = Image(32, 16, ColorMode.RGB)
  rect(4, 6, 27, 8, d[1]) rect(4, 6, 27, 6, d[3]) rect(4, 9, 27, 9, d[2])
  rect(2, 4, 4, 6, d[1]) rect(27, 4, 29, 6, d[1]) dot(1, 3, d[3]) dot(2, 3, d[3]) dot(29, 3, d[3]) dot(30, 3, d[3])
  for _, x in ipairs({ 7, 21 }) do rect(x, 10, x + 3, 12, 0xaab4c6) rect(x, 10, x + 3, 10, 0xe6ecf5) rect(x, 12, x + 3, 12, 0x66718a) end
  outline(0x1c1430)
  skate:drawImage(img, Point((i - 1) * 32, 0))
  img = Image(32, 16, ColorMode.RGB)
  rect(9, 2, 22, 9, d[1]) rect(9, 2, 22, 2, d[3]) rect(9, 8, 22, 9, d[2]) rect(15, 3, 16, 7, d[3])
  rect(10, 10, 12, 12, 0xaab4c6) rect(19, 10, 21, 12, 0xaab4c6) rect(10, 12, 12, 12, 0x66718a) rect(19, 12, 21, 12, 0x66718a)
  outline(0x1c1430)
  skate:drawImage(img, Point((i - 1) * 32, 16))
end
local s2 = Sprite(128, 32, ColorMode.RGB)
s2:newCel(s2.layers[1], 1, skate, Point(0, 0))
s2:saveAs(root .. "/art/source/skate.aseprite")
s2:saveCopyAs(root .. "/art/magnet/skate.png")

img = Image(48, 48, ColorMode.RGB)
for y = 0, 47 do for x = 0, 47 do
  local u, v = (x + 12) % 24, (y + 12) % 24
  local n = math.sin(x * 12.9 + y * 78.2) * 43758.5
  local c = (n - math.floor(n)) > .86 and 0x7d889e or 0x8792a8
  if u == 0 or v == 0 or u == 23 or v == 23 then c = 0x3e4658 elseif u <= 2 or v <= 2 then c = 0xb9c3d4 elseif u >= 21 or v >= 21 then c = 0x5f6a80 end
  if math.abs(u - v) <= 1 and u > 5 and u < 18 then c = 0x9ca7bc end
  for _, p in ipairs({ { 4, 4 }, { 18, 4 }, { 4, 18 }, { 18, 18 } }) do
    if u >= p[1] and u <= p[1] + 1 and v >= p[2] and v <= p[2] + 1 then c = (u == p[1] and v == p[2]) and 0xeef3fa or 0x4a5367 end
  end
  dot(x, y, c)
end end
local s3 = Sprite(48, 48, ColorMode.RGB)
s3:newCel(s3.layers[1], 1, img, Point(0, 0))
s3:saveAs(root .. "/art/source/iron_plate.aseprite")
s3:saveCopyAs(root .. "/art/tiles/iron_plate.png")
