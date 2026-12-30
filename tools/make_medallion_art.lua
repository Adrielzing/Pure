local root = app.params["root"]
local px = app.pixelColor
local N, C = 42, 20.5
local function col(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function each(test, name)
  local img = Image(N, N, ColorMode.RGB)
  for y = 0, N - 1 do for x = 0, N - 1 do
    local v = test(math.sqrt((x - C) ^ 2 + (y - C) ^ 2), y)
    if v then img:drawPixel(x, y, col(v)) end
  end end
  img:saveAs(root .. "/art/ui/" .. name .. ".png")
end
each(function(r) return r < 15 and 0x2a1f48 or r < 16 and 0x44356c or r < 17 and 0x1c1430 or nil end, "medallion")
each(function(r) return r > 17.8 and r < 19.8 and 0xffffff or nil end, "medallion_ring")
each(function(r) return r > 16.8 and r < 20.8 and 0x1c1430 or nil end, "medallion_edge")
