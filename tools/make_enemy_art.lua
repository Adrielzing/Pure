-- Enemy sheet: 9 poses per row, 40 px cells, two rows per enemy (facing right, facing left).
-- The order of the enemies is the order of ROWS in scripts/combat/enemy.gd.
-- Light always comes from the upper left, so left and right are drawn apart instead of mirrored.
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

local VIOLET = { ramp = { 0x33217a, 0x4a32a8, 0x6646d0, 0x8463ea, 0xa988fb, 0xcdb5ff }, core = 0xb07cf0, halo = 0x8a5ce4, rim = 0x6f8cf0, top = "drop" }
local SAKURA = { ramp = { 0x7a2560, 0xa83a78, 0xd45a90, 0xee82aa, 0xffaec4, 0xffdce2 }, core = 0xffd0b8, halo = 0xf598a8, rim = 0xb088f0, top = "blossom" }
local FROST = { ramp = { 0x20407c, 0x2e68a8, 0x4796cc, 0x74c2e6, 0xa8e4f6, 0xe4fbff }, core = 0xd4f6ff, halo = 0x8ed4f0, rim = 0x8a9cf8, top = "crystal" }
local DUNE = { ramp = { 0x7a4430, 0xb06e34, 0xdc9c40, 0xf4c258, 0xffe08a, 0xfff6c8 }, core = 0xffe29a, halo = 0xf0be68, rim = 0xe08a70, top = "sprout" }
local MAGMA = { ramp = { 0x4a1424, 0x8a2020, 0xc8381c, 0xf0661c, 0xffa02c, 0xffdc60 }, core = 0xfff0a0, halo = 0xffc040, rim = 0xff7a3a, top = "flame" }
local GEL = VIOLET
local function eye(x, y, dir, mood)
  if mood == "hurt" then
    dot(x, y, 0x1a1038) dot(x + 1, y + 1, 0x1a1038) dot(x + 2, y, 0x1a1038) dot(x, y + 2, 0x1a1038) dot(x + 2, y + 2, 0x1a1038)
    return
  elseif mood == "shut" then
    rect(x, y + 2, x + 2, y + 2, 0x1a1038) dot(x - 1, y + 1, 0x1a1038) dot(x + 3, y + 1, 0x1a1038)
    return
  end
  rect(x, y, x + 2, y + 3, 0xfff6e4)
  local p = dir > 0 and x + 1 or x
  rect(p, y + 1, p + 1, y + 3, 0x1a1038)
  dot(p, y + 1, 0xffd35a)
end
-- w half width, h height, lift from the ground, lag bends the tip
local function slime(dir, w, h, lift, lag, mood, mouth)
  local base = GROUND - lift
  for y = base - h, base do
    local t = (base - y) / h
    local half = t > .34 and w * sqrt(max(0, 1 - ((t - .34) / .66) ^ 2.3)) or w * (1 - (lift > 0 and .5 or .07) * ((.34 - t) / .34) ^ 2)
    for x = floor(20 - half + .5), floor(20 + half + .5) do
      local u = (x - 20) / max(half, 1)
      local l = .5 - u * .3 + (t - .5) * .62 - u * u * .1
      local c = shade(GEL.ramp, l)
      local k = ((x - 21) / (w * .5)) ^ 2 + ((t - .2) / .17) ^ 2
      if k < 1 then c = k < .45 and GEL.core or GEL.halo end
      if x == floor(20 + half + .5) and t > .12 and t < .5 then c = GEL.rim end
      if y == base then c = GEL.ramp[1] end
      dot(x, y, c)
    end
  end
  local top = base - h
  local G = GEL.ramp
  if GEL.top == "drop" or GEL.top == "blossom" then
    for i = 0, 4 do local x = 20 + lag * i * i / 12 rect(floor(x + .5) - (i < 2 and 1 or 0), top - i, floor(x + .5) + (i < 3 and 1 or 0), top - i, i > 2 and G[6] or G[5]) end
    local tx, ty = 20 + lag * 1.6, top - 5
    if GEL.top == "drop" then
      oval(tx, ty, 1.8, 1.8, 0xffd35a) dot(tx - 1, ty - 1, 0xfff6d0) dot(tx + 1, ty + 1, 0xe08a3a)
    else
      for i = 0, 4 do local a = i * math.pi * .4 - math.pi / 2 oval(tx + cos(a) * 2.6, ty + sin(a) * 2.6, 1.6, 1.6, i > 1 and i < 4 and 0xf58ab4 or 0xffd6e4) end
      dot(tx, ty, 0xffd35a)
    end
  elseif GEL.top == "crystal" then
    for _, c in ipairs({ { -5, 5, 1 }, { 5, 4, 1 }, { 0, 8, 2 } }) do
      for i = -2, c[2] do
        local half = c[3] * min(1, (c[2] - i) / 3)
        for x = -floor(half + .5), floor(half + .5) do dot(20 + c[1] + x + lag * max(i, 0) / 9, top - i + abs(c[1]) * .3, x < 0 and 0xf2feff or x == 0 and 0xa8e4f6 or 0x4796cc) end
      end
    end
  elseif GEL.top == "sprout" then
    local x = 20 + lag * .6
    for _, e in ipairs({ -1, 1 }) do oval(x + e * 4, top - 3, 1.4, 2.2, e < 0 and 0x68b858 or 0x1c6452) dot(x + e * 3, top - 1, 0x349054) end
    oval(x, top - 3, 2.6, 5.4, function(u) return u < -.3 and 0xa8dc70 or u < .4 and 0x4aa056 or 0x1c6452 end)
    dot(x - 1, top - 5, 0xfff3dc) dot(x + 1, top - 2, 0xfff3dc)
    oval(x, top - 9, 2.4, 1.6, function(u, v) return u + v < 0 and 0xffb4d0 or 0xe0588c end) dot(x, top - 9, 0xffd35a)
  else
    for _, c in ipairs({ { -4, 4 }, { 4, 5 }, { 0, 9 } }) do
      for i = -1, c[2] do
        local half = 2.2 * (1 - i / (c[2] + 1))
        for x = -floor(half + .5), floor(half + .5) do dot(20 + c[1] + x + lag * i * i / 40, top - i + abs(c[1]) * .3, i < c[2] * .35 and abs(x) < 2 and 0xfff0a0 or i < c[2] * .7 and 0xffb030 or 0xf0561c) end
      end
    end
    for _, c in ipairs({ { -.62, .72 }, { .55, .5 }, { .1, .9 }, { -.3, .1 }, { .72, .16 } }) do
      rect(20 + w * c[1] - 1, base - h * c[2], 20 + w * c[1] + 1, base - h * c[2], 0x5a2030) rect(20 + w * c[1], base - h * c[2] + 1, 20 + w * c[1] + 1, base - h * c[2] + 1, 0x3a1424)
    end
  end
  -- wet highlight and bubbles
  local hx, hy = floor(20 - w * .62 + .5), floor(top + h * .26 + .5)
  rect(hx, hy, hx + 1, hy + 2, 0xffffff) rect(hx + 1, hy - 1, hx + 3, hy - 1, 0xffffff) dot(hx + 2, hy, G[6])
  dot(20 + w * .55, base - h * .62, G[6]) dot(20 - w * .5, base - h * .2, G[5]) dot(20 + w * .3, base - h * .12, G[6])
  local fy = floor(base - h * .56 + .5)
  local fx = 20 + dir * 2
  eye(fx - 6, fy, dir, mood) eye(fx + 3, fy, dir, mood)
  if mood == "angry" then
    dot(fx - 7, fy - 2, GEL.ramp[1]) rect(fx - 6, fy - 1, fx - 4, fy - 1, GEL.ramp[1]) rect(fx + 3, fy - 1, fx + 5, fy - 1, GEL.ramp[1]) dot(fx + 6, fy - 2, GEL.ramp[1])
  end
  local my = fy + 5
  if mouth == "open" then
    rect(fx - 2, my, fx + 2, my + 2, 0x2a0f45) rect(fx - 1, my + 2, fx + 1, my + 2, 0xf0709a) dot(fx - 2, my, 0xffffff) dot(fx + 2, my, 0xffffff)
  elseif mouth == "wavy" then
    dot(fx - 2, my + 1, 0x1a1038) dot(fx - 1, my, 0x1a1038) dot(fx, my + 1, 0x1a1038) dot(fx + 1, my, 0x1a1038) dot(fx + 2, my + 1, 0x1a1038)
  else
    rect(fx - 1, my, fx + 1, my, 0x1a1038) dot(fx + dir * 2, my - 1, 0x1a1038) dot(fx + dir, my + 1, 0xffffff)
  end
  outline()
end

local SUN = { skin = { 0x5e1840, 0x8e2348, 0xc23348, 0xe5524a, 0xf98460, 0xffbd8a }, petal = { 0x8a3428, 0xc4602c, 0xf09a34, 0xffc94a, 0xffeb94 }, leaf = { 0x17444c, 0x1f6650, 0x37904f, 0x6cbb4e, 0xb2dc62 }, spit = 0xc8f060, count = 10 }
local CHERRY = { skin = { 0x4a1c50, 0x7a2a64, 0xb03c78, 0xd8608c, 0xf490a4, 0xffc8c0 }, petal = { 0xa03c74, 0xd8649a, 0xf596b8, 0xffc0d2, 0xfff0f0 }, leaf = { 0x2c3450, 0x3a5a58, 0x5a8a58, 0x92b860, 0xd0e08a }, spit = 0xffd6e4, count = 5 }
local SNOW = { skin = { 0x1e2a6a, 0x2c4a98, 0x4070c4, 0x64a0e4, 0x9ad0f6, 0xdcf4ff }, petal = { 0x4a78b8, 0x78b0dc, 0xacdcf2, 0xd8f4fc, 0xffffff }, leaf = { 0x1c3a5c, 0x28607a, 0x44928e, 0x7cc4a8, 0xd0f0dc }, spit = 0xe4fbff, count = 6 }
local BLAZE = { skin = { 0x2a1428, 0x4a1c30, 0x742834, 0xa03c34, 0xd0603a, 0xf8a050 }, petal = { 0x9a1c20, 0xd83c1c, 0xf8741c, 0xffb030, 0xfff08a }, leaf = { 0x241c30, 0x3c2c3c, 0x5a4044, 0x86584a, 0xd08048 }, spit = 0xffe060, count = 8 }
local BLOOM = SUN
local function leaf(x, y, way, long, rise)
  for i = 0, long do
    local t = i / long
    local cx, cy = x + way * i, y - sin(t * math.pi * .8) * rise
    local half = sin(min(1, t * 1.05) * math.pi) * 2.6 + .4
    for j = -floor(half + .5), floor(half + .5) do
      dot(cx, cy + j, j == 0 and BLOOM.leaf[way < 0 and 5 or 4] or j < 0 and BLOOM.leaf[way < 0 and 4 or 3] or BLOOM.leaf[way < 0 and 2 or 1])
    end
    if i % 3 == 2 and half > 2 then dot(cx, cy - 1, BLOOM.leaf[way < 0 and 3 or 2]) end
  end
end
-- lean moves the head, puff swells it, open is the mouth height
local function plant(dir, lean, drop, puff, open, mood, wave)
  leaf(18, 34, -1, 13, 4 + wave) leaf(22, 34, 1, 13, 4 - wave)
  local cx, cy = 20 + lean, 16 + drop
  for y = floor(cy) + 6, GROUND do
    local t = (GROUND - y) / (GROUND - cy - 6)
    local x = floor(20 + lean * t * t + sin(t * math.pi) * -dir * 1.6 + .5)
    rect(x - 1, y, x + 1, y, BLOOM.leaf[3]) dot(x - 1, y, BLOOM.leaf[4]) dot(x + 1, y, BLOOM.leaf[1])
    if y % 5 == 1 then dot(x + (y % 2 == 0 and 2 or -2), y, 0xf2e2b0) end
  end
  leaf(19, 36, -1, 7, 1) leaf(21, 36, 1, 7, 1)
  -- two rings of pointed petals
  for ring = 1, 2 do for i = 0, BLOOM.count - 1 do
    local a = (i + (ring == 1 and .5 or 0)) * math.pi * 2 / BLOOM.count - math.pi / 2 + wave * .05
    local long = (ring == 1 and 12.5 or 11) + puff
    for r = 6, floor(long) do
      local half = max(0, (long - r) * .55) * (BLOOM.count < 7 and 1.7 or 1)
      if r < 9 then half = min(half, BLOOM.count < 7 and 4.5 or 2.2) end
      for s = -half, half, .5 do
        local x, y = cx + cos(a) * r - sin(a) * s, cy + sin(a) * r * .92 + cos(a) * s
        local l = .55 - cos(a) * .25 - sin(a) * .3 - (ring == 1 and .22 or 0)
        dot(x, y, shade(BLOOM.petal, l + (r > long - 2 and .12 or 0)))
      end
    end
  end end
  local rx, ry = 7.6 + puff, 7 + puff * .8
  oval(cx, cy, rx, ry, function(u, v) return shade(BLOOM.skin, .52 - u * .3 - v * .42 - (u * u + v * v) * .06) end)
  dot(cx - 4, cy - 5, 0xffe9cc) dot(cx - 3, cy - 5, 0xffe9cc) dot(cx - 5, cy - 4, 0xffe9cc)
  for _, s in ipairs({ { 2, -5 }, { 6, -1 }, { -6, 1 }, { 5, 3 } }) do dot(cx + s[1], cy + s[2], 0xffd9a0) end
  local fx = floor(cx + dir * 1.5 + .5)
  local ey = floor(cy - 3 + .5)
  for _, x in ipairs({ fx - 4, fx + 2 }) do
    if mood == "hurt" then
      dot(x, ey, 0x2a0f2c) dot(x + 2, ey, 0x2a0f2c) dot(x + 1, ey + 1, 0x2a0f2c) dot(x, ey + 2, 0x2a0f2c) dot(x + 2, ey + 2, 0x2a0f2c)
    elseif mood == "shut" then
      rect(x, ey + 1, x + 2, ey + 1, 0x2a0f2c)
    else
      rect(x, ey, x + 2, ey + 2, 0xfff6c8) rect(dir > 0 and x + 1 or x, ey + 1, dir > 0 and x + 2 or x + 1, ey + 2, 0x2a0f2c)
    end
  end
  if mood ~= "hurt" then dot(fx - 5, ey - 2, BLOOM.skin[1]) rect(fx - 4, ey - 1, fx - 2, ey - 1, BLOOM.skin[1]) rect(fx + 2, ey - 1, fx + 4, ey - 1, BLOOM.skin[1]) dot(fx + 5, ey - 2, BLOOM.skin[1]) end
  local my = floor(cy + 2 + .5)
  if open == 0 then
    for i = -4, 4 do dot(fx + i, my + (abs(i) == 4 and 0 or 1), 0x3e0f30) if i % 3 == 0 and abs(i) < 4 then dot(fx + i, my + 2, 0xfff3dc) end end
  else
    oval(fx, my + open * .4, 3 + open * .35, open * .5 + 1, function(_, v) return v > .35 and 0xd8466a or 0x3e0f30 end)
    for _, i in ipairs({ -2, 0, 2 }) do dot(fx + i, my - floor(open * .1 + .5), 0xfff3dc) end
    if open > 3 then dot(fx - 2, my + open - 1, 0xfff3dc) dot(fx + 2, my + open - 1, 0xfff3dc) end
  end
  if puff > 1 then oval(fx, my + 1, 1.6, 1.6, BLOOM.spit) dot(fx - 1, my, 0xffffff) end
  outline()
end


-- Shared parts of the town enemies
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
local function look(x, y, dir, mood, white, ink)
  if mood == "hurt" then dot(x, y, ink) dot(x + 2, y, ink) dot(x + 1, y + 1, ink) dot(x, y + 2, ink) dot(x + 2, y + 2, ink)
  elseif mood == "shut" then rect(x, y + 1, x + 2, y + 1, ink)
  else rect(x, y, x + 2, y + 2, white) rect(dir > 0 and x + 1 or x, y + 1, dir > 0 and x + 2 or x + 1, y + 2, ink) end
end

-- Paper lantern spirit; it floats, so its cell keeps air below
local PAPER = { 0x8a2432, 0xc23c34, 0xea6a3c, 0xffa04c, 0xffd070, 0xfff4b8 }
local function lantern(d, tilt, tall, glow, mood, tongue)
  local cx, cy = 20, 19
  local function lean(y) return tilt * (y - cy) / 12 end
  for y = cy - tall, cy + tall do
    local v = (y - cy) / tall
    local half = 9.5 * sqrt(max(0, 1 - abs(v) ^ 2.6 * .62)) + (y % 3 == 0 and -.6 or .2)
    for x = floor(cx - half + .5), floor(cx + half + .5) do
      local u = (x - cx) / half
      local l = .82 + glow - u * .16 - u * u * .5 - v * v * .22 - (y % 3 == 0 and .16 or 0)
      dot(x + lean(y), y, shade(PAPER, l))
    end
  end
  for _, e in ipairs({ -1, 1 }) do
    local y = cy + e * (tall + 1)
    rect(cx - 5 + lean(y), y, cx + 5 + lean(y), y, 0x4a3050) rect(cx - 4 + lean(y), y + e, cx + 4 + lean(y), y + e, e < 0 and 0x6a4a6a or 0x33203c)
    rect(cx - 5 + lean(y), y, cx - 3 + lean(y), y, 0xf2bd52)
  end
  local hy = cy - tall - 3
  line(20 + lean(hy) - 2, hy, 20 + lean(hy), hy - 3, 0xf2bd52) line(20 + lean(hy), hy - 3, 20 + lean(hy) + 2, hy, 0xc07a34)
  local ty = cy + tall + 3
  for i = 0, 5 do local x = 20 + lean(ty) - tilt * i * i / 26 rect(x - (i > 1 and 1 or 0), ty + i, x + (i > 1 and 1 or 0), ty + i, i == 1 and 0xf2bd52 or i > 3 and 0x9c2450 or 0xe0486a) end
  local fx = 20 + d * 2 + floor(lean(cy - 3) + .5)
  look(fx - 6, cy - 5, d, mood, 0xffffff, 0x34122c) look(fx + 3, cy - 5, d, mood, 0xffffff, 0x34122c)
  if mood == "angry" then line(fx - 7, cy - 8, fx - 4, cy - 6, 0x6a1c34) line(fx + 6, cy - 8, fx + 3, cy - 6, 0x6a1c34) end
  if tongue > 0 then
    rect(fx - 4, cy + 2, fx + 4, cy + 4, 0x4a1030) dot(fx - 3, cy + 2, 0xffffff) dot(fx + 3, cy + 2, 0xffffff) dot(fx, cy + 2, 0xffffff)
    for i = 0, tongue do rect(fx - 1 + d * i / 4, cy + 4 + i, fx + 1 + d * i / 4, cy + 4 + i, i > tongue - 2 and 0xff9ab0 or 0xe0486a) end
  else
    for i = -4, 4 do dot(fx + i, cy + 2 + (i % 2 == 0 and 1 or 0), 0x4a1030) end
  end
  dot(14 + lean(cy - 6), cy - 7, 0xffffff) dot(13 + lean(cy - 6), cy - 6, 0xffffff)
  outline()
end

-- Boulder golem: ice or ember
local ICE = { ramp = { 0x223a7a, 0x30609e, 0x4a90c6, 0x7cc0e4, 0xb4e6f6, 0xf0fdff }, eye = 0xfff2a0, ink = 0x142250, crack = 0xe4fbff }
local COAL = { ramp = { 0x1c1424, 0x2e2030, 0x46303e, 0x64444a, 0x8c6054, 0xc08a68 }, eye = 0xfff0a0, ink = 0xd8341c, crack = 0xff8a28 }
local function golem(p, d, drop, left, right, mood, mouth)
  local R, cy = p.ramp, 23 + drop
  for _, x in ipairs({ 14, 26 }) do rock(x, 34, 4, 3, R, .3) end
  local function fist(hand, side)
    local hx, hy = 20 + side * 13 + hand[1], 28 + hand[2]
    for i = 1, 3 do local t = i / 4 ball(20 + side * 9 + (hx - 20 - side * 9) * t, cy - 3 + (hy - cy + 3) * t, 2, 2, R, -.1) end
    rock(hx, hy, 4.4, 4.4, R, side * .4)
    if p == COAL then line(hx - 1, hy - 2, hx + 1, hy + 1, p.crack) dot(hx + 1, hy + 2, 0xffd860) else dot(hx - 2, hy - 2, 0xffffff) end
  end
  if p == ICE then
    for _, c in ipairs({ { -7, 6 }, { 7, 5 }, { -3, 9 }, { 3, 8 } }) do for i = -3, c[2] do
      local half = 2 * min(1, (c[2] - i) / 4)
      for x = -floor(half + .5), floor(half + .5) do dot(20 + c[1] + x + c[1] * i / 22, cy - 9 - i, x < 0 and 0xf0fdff or x == 0 and 0xb4e6f6 or 0x4a90c6) end
    end end
  else
    for _, c in ipairs({ { -6, 6 }, { 6, 5 }, { 0, 11 }, { -3, 8 }, { 4, 9 } }) do for i = -2, c[2] do
      local half = 2.6 * (1 - i / (c[2] + 1))
      for x = -floor(half + .5), floor(half + .5) do dot(20 + c[1] + x - d * i * i / 40, cy - 9 - i, i < c[2] * .3 and 0xfff0a0 or i < c[2] * .65 and 0xffb030 or 0xf0561c) end
    end end
  end
  rock(20, cy, 11, 10.5, R, .5)
  if p == ICE then
    for x = 11, 29 do local y = cy - 9 + floor(((x - 20) / 6) ^ 2 + .5) rect(x, y, x, y + (x % 4 == 0 and 3 or x % 2 == 0 and 2 or 1), x < 24 and 0xffffff or 0xcfe8f8) end
    line(26, cy + 1, 23, cy + 7, p.crack) line(12, cy + 3, 15, cy + 7, 0x30609e)
  else
    line(12, cy - 4, 15, cy + 1, p.crack) line(15, cy + 1, 13, cy + 6, 0xffd860) line(28, cy - 5, 26, cy + 1, p.crack) line(26, cy + 1, 28, cy + 5, 0xd8341c)
    line(18, cy + 8, 23, cy + 7, p.crack) dot(15, cy + 1, 0xfff0a0) dot(26, cy + 1, 0xfff0a0)
  end
  local fx = 20 + d * 2
  rect(fx - 7, cy - 4, fx + 6, cy, R[1])
  look(fx - 6, cy - 3, d, mood, p.eye, mood and mood ~= "angry" and p.eye or p.ink) look(fx + 3, cy - 3, d, mood, p.eye, mood and mood ~= "angry" and p.eye or p.ink)
  if mouth then
    rect(fx - 3, cy + 3, fx + 3, cy + 5, p == COAL and 0xffb030 or R[1]) for _, i in ipairs({ -3, 0, 3 }) do dot(fx + i, cy + 3, R[5]) end
    if p == COAL then rect(fx - 1, cy + 4, fx + 1, cy + 4, 0xfff0a0) end
  else rect(fx - 3, cy + 3, fx + 3, cy + 3, p == COAL and 0xff8a28 or R[1]) end
  fist(left, -1) fist(right, 1)
  outline()
end

-- Scorpion, sideways; sink hides it under a sand mound
local SHELL = { 0x4a1c3c, 0x7a2c40, 0xb04a3c, 0xdc7a40, 0xf6b058, 0xffe49a }
local SAND = { 0x9a5a30, 0xc88640, 0xe6ae58, 0xf8d284 }
local function scorpion(d, step, tail, claw, sink, mood)
  local clip = img
  local function X(v) return 20 + d * v end
  local g = GROUND + sink
  -- tail: from the back, up and over
  local px_, py_ = -9, g - 6
  local path = tail == "strike" and { { -13, -11 }, { -12, -17 }, { -6, -21 }, { 1, -21 }, { 7, -18 } } or tail == "limp" and { { -13, -7 }, { -16, -5 }, { -17, -3 } }
    or tail == "high" and { { -13, -10 }, { -15, -16 }, { -13, -22 }, { -8, -25 }, { -4, -23 } } or { { -13, -10 }, { -15, -15 }, { -12, -20 }, { -7, -22 }, { -3, -19 } }
  for i, q in ipairs(path) do
    local a, b = q[1], g + q[2]
    ball(X((px_ + a) / 2), (py_ + b) / 2, 2, 2, SHELL, -.15) ball(X(a), b, 2.7 - i * .15, 2.7 - i * .15, SHELL)
    px_, py_ = a, b
  end
  line(X(px_ + 1), py_ + 1, X(px_ + 4), py_ + 3, 0xfff0c8) line(X(px_ + 1), py_ + 2, X(px_ + 3), py_ + 4, 0xb8f060)
  for i = 0, 3 do
    local x = -8 + i * 4
    local s = (i + step) % 2 == 0 and 1 or -1
    line(X(x), g - 5, X(x - 2 + s), g - 3, SHELL[3]) line(X(x - 2 + s), g - 3, X(x - 3 + s * 2), g, SHELL[2])
  end
  for i = 0, 2 do ball(X(-7 + i * 4.5), g - 7 - (i == 1 and 1 or 0), 4.4, 3.8, SHELL) end
  ball(X(6), g - 7, 5.5, 4.8, SHELL, .05)
  for i = 0, 1 do line(X(-5 + i * 4.5), g - 10, X(-5 + i * 4.5), g - 5, SHELL[2]) end
  for i, c in ipairs({ { 12, -4 - claw }, { 15, -9 - claw } }) do
    line(X(8), g - 5, X(c[1]), g + c[2], SHELL[3])
    ball(X(c[1] + 1), g + c[2], 3, 2.6, SHELL, .08)
    line(X(c[1] + 2), g + c[2], X(c[1] + 4), g + c[2], 0x2a0f2c)
  end
  look(X(7) - 1, g - 10, d, mood, 0xfff6c8, 0x2a0f2c)
  if mood == "angry" then line(X(5), g - 11, X(10), g - 10, SHELL[1]) end
  dot(X(6), g - 4, 0x4a1c3c) dot(X(8), g - 4, 0x4a1c3c)
  for y = GROUND + 1, N - 1 do for x = 0, N - 1 do img:drawPixel(x, y, 0) end end
  if sink > 0 then
    oval(20, GROUND, 10 + sink * .4, 3 + sink * .12, function(u, v) return v <= .15 and shade(SAND, .6 - u * .35 - v * .3) or nil end)
    for i = 0, 5 do dot(9 + i * 4.3, GROUND - 4 - (i * 3 + sink) % 4, i % 2 == 0 and SAND[4] or SAND[2]) end
  end
  outline()
end

-- Barrel cactus with a flower hat
local GREEN = { 0x14404a, 0x1c6452, 0x349054, 0x68b858, 0xa8dc70, 0xe4f8a8 }
local function cactus(d, lean, tall, puff, arms, mood, open)
  local rx = 8.5 + puff
  local cy = GROUND - tall / 2
  for _, s in ipairs({ -1, 1 }) do
    local ax, ay = 20 + s * (rx + 3), cy + 1 - arms * (s == d and 1 or .6)
    ball(20 + s * (rx + 1), cy + 3, 2.6, 2, GREEN, -.1) ball(ax, ay, 2.6, 4, GREEN) dot(ax + s * 3, ay - 2, 0xfff3dc) dot(ax, ay - 5, 0xfff3dc)
  end
  for y = GROUND - tall, GROUND do
    local v = (y - cy) / (tall / 2)
    local half = rx * sqrt(max(0, 1 - abs(v) ^ 3.4 * (v > 0 and .55 or 1)))
    local off = lean * (GROUND - y) / tall
    for x = floor(20 - half + .5), floor(20 + half + .5) do
      local u = (x - 20) / max(rx, 1)
      local rib = abs(sin(math.asin(max(-1, min(1, u))) * 3.4))
      dot(x + off, y, y == GROUND and GREEN[1] or shade(GREEN, .36 - u * .32 - v * .18 + rib * .22))
    end
  end
  for i, q in ipairs({ { -.7, -.3 }, { .75, -.1 }, { -.55, .65 }, { .5, .7 }, { 0, .85 } }) do dot(20 + q[1] * rx + lean * .5, cy + q[2] * tall / 2, 0xfff3dc) end
  local tx, ty = 20 + lean, GROUND - tall - 1
  for i = 0, 6 do local a = math.pi + i * math.pi / 6 oval(tx + cos(a) * 4, ty + sin(a) * 2.6, 1.9, 1.9, i < 3 and 0xffb4d0 or i < 5 and 0xf0709a or 0xb83c74) end
  oval(tx, ty, 1.8, 1.3, 0xffd35a)
  local fx, ey = floor(20 + lean * .6 + d * 2 + .5), floor(cy - tall * .16 + .5)
  look(fx - 5, ey, d, mood, 0xfff6e4, 0x122a30) look(fx + 3, ey, d, mood, 0xfff6e4, 0x122a30)
  if mood ~= "hurt" then line(fx - 6, ey - 2, fx - 3, ey - 1, GREEN[1]) line(fx + 6, ey - 2, fx + 3, ey - 1, GREEN[1]) end
  if open > 0 then oval(fx, ey + 6, 2 + open * .3, open * .6, 0x122a30) dot(fx, ey + 6 + open * .4, 0xe86a80)
  elseif puff > 1 then oval(fx, ey + 6, 1.5, 1.5, 0xfff3dc)
  else for i = -3, 3 do dot(fx + i, ey + 5 + (abs(i) == 3 and 1 or 0), 0x122a30) end end
  outline()
end

local function slimes(d) return {
  function() slime(d, 12, 17, 0, -d, "angry") end,
  function() slime(d, 12.5, 16, 0, -d * 2, "angry") end,
  function() slime(d, 13, 15, 0, -d, "angry") end,
  function() slime(d, 12.5, 16, 0, 0, "shut") end,
  function() slime(d, 15, 11, 0, d * 2, "angry") end,
  function() slime(d, 10, 20, 2, -d * 3, "angry", "open") end,
  function() slime(d, 11.5, 18, 1, -d * 2, "angry", "open") end,
  function() slime(d, 16, 10, 0, d * 3, "shut") end,
  function() slime(d, 14, 13, 0, d * 3, "hurt", "wavy") end,
} end
local function plants(d) return {
  function() plant(d, 0, 0, 0, 0, "angry", 0) end,
  function() plant(d, d, 0, 0, 0, "angry", 1) end,
  function() plant(d, d, 1, 0, 0, "angry", 0) end,
  function() plant(d, 0, 1, 0, 0, "shut", -1) end,
  function() plant(d, -d * 2, 1, 1, 0, "shut", 1) end,
  function() plant(d, -d * 3, 1, 1.6, 2, "angry", 1) end,
  function() plant(d, d * 3, 1, 0, 6, "angry", -1) end,
  function() plant(d, d * 2, 1, 0, 3, "angry", 0) end,
  function() plant(d, -d * 3, 3, 0, 3, "hurt", -1) end,
} end
local function lanterns(d) return {
  function() lantern(d, 0, 10, 0, "angry", 0) end,
  function() lantern(d, d, 10, .05, "angry", 0) end,
  function() lantern(d, d * 2, 10, .08, "angry", 0) end,
  function() lantern(d, 0, 10, 0, "shut", 0) end,
  function() lantern(d, -d * 3, 8, .15, "angry", 0) end,
  function() lantern(d, -d * 5, 8, .3, "angry", 2) end,
  function() lantern(d, d * 7, 10, .22, "angry", 7) end,
  function() lantern(d, d * 2, 9, -.2, "shut", 4) end,
  function() lantern(d, -d * 4, 8, -.25, "hurt", 5) end,
} end
local function golems(p) return function(d) return {
  function() golem(p, d, 0, { 0, 0 }, { 0, 0 }, "angry") end,
  function() golem(p, d, 1, { 0, 1 }, { 0, 1 }, "angry") end,
  function() golem(p, d, 1, { -1, 1 }, { 1, 1 }, "angry") end,
  function() golem(p, d, 0, { 0, 0 }, { 0, 0 }, "shut") end,
  function() golem(p, d, 1, { -1, -8 }, { 1, -8 }, "angry") end,
  function() golem(p, d, 0, { 1, -16 }, { -1, -16 }, "angry", true) end,
  function() golem(p, d, 3, { d > 0 and 5 or 1, 4 }, { d > 0 and -1 or -5, 4 }, "angry", true) end,
  function() golem(p, d, 3, { 0, 4 }, { 0, 4 }, "shut") end,
  function() golem(p, d, 2, { -1, 3 }, { 1, -3 }, "hurt", true) end,
} end end
local function scorpions(d) return {
  function() scorpion(d, 0, "up", 0, 0, "angry") end,
  function() scorpion(d, 1, "up", 1, 0, "angry") end,
  function() scorpion(d, 0, "high", 2, 0, "angry") end,
  function() scorpion(d, 0, "up", 0, 0, "shut") end,
  function() scorpion(d, 1, "high", 3, 7, "angry") end,
  function() scorpion(d, 0, "up", 0, 18, "shut") end,
  function() scorpion(d, 1, "strike", 4, 0, "angry") end,
  function() scorpion(d, 0, "strike", 0, 0, "shut") end,
  function() scorpion(d, 1, "limp", -1, 0, "hurt") end,
} end
local function cacti(d) return {
  function() cactus(d, 0, 23, 0, 0, "angry", 0) end,
  function() cactus(d, d, 22, .3, 1, "angry", 0) end,
  function() cactus(d, d, 21, .6, 1, "angry", 0) end,
  function() cactus(d, 0, 22, .3, 0, "shut", 0) end,
  function() cactus(d, -d * 2, 20, 1, 3, "shut", 0) end,
  function() cactus(d, -d * 3, 19, 2, 5, "angry", 0) end,
  function() cactus(d, d * 3, 24, -1, 2, "angry", 4) end,
  function() cactus(d, d * 2, 23, 0, 0, "angry", 2) end,
  function() cactus(d, -d * 3, 20, .6, -2, "hurt", 2) end,
} end
local cast = {
  { slimes, VIOLET }, { plants, SUN },
  { slimes, SAKURA }, { plants, CHERRY }, { lanterns },
  { slimes, FROST }, { plants, SNOW }, { golems(ICE) },
  { slimes, DUNE }, { cacti }, { scorpions },
  { slimes, MAGMA }, { plants, BLAZE }, { golems(COAL) },
}
local ROWS = #cast * 2
local sheet = Image(N * POSES, N * ROWS, ColorMode.RGB)
for r = 1, ROWS do
  local actor = cast[(r + 1) // 2]
  if actor[1] == slimes then GEL = actor[2] elseif actor[1] == plants then BLOOM = actor[2] end
  for c, f in ipairs(actor[1](r % 2 == 1 and 1 or -1)) do
    img = Image(N, N, ColorMode.RGB)
    f()
    sheet:drawImage(img, Point((c - 1) * N, (r - 1) * N))
  end
end
local spr = Sprite(N * POSES, N * ROWS, ColorMode.RGB)
spr.layers[1].name = "enemies"
spr:newCel(spr.layers[1], 1, sheet, Point(0, 0))
spr:saveAs(root .. "/art/source/enemies.aseprite")
spr:saveCopyAs(root .. "/art/combat/enemies.png")

-- What they throw: petal, ice shard, cactus spine, ember
local shots = {
  function() for i = 0, 1 do oval(18 + i * 4, 20, 2.6, 4.2, function(u, v) return u + v < -.3 and 0xfff0f0 or u + v > .6 and 0xd8649a or 0xffa8c4 end) end dot(20, 24, 0xa03c74) end,
  function() for i = -6, 6 do local h = 2.6 * (1 - abs(i) / 7) for j = -floor(h + .5), floor(h + .5) do dot(20 + i, 20 + j, j < 0 and 0xf0fdff or j == 0 and 0xa8e4f6 or 0x4796cc) end end end,
  function() for i = -6, 6 do local h = i < 0 and 1.6 or 1.6 * (1 - i / 7) for j = -floor(h + .5), floor(h + .5) do dot(20 + i, 20 + j, i < -4 and 0x349054 or j < 0 and 0xffffff or j == 0 and 0xffeec0 or 0xd8a060) end end end,
  function() oval(20, 20, 4.8, 4.8, function(u, v) local k = u * u + v * v return k < .2 and 0xfffbd0 or k < .55 and 0xffc040 or 0xf0561c end) dot(15, 16, 0xffb030) dot(25, 17, 0xffb030) dot(19, 13, 0xf0561c) end,
}
local strip = Image(N * #shots, N, ColorMode.RGB)
for c, f in ipairs(shots) do
  img = Image(N, N, ColorMode.RGB)
  f() outline()
  strip:drawImage(img, Point((c - 1) * N, 0))
end
strip:saveAs(root .. "/art/combat/enemy_shots.png")
