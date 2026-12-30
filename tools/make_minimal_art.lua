-- Flat weapons, abilities and frames: few colors, one shadow tone, thin outline.
local root = app.params["root"]
local px = app.pixelColor
local floor, abs, sqrt = math.floor, math.abs, math.sqrt
local img, glow
local INK = 0x1c1430
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function new(w, h) img, glow = Image(w, h, ColorMode.RGB), Image(w, h, ColorMode.RGB) end
local function dot(x, y, v, lit)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then
    img:drawPixel(x, y, rgb(v)) glow:drawPixel(x, y, rgb(lit and v or 0))
  end
end
local function rect(x1, y1, x2, y2, v, lit) for y = y1, y2 do for x = x1, x2 do dot(x, y, v, lit) end end end
local function shape(test, v, lit) for y = 0, img.height - 1 do for x = 0, img.width - 1 do if test(x, y) then dot(x, y, v, lit) end end end end
local function disc(cx, cy, r, v, lit) shape(function(x, y) return (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r - .5 end, v, lit) end
local function ring(cx, cy, rx, ry, w, v, lit, keep)
  shape(function(x, y)
    local o = ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2
    local i = ((x - cx) / (rx - w)) ^ 2 + ((y - cy) / (ry - w)) ^ 2
    return o <= .985 and i > 1 and (not keep or keep(x, y))
  end, v, lit)
end
local function outline()
  local src = img:clone()
  local function solid(x, y) return x >= 0 and y >= 0 and x < img.width and y < img.height and px.rgbaA(src:getPixel(x, y)) > 0 end
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    if not solid(x, y) and (solid(x - 1, y) or solid(x + 1, y) or solid(x, y - 1) or solid(x, y + 1)) then dot(x, y, INK) end
  end end
end

local STEEL, STEEL2, GOLD, GOLD2 = 0xe6ecf5, 0xa9b5cc, 0xffc94d, 0xd8942f
local WOOD, WOOD2, RED, BLUE = 0xb07a4a, 0x7d5234, 0xd0483e, 0x4a72cc
local CYAN, WHITE = 0x4df0ff, 0xf4feff

local function sword()
  for k = 0, 2 do rect(24 - k, 3 + k, 24 + k, 3 + k, STEEL) end
  rect(22, 6, 26, 29, STEEL) rect(25, 5, 26, 29, STEEL2)
  rect(17, 30, 31, 32, GOLD) rect(23, 33, 25, 39, WOOD2) rect(22, 40, 26, 42, GOLD)
end
local function macana()
  shape(function(x, y) return y >= 5 and y <= 30 and abs(x - 24) <= 6 - (y - 5) * .13 end, WOOD)
  shape(function(x, y) return y >= 5 and y <= 30 and x > 25 and abs(x - 24) <= 6 - (y - 5) * .13 end, WOOD2)
  for _, y in ipairs({ 8, 15, 22 }) do local w = floor(6 - (y - 5) * .13) rect(24 - w - 2, y, 24 - w, y + 2, GOLD) rect(24 + w, y, 24 + w + 2, y + 2, GOLD) end
  rect(23, 31, 25, 42, RED) rect(22, 30, 26, 31, GOLD)
end
local function stick()
  rect(23, 5, 26, 42, WOOD) rect(25, 5, 26, 42, WOOD2)
  for k = 0, 5 do rect(27 + k, 17 - k, 28 + k, 18 - k, WOOD2) end
  disc(34, 10, 2, 0x7fb04a)
end
local function laser()
  rect(22, 4, 26, 30, CYAN, true) rect(23, 3, 25, 3, CYAN, true) rect(24, 5, 24, 30, WHITE, true)
  rect(21, 31, 27, 33, STEEL) rect(22, 34, 26, 42, 0x5a6480) rect(24, 36, 24, 37, CYAN, true)
end
local function flail()
  rect(18, 18, 21, 42, WOOD) rect(20, 18, 21, 42, WOOD2) rect(17, 16, 22, 19, STEEL2)
  for _, p in ipairs({ { 20, 13 }, { 23, 11 } }) do rect(p[1], p[2], p[1] + 1, p[2] + 1, STEEL) end
  rect(31, 2, 32, 23, STEEL) rect(21, 12, 42, 13, STEEL)
  disc(31.5, 12.5, 7.5, STEEL2) disc(30, 11, 4, STEEL)
end
local function sling()
  ring(24, 21, 9, 13, 2, GOLD) rect(22, 33, 26, 41, RED) rect(22, 33, 26, 34, GOLD)
  disc(24, 7, 5, 0x9a94a4) disc(23, 6, 2, 0xc9c4d0) rect(17, 10, 31, 12, RED)
end
local function stone()
  shape(function(x, y) return y <= 38 and ((x - 24) / 10.5) ^ 2 + ((y - 33) / 9) ^ 2 <= .985 end, 0x77718a)
  shape(function(x, y) return y <= 36 and ((x - 22.5) / 8) ^ 2 + ((y - 31) / 6.5) ^ 2 <= 1 end, 0xa39db0)
end
local function orb()
  ring(24, 24, 16, 5, 2, STEEL2)
  disc(24, 24, 8.5, 0xa84df0, true) disc(24, 24, 5, 0xe9a0ff, true) disc(24, 24, 2, WHITE, true)
  ring(24, 24, 16, 5, 2, STEEL, false, function(_, y) return y > 24 end)
end
local function heater(x, y, s) local w = y <= 24 and 13 or 13 * sqrt(math.max(0, 1 - ((y - 24) / 16) ^ 2)) return y >= 8 + s and y <= 40 - s * 1.4 and abs(x - 24) <= w - s end
local function knight()
  shape(function(x, y) return heater(x, y, 0) end, STEEL)
  shape(function(x, y) return heater(x, y, 3) end, BLUE)
  shape(function(x, y) return heater(x, y, 3) and (abs(x - 24) <= 1 or abs(y - 19) <= 1) end, STEEL)
end
local function sun()
  rect(12, 8, 36, 36, GOLD) rect(15, 11, 33, 33, RED) disc(24, 22, 5, GOLD)
  for _, p in ipairs({ { 24, 13 }, { 24, 30 }, { 16, 22 }, { 31, 22 } }) do rect(p[1], p[2], p[1] + 1, p[2] + 1, GOLD) end
  for k = 0, 4 do rect(13 + k * 5, 37, 15 + k * 5, 41, k % 2 == 0 and RED or GOLD2) end
end
local function plank()
  rect(14, 8, 34, 40, WOOD) rect(24, 8, 24, 40, WOOD2) rect(33, 8, 34, 40, WOOD2)
  rect(12, 14, 36, 17, WOOD2) rect(12, 31, 36, 34, WOOD2)
end
local function hexagon(x, y, r) local a, b = abs(x - 24), abs(y - 24) return b <= r * .87 and a + b * .577 <= r end
local function energy()
  shape(function(x, y) return hexagon(x, y, 17) end, CYAN, true)
  shape(function(x, y) return hexagon(x, y, 14.5) end, 0x1f6fa8)
  shape(function(x, y) return hexagon(x, y, 5) end, WHITE, true)
end

local function sheet(folder, name, w, h, cells, columns, line, with_glow)
  local all, lit = Image(w * columns, h * math.ceil(#cells / columns), ColorMode.RGB), nil
  lit = Image(all.width, all.height, ColorMode.RGB)
  for i, f in ipairs(cells) do
    new(w, h) f() if line then outline() end
    local at = Point(((i - 1) % columns) * w, ((i - 1) // columns) * h)
    all:drawImage(img, at) lit:drawImage(glow, at)
  end
  local function save(image, id, source)
    local spr = Sprite(image.width, image.height, ColorMode.RGB)
    spr:newCel(spr.layers[1], 1, image, Point(0, 0))
    if source then spr:saveAs(root .. "/art/source/" .. id .. ".aseprite") end
    spr:saveCopyAs(root .. "/art/" .. folder .. "/" .. id .. ".png") spr:close()
  end
  save(all, name, true)
  if with_glow then save(lit, name .. "_glow", false) end
end
sheet("relics", "relics", 48, 48, { sword, macana, stick, laser, flail, sling, stone, orb, knight, sun, plank, energy }, 4, true, true)

local function almond(h)
  return function()
    local function lid(x, y, r) return h > 0 and abs(y - 14.5) <= r * (1 - ((x - 21.5) / (19 - (h - r))) ^ 2) and abs(x - 21.5) < 19 end
    if h == 0 then rect(5, 14, 38, 15, GOLD) return end
    shape(function(x, y) return lid(x, y, h) end, GOLD)
    shape(function(x, y) return lid(x, y, h - 2) end, 0xfff3d6)
    shape(function(x, y) return lid(x, y, h - 2) and (x - 21.5) ^ 2 + (y - 14.5) ^ 2 <= 50 end, 0xffa62e)
    shape(function(x, y) return lid(x, y, h - 2) and (x - 21.5) ^ 2 + (y - 14.5) ^ 2 <= 9 end, INK)
  end
end
sheet("relics", "time_eye", 44, 30, { almond(0), almond(5), almond(9), almond(12) }, 4, true, false)

local function hand(c, d)
  for i, top in ipairs({ 7, 4, 4, 7 }) do rect(6 + i * 4, top, 8 + i * 4, 14, c) end
  rect(10, 13, 24, 22, c) rect(22, 13, 24, 22, d) rect(6, 13, 9, 15, c) rect(7, 15, 9, 18, c)
  rect(11, 23, 23, 27, STEEL) rect(21, 23, 23, 27, STEEL2)
end
local function magnet(c, d)
  shape(function(x, y) local r = (x - 15.5) ^ 2 + (y - 17) ^ 2 return y >= 17 and r <= 110 and r > 25 end, c)
  rect(6, 6, 10, 17, c) rect(21, 6, 25, 17, c) rect(6, 4, 10, 8, STEEL) rect(21, 4, 25, 8, STEEL)
end
local NORTH, SOUTH = 0xf0544c, 0x4a8cf0
sheet("magnet", "magnet", 32, 32, {
  function() hand(NORTH, 0xb8343c) end, function() hand(SOUTH, 0x2f62bc) end,
  function() magnet(NORTH) end, function() magnet(SOUTH) end }, 4, true, false)
sheet("inventory", "glove", 32, 32, { function() hand(0x4fe0d0, 0x2f9c9c) end }, 1, true, false)

local function frame(size, fill, border, width)
  return function()
    local e = size - 1
    rect(0, 0, e, e, border) rect(width, width, e - width, e - width, fill)
    for _, p in ipairs({ { 0, 0 }, { e, 0 }, { 0, e }, { e, e } }) do img:drawPixel(p[1], p[2], 0) end
  end
end
sheet("ui", "panel", 72, 72, { frame(72, 0x1c1430, 0x3b2f5c, 2) }, 1, false, false)
sheet("ui", "slot", 36, 36, { frame(36, 0x281e42, 0x281e42, 1) }, 1, false, false)
sheet("ui", "slot_active", 45, 45, { frame(45, 0x46415c, 0xffffff, 3) }, 1, false, false)
sheet("ui", "key", 24, 24, { frame(24, 0xf3e3c0, 0xf3e3c0, 1) }, 1, false, false)
sheet("energy", "energy", 32, 32, { function()
  for _, p in ipairs({ { 15, 2, 16, 5 }, { 15, 26, 16, 29 }, { 2, 15, 5, 16 }, { 26, 15, 29, 16 } }) do rect(p[1], p[2], p[3], p[4], GOLD) end
  disc(15.5, 15.5, 8, GOLD2) disc(15.5, 15.5, 7, GOLD) disc(15.5, 15.5, 4, 0xfffbe8)
end }, 1, true, false)
