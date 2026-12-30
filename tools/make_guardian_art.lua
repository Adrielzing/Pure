-- Guardian sheet: 9 poses per row, 40 px cells. Two rows (facing right, facing left) for each look:
-- calm, pole that pulls (red), pole that pushes (blue) and without shield. Same order as LOOKS in scripts/combat/guardian.gd.
local root = app.params["root"]
local px = app.pixelColor
local floor, sin, cos, abs, sqrt, max, min = math.floor, math.sin, math.cos, math.abs, math.sqrt, math.max, math.min
local N, GROUND, POSES = 40, 36, 9
local img
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function dot(x, y, v)
  x, y = floor(x + .5), floor(y + .5)
  if x >= 1 and y >= 1 and x < N - 1 and y < N - 1 then img:drawPixel(x, y, rgb(v)) end
end
local function rect(x1, y1, x2, y2, v) for y = y1, y2 do for x = x1, x2 do dot(x, y, v) end end end
local function oval(cx, cy, rx, ry, f)
  for y = floor(cy - ry), floor(cy + ry) + 1 do for x = floor(cx - rx), floor(cx + rx) + 1 do
    local u, v = (x - cx) / rx, (y - cy) / ry
    if u * u + v * v <= 1 then local c = f if type(f) == "function" then c = f(u, v, x, y) end if c then dot(x, y, c) end end
  end end
end
local function shade(ramp, l) return ramp[max(1, min(#ramp, floor(l * #ramp) + 1))] end
-- Ink takes the hue of what it surrounds, as on the traveler
local function outline()
  local src = img:clone()
  for y = 0, N - 1 do for x = 0, N - 1 do
    if px.rgbaA(src:getPixel(x, y)) == 0 then
      for _, d in ipairs({ { 0, 1 }, { 1, 0 }, { -1, 0 }, { 0, -1 } }) do
        local a, b = x + d[1], y + d[2]
        if a >= 0 and b >= 0 and a < N and b < N then
          local v = src:getPixel(a, b)
          if px.rgbaA(v) > 0 then
            img:drawPixel(x, y, px.rgba(floor(px.rgbaR(v) * .24 + 8), floor(px.rgbaG(v) * .18 + 6), floor(px.rgbaB(v) * .28 + 18), 255))
            break
          end
        end
      end
    end
  end end
end

local function ball(cx, cy, rx, ry, ramp, lift)
  oval(cx, cy, rx, ry, function(u, v) return shade(ramp, .52 + (lift or 0) - u * .3 - v * .42 - (u * u + v * v) * .06) end)
end
local function rock(cx, cy, rx, ry, ramp, turn)
  for y = floor(cy - ry), floor(cy + ry) + 1 do for x = floor(cx - rx), floor(cx + rx) + 1 do
    local u, v = (x - cx) / rx, (y - cy) / ry
    if abs(u) ^ 2.8 + abs(v) ^ 2.8 <= 1 then
      local a = (floor((math.atan(v, u) + turn) / (math.pi / 3)) + .5) * math.pi / 3 - turn
      local d = sqrt(u * u + v * v)
      local l = d < .5 and .62 - v * .12 or .5 - cos(a) * .24 - sin(a) * .34
      dot(x, y, shade(ramp, l))
    end
  end end
end
local function line(x1, y1, x2, y2, c)
  local n = max(abs(x2 - x1), abs(y2 - y1), 1)
  for i = 0, n do dot(x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n, c) end
end

local STEEL = { 0x1c2140, 0x303a62, 0x4c5c8a, 0x7488b4, 0xa6bad8, 0xe6f0ff }
local PLATE = { 0x2a3052, 0x4a587e, 0x7c90b4, 0xaabdd6, 0xd4e2f2, 0xffffff }
local GOLD = { 0x7a4420, 0xc07a34, 0xf2bd52, 0xffe9a0 }
local PLUME = { 0x6a1c3c, 0xa82c4a, 0xe04a5a, 0xff8a80 }
local CALM = { 0xc8923c, 0xffe08a, 0xfff8d8 }
local RED = { 0xc81e2c, 0xff5a50, 0xffd8c0 }
local BLUE = { 0x2456d0, 0x5aa0ff, 0xdcf0ff }

local function shield(cx, cy, tint)
  for y = -11, 11 do
    local half = y < 2 and 6 or 6 * sqrt(max(0, 1 - ((y - 2) / 9.6) ^ 2))
    if y == -11 then half = 4 end
    for x = -floor(half + .5), floor(half + .5) do
      local edge = abs(x) >= floor(half + .5) or y == -11 or y >= 10
      local c = edge and (x + y < 0 and GOLD[4] or x + y < 7 and GOLD[3] or GOLD[2]) or shade(PLATE, .66 - x * .06 - y * .035)
      dot(cx + x, cy + y, c)
    end
  end
  -- horseshoe magnet that lights up with the pole of the player
  for _, x in ipairs({ -3, 3 }) do rect(cx + x - (x > 0 and 1 or 0), cy - 5, cx + x + (x < 0 and 1 or 0), cy + 1, tint[2]) rect(cx + x - (x > 0 and 1 or 0), cy - 5, cx + x + (x < 0 and 1 or 0), cy - 4, tint[3]) end
  rect(cx - 2, cy + 2, cx + 2, cy + 3, tint[2]) rect(cx - 1, cy + 4, cx + 1, cy + 4, tint[1]) dot(cx - 3, cy - 1, tint[3])
end

local function guardian(d, look, p)
  local tint, bare = look[1], look[2]
  local lean, drop, reach, lift, step = p.lean or 0, p.drop or 0, p.reach or 0, p.lift or 0, p.step or 0
  local bx, by = 20 - d * 2 + d * lean * .5, 26 + drop
  local hx, hy = 20 - d + d * lean, 15 + drop
  -- boots
  for i, x in ipairs({ -5, 4 }) do local u = (i == 1) and step or -step ball(20 - d * 2 + x + d * u, 34, 3.4, 2.4, STEEL, -.08) end
  -- far arm
  ball(bx - d * 8, by + 1 - (bare and 3 or 0), 2.8, 3.2, STEEL, -.12) ball(bx - d * 9, by + 5 - (bare and 7 or 0), 2.4, 2.4, STEEL)
  -- body, belt and shoulder
  ball(bx, by, 8.4, 7.6, STEEL)
  rect(bx - 6, by + 4, bx + 6, by + 5, 0x5a2c34) rect(bx + d * 1 - 1, by + 4, bx + d * 1 + 1, by + 5, GOLD[3])
  -- plume
  for i = 0, 8 do local w = i < 2 and 1 or i < 6 and 2 or 1 oval(hx - d * i * .9, hy - 8 - 3 * sin(i / 8 * 3.1) + i * .25 + (p.plume or 0) * i / 8, w, 1.7, function(u, v) return shade(PLUME, .55 - v * .4 - i * .03) end) end
  -- helmet
  ball(hx, hy, 7.6, 7.2, STEEL, .06)
  rect(hx - 1, hy - 7, hx, hy - 4, GOLD[3]) dot(hx - 1, hy - 7, GOLD[4])
  local vx = hx + d * 2
  rect(vx - 5, hy - 1, vx + 5, hy + 2, STEEL[1]) line(vx - 5, hy - 2, vx + 5, hy - 2, STEEL[5])
  for i = -3, 3, 2 do dot(vx + i, hy + 5, STEEL[1]) end
  for _, e in ipairs({ -3, 2 }) do
    local x = vx + e
    if p.mood == "hurt" then dot(x, hy - 1, tint[3]) dot(x + 2, hy - 1, tint[3]) dot(x + 1, hy, tint[3]) dot(x, hy + 1, tint[3]) dot(x + 2, hy + 1, tint[3])
    elseif p.mood == "shut" then rect(x, hy + 1, x + 1, hy + 1, tint[1])
    else rect(x, hy, x + 1, hy + 1, tint[2]) dot(x + (d > 0 and 1 or 0), hy, tint[3]) if p.mood == "angry" then dot(x + (e < 0 and 0 or 1), hy - 1, tint[2]) end end
  end
  -- near arm and shield
  local sx, sy = 20 + d * (9 + reach), 25 + drop - lift
  if bare then ball(bx + d * 8, by - 2 - lift * .4, 3, 3, STEEL) ball(bx + d * 10, by - 6 - lift * .4, 2.6, 2.6, STEEL, .1)
  else ball((bx + d * 6 + sx) / 2, by - 1 - lift * .5, 3, 3, STEEL) shield(sx, sy, tint) end
  outline()
end
local POSE = {
  {}, { drop = 1, plume = 1 }, { drop = 1, plume = 2, step = 1 }, { mood = "shut" },
  { lean = -2, drop = 1, reach = -3, lift = 1, mood = "angry" }, { lean = -3, drop = 0, reach = -4, lift = 6, mood = "angry", plume = -2 },
  { lean = 4, drop = 1, reach = 4, lift = 1, step = 3, mood = "angry", plume = -3 }, { lean = 2, drop = 3, reach = 2, lift = -1, mood = "shut", plume = 3 },
  { lean = -3, drop = 2, reach = -1, lift = -1, mood = "hurt", plume = -2 },
}
local LOOKS = { { CALM }, { RED }, { BLUE }, { CALM, true } }
local sheet = Image(N * POSES, N * #LOOKS * 2, ColorMode.RGB)
for r = 1, #LOOKS * 2 do for c = 1, POSES do
  img = Image(N, N, ColorMode.RGB)
  guardian(r % 2 == 1 and 1 or -1, LOOKS[(r + 1) // 2], POSE[c])
  sheet:drawImage(img, Point((c - 1) * N, (r - 1) * N))
end end
local spr = Sprite(N * POSES, N * #LOOKS * 2, ColorMode.RGB)
spr.layers[1].name = "guardian"
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/guardian.aseprite")
spr:saveCopyAs(root .. "/art/combat/guardian.png")
img = Image(N, N, ColorMode.RGB)
shield(20, 20, CALM) outline()
img:saveAs(root .. "/art/combat/guardian_shield.png")
