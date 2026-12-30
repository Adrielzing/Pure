-- Nine-patch menu pieces. Drawn at 1x and exported at 3x, since StyleBoxTexture does not scale its margins.
local root = app.params["root"]
local px = app.pixelColor
local SCALE = 3
local function rgb(v, a) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, a or 255) end
local function piece(name, w, h, f)
  local img = Image(w * SCALE, h * SCALE, ColorMode.RGB)
  for y = 0, h * SCALE - 1 do for x = 0, w * SCALE - 1 do
    local v, a = f(x // SCALE, y // SCALE, w, h)
    if v then img:drawPixel(x, y, rgb(v, a)) end
  end end
  img:saveAs(root .. "/art/ui/" .. name .. ".png")
end
local function edge(x, y, w, h) return math.min(x, y, w - 1 - x, h - 1 - y) end
local function corner(x, y, w, h) return math.min(x, w - 1 - x), math.min(y, h - 1 - y) end

local stud = {
  ".kkkkk..",
  "kLLLLGk.",
  "kLkkkDk.",
  "kLkCckDk",
  "kLkcTkDk",
  "kGDkkkDk",
  ".kkDDDk.",
  "...kkk..",
}
local ramp = { k = 0x120b22, L = 0xfff0a8, G = 0xffd35a, D = 0xa8702a, C = 0xd8fffa, c = 0x6ff5e8, T = 0x2a9aa8 }
piece("panel", 24, 24, function(x, y, w, h)
  local cx, cy = corner(x, y, w, h)
  if cx < 8 and cy < 8 then
    local c = stud[cy + 1]:sub(cx + 1, cx + 1)
    if c ~= "." then return ramp[c] end
    if cx < 2 or cy < 2 then return nil end
  end
  local e = edge(x, y, w, h)
  local lit = x == e or y == e
  if e < 1 then return nil end
  if e == 1 or e == 4 then return 0x120b22 end
  if e == 2 then return lit and 0xffe07a or 0xd59a2e end
  if e == 3 then return lit and 0xc98a34 or 0x7c4c22 end
  if e == 5 then return 0x3d2c62, 245 end
  return 0x1c1430, 245
end)
piece("slot", 16, 16, function(x, y, w, h)
  local e = edge(x, y, w, h)
  local cx, cy = corner(x, y, w, h)
  if cx + cy < 1 then return nil end
  if e == 0 then return 0x0e081c end
  if e == 1 then return (y > h / 2) and 0x6a5690 or 0x3a2b5c end
  if e == 2 then return y < h / 2 and 0x0e081c or 0x20163a end
  return 0x261b44
end)
-- Greyscale so each era can tint it.
piece("slot_active", 16, 16, function(x, y, w, h)
  local e = edge(x, y, w, h)
  local cx, cy = corner(x, y, w, h)
  if cx + cy < 1 then return nil end
  if e == 0 then return 0xffffff end
  if e == 1 then return cx < 5 and cy < 5 and 0xffffff or 0xb0b0b0 end
  if e == 2 then return cx < 5 and cy < 5 and 0xb0b0b0 or 0x303038 end
  return 0x44444e
end)
piece("key", 10, 10, function(x, y, w, h)
  local cx, cy = corner(x, y, w, h)
  if cx + cy < 1 then return nil end
  if edge(x, y, w, h) == 0 then return 0x120b22 end
  if y == h - 2 then return 0x9a7a5c end
  if y == 1 then return 0xffffff end
  return 0xf3e3c0
end)
