-- Guardian of the Eras: 10 poses per row, 80 px cells, two rows per armour (facing right, facing left).
-- Armours in order: stone, future, shadow, gold, and bare while it can be hurt.
local root = app.params["root"]
local px = app.pixelColor
local floor, sin, cos, abs, sqrt, max, min = math.floor, math.sin, math.cos, math.abs, math.sqrt, math.max, math.min
local N, GROUND, POSES = 80, 75, 10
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

local STONE = { ramp = { 0x2c2838, 0x4a4454, 0x6c6674, 0x8f8a94, 0xb4aca8, 0xdcd2c0 }, eye = 0xffd35a, trim = 0x6f9a4a, glow = 0xffb040, dial = 0xf3e3c0 }
local FUTURE = { ramp = { 0x1c1c4c, 0x2c3478, 0x4456a8, 0x6a86d8, 0xa0c4f8, 0xeefaff }, eye = 0x6ffff0, trim = 0x4df0ff, glow = 0x4df0ff, dial = 0xc8fff8 }
local SHADOW = { ramp = { 0x0e0a1c, 0x1c1434, 0x30205c, 0x4a3088, 0x7048b8, 0xa878e8 }, eye = 0xff5a90, trim = 0xc058f0, glow = 0xd070ff, dial = 0x5a3a90 }
local GOLD = { ramp = { 0x5a2820, 0x94502a, 0xc88030, 0xf0b040, 0xffd870, 0xfff6c0 }, eye = 0x5aa0ff, trim = 0xc8453a, glow = 0x5aa0ff, dial = 0xfff0c0 }
local BARE = { ramp = { 0x3c2434, 0x5c3a44, 0x80585a, 0xa87c70, 0xcca48c, 0xf0d4b4 }, eye = 0xffffff, trim = 0x6ff5e8, glow = 0x6ff5e8, dial = 0xffffff }

local function wisp(x, y, tall, lean, c1, c2)
  for i = 0, tall do local h = 2.6 * (1 - i / (tall + 1)) for k = -floor(h + .5), floor(h + .5) do dot(x + k + lean * i * i / 60, y - i, abs(k) < h - 1 and c1 or c2) end end
end
local function dial(p, cx, cy, r, turn, open)
  oval(cx, cy, r + 2, r + 2, function(u, v) return u + v < -.4 and 0xffeb94 or u + v < .5 and 0xe0a040 or 0x8a4a28 end)
  oval(cx, cy, r, r, function(u, v) local k = sqrt(u * u + v * v) if open then return k < .45 and 0xffffff or k < .75 and 0xc8fff8 or 0x4de0e0 end return k > .82 and 0x3a2440 or p.dial end)
  for i = 0, 11 do local a = i * math.pi / 6 dot(cx + cos(a) * (r - 1.6), cy + sin(a) * (r - 1.6), i % 3 == 0 and 0x9c2430 or 0x6a4a50) end
  line(cx, cy, cx + cos(turn) * (r - 3), cy + sin(turn) * (r - 3), 0x2a1630) line(cx, cy, cx + cos(turn * .3 + 2) * (r - 4.4), cy + sin(turn * .3 + 2) * (r - 4.4), 0x9c2430)
  dot(cx, cy, 0xffd35a)
end
local function eye(p, x, y, d, mood)
  if mood == "shut" then rect(x, y + 1, x + 3, y + 1, p.eye)
  elseif mood == "hurt" then line(x, y, x + 3, y + 3, p.eye) line(x + 3, y, x, y + 3, p.eye)
  else rect(x, y, x + 3, y + 2, p.eye) rect(d > 0 and x + 2 or x, y + 1, d > 0 and x + 3 or x + 1, y + 2, 0xffffff) end
end
-- hands are offsets from the resting place of each fist
local function guardian(p, d, drop, left, right, mood, turn, open)
  local R = p.ramp
  local cy = 41 + drop
  local hx, hy = 40 + d * 4, cy - 23 + (mood == "hurt" and 4 or 0)
  if p == GOLD then
    for i = 0, 10 do local a = math.pi + i * math.pi / 10 for r = 9, (i % 2 == 0 and 17 or 13) do dot(hx + cos(a) * r, hy + sin(a) * r, r > 14 and 0xfff6c0 or 0xffd35a) dot(hx + cos(a) * r + 1, hy + sin(a) * r, 0xc88030) end end
  elseif p == SHADOW then
    for i, w in ipairs({ { -7, 11 }, { -2, 15 }, { 4, 13 }, { 8, 9 } }) do wisp(hx + w[1], hy - 4, w[2], -d * (i + 2), 0x7048b8, 0x30205c) end
    for i, w in ipairs({ { -24, 11 }, { -18, 15 }, { 19, 14 }, { 25, 10 } }) do wisp(40 + w[1], cy - 14, w[2], -d * (i + 1), 0x4a3088, 0x1c1434) end
  elseif p == FUTURE then
    for _, e in ipairs({ -1, 1 }) do line(hx + e * 7, hy - 6, hx + e * 11, hy - 14, R[4]) line(hx + e * 8, hy - 6, hx + e * 12, hy - 14, R[2]) oval(hx + e * 11.5, hy - 15, 1.8, 1.8, 0x4df0ff) end
  elseif p == STONE then
    for _, e in ipairs({ -1, 1 }) do for i = 0, 9 do local h = 2.4 * (1 - i / 10) for k = -floor(h + .5), floor(h + .5) do dot(hx + e * (8 + i * .5) + k, hy - 4 - i, k < 0 and 0xdcd2c0 or 0x8f8a94) end end end
  end
  for _, e in ipairs({ -1, 1 }) do rock(40 + e * 11, 69, 8.5, 6.5, R, .3) rect(40 + e * 11 - 6, 65, 40 + e * 11 + 5, 66, p.trim) end
  rock(40, 58 + drop * .5, 14, 8, R, .2)
  local function arm(hand, e)
    local ax, ay = 40 + e * 28 + hand[1], 58 + hand[2]
    local sx, sy = 40 + e * 21, cy - 10
    for i = 1, 5 do local t = i / 6 rock(sx + (ax - sx) * t, sy + (ay - sy) * t, 4.6, 4.6, R, i) end
    rock(ax, ay, 8.8, 8.6, R, e * .4)
    if p == FUTURE then rect(ax - 5, ay - 5, ax + 4, ay - 5, 0x4df0ff) dot(ax, ay, 0x4df0ff) elseif p == GOLD then rect(ax - 6, ay - 5, ax + 5, ay - 4, 0xc8453a) rect(ax - 1, ay, ax, ay + 1, 0x5aa0ff)
    elseif open then line(ax - 4, ay - 4, ax + 1, ay + 1, p.glow) line(ax + 1, ay + 1, ax - 1, ay + 5, p.glow) else line(ax - 3, ay + 1, ax + 3, ay + 1, R[2]) end
    line(ax - 3, ay + 4, ax - 3, ay + 7, R[1]) line(ax + 1, ay + 4, ax + 1, ay + 7, R[1])
  end
  arm(d > 0 and left or right, d > 0 and -1 or 1)
  rock(40, cy, 21, 18, R, .5)
  for _, e in ipairs({ -1, 1 }) do rock(40 + e * 21, cy - 12, 9.5, 8, R, e * .5) rect(40 + e * 21 - 6, cy - 7, 40 + e * 21 + 5, cy - 6, p.trim) end
  if p == STONE then
    for _, m in ipairs({ { 21, 24 }, { 25, 22 }, { 52, 45 }, { 30, 52 }, { 60, 25 } }) do oval(m[1], m[2] + drop, 3, 1.6, function(u, v) return u + v < 0 and 0x9ac05a or 0x5a8040 end) end
  elseif p == FUTURE then
    line(24, cy + 2, 29, cy + 7, 0x4df0ff) line(29, cy + 7, 29, cy + 13, 0x4df0ff) line(56, cy + 2, 51, cy + 7, 0x4df0ff) line(51, cy + 7, 51, cy + 13, 0x4df0ff)
  elseif p == GOLD then
    for i = 0, 5 do rect(24 + i * 6, cy + 12, 26 + i * 6, cy + 13, i % 2 == 0 and 0xc8453a or 0x5aa0ff) end
  elseif p == BARE then
    line(24, cy - 6, 30, cy + 1, p.glow) line(30, cy + 1, 26, cy + 9, p.glow) line(56, cy - 4, 51, cy + 3, p.glow) line(51, cy + 3, 55, cy + 11, p.glow) line(30, cy + 1, 32, cy + 1, 0xffffff)
  end
  dial(p, 40 + d * 2, cy + 1, 8.5, turn, open)
  rock(hx, hy, 11, 9.5, R, .4)
  rect(hx - 9, hy - 3, hx + 8, hy + 2, 0x120c1e)
  eye(p, hx - 7 + d, hy - 2, d, mood) eye(p, hx + 3 + d, hy - 2, d, mood)
  if mood == "angry" then line(hx - 9, hy - 5, hx - 3, hy - 3, R[2]) line(hx + 8, hy - 5, hx + 2, hy - 3, R[2]) end
  rect(hx - 4, hy + 5, hx + 4, hy + 5, R[1]) for i = -1, 1 do dot(hx + i * 3, hy + 6, R[1]) end
  arm(d > 0 and right or left, d > 0 and 1 or -1)
  outline()
end
local function poses(p, d) return {
  function() guardian(p, d, 0, { 0, 0 }, { 0, 0 }, "angry", 0) end,
  function() guardian(p, d, 1, { 0, 1 }, { 0, 1 }, "angry", 1) end,
  function() guardian(p, d, 2, { -1, 2 }, { 1, 2 }, "angry", 2) end,
  function() guardian(p, d, 1, { 0, 1 }, { 0, 1 }, "shut", 1) end,
  function() guardian(p, d, 2, { -1, -20 }, { 1, -20 }, "angry", 3) end,
  function() guardian(p, d, -1, { 3, -41 }, { -3, -41 }, "angry", 4) end,
  function() guardian(p, d, 6, { d > 0 and 6 or 2, 8 }, { d > 0 and -2 or -6, 8 }, "angry", 5) end,
  function() guardian(p, d, 5, { 0, 7 }, { 0, 7 }, "shut", 5) end,
  function() guardian(p, d, 9, { -2, 9 }, { 2, 9 }, "hurt", 6, p == BARE) end,
  function() guardian(p, d, 0, d > 0 and { 0, 0 } or { -1, -22 }, d > 0 and { 1, -22 } or { 0, 0 }, "angry", 4) end,
} end
local skins = { STONE, FUTURE, SHADOW, GOLD, BARE }
local sheet = Image(N * POSES, N * #skins * 2, ColorMode.RGB)
for r = 1, #skins * 2 do for c, f in ipairs(poses(skins[(r + 1) // 2], r % 2 == 1 and 1 or -1)) do
  img = Image(N, N, ColorMode.RGB)
  f()
  sheet:drawImage(img, Point((c - 1) * N, (r - 1) * N))
end end
local spr = Sprite(sheet.width, sheet.height, ColorMode.RGB)
spr.layers[1].name = "boss"
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/boss.aseprite")
spr:saveCopyAs(root .. "/art/combat/boss.png")
