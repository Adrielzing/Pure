local root = app.params["root"]
local W, H = 32, 40
local pal = {
  -- hair
  ["1"] = 0x3b1a34, ["2"] = 0x6d2c35, ["3"] = 0x8f4a38, ["4"] = 0xbf7642, ["5"] = 0xecbc72,
  -- skin
  a = 0x9c4a55, b = 0xdb8b69, c = 0xf8c799, d = 0xffe6c0, E = 0x2a1534, w = 0xffffff, m = 0xb5505a,
  -- cream tunic
  e = 0x8d6470, f = 0xcda27f, g = 0xf4dcb0, h = 0xfff6da,
  -- teal cape
  o = 0x142c50, p = 0x175a70, q = 0x209089, r = 0x52c9a0, s = 0xa9f0bd,
  -- scarf
  k = 0x781b42, l = 0xc7303f, R = 0xf5654a, x = 0xffa56c,
  -- navy sleeves
  n = 0x25204f, N = 0x3d488e, M = 0x6b8ad0,
  -- trousers
  y = 0x2c1f40, z = 0x4f3b62, Z = 0x7b5f84,
  -- boots, belt, gold
  K = 0x3d1a2d, L = 0x773a30, O = 0xb66d3c, P = 0xe8a95a, B = 0x6b2f2c, G = 0xe9a93c, F = 0xfff09a,
  -- glowing parts: make_glow looks for these exact values
  V = 0x5ff2e4, v = 0x2fb4c8, U = 0x6b48a0, u = 0x452c74, Y = 0xffd35a, A = 0xffa62e,
  J = 0xe2453f, j = 0x9c2434, I = 0x3f7fe8, i = 0x2348a0
}
local EXACT = "VvUuAJjIiEw"
local px = app.pixelColor
local function col(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local fixed = {}
for ch in EXACT:gmatch(".") do fixed[col(pal[ch])] = true end
local img
local HAND, SHADE = "c", "b"
local PART
local function round(v) return math.floor(v + .5) end
local function dot(X, Y, ch)
  X, Y = round(X), round(Y)
  if X >= 0 and Y >= 0 and X < W and Y < H then img:drawPixel(X, Y, col(pal[ch])) end
end
local function row(x1, x2, Y, ch) for X = round(x1), round(x2) do dot(X, Y, ch) end end
local function rect(x1, y1, x2, y2, ch) for Y = y1, y2 do row(x1, x2, Y, ch) end end
local function map(x0, y0, rows)
  local width = #rows[1]
  for j, line in ipairs(rows) do
    assert(#line == width, "bad row " .. j .. ": " .. line)
    for i = 1, #line do
      local ch = line:sub(i, i)
      if ch ~= "." then dot(x0 + i - 1, y0 + j - 1, ch) end
    end
  end
end
-- ramp = light, mid, dark across the limb
local function limb(x1, y1, x2, y2, w, ramp)
  local n = math.max(math.abs(x2 - x1), math.abs(y2 - y1), 1)
  for i = 0, n do
    local X, Y = round(x1 + (x2 - x1) * i / n), round(y1 + (y2 - y1) * i / n)
    for k = 0, w - 1 do dot(X + k, Y, k == 0 and ramp[1] or k == w - 1 and ramp[3] or ramp[2]) end
  end
end
local SLEEVE = { "M", "N", "n" }
local BACK_SLEEVE = { "N", "n", "n" }

local function blend(v, r, g, b, t)
  return px.rgba(round(px.rgbaR(v) + (r - px.rgbaR(v)) * t), round(px.rgbaG(v) + (g - px.rgbaG(v)) * t), round(px.rgbaB(v) + (b - px.rgbaB(v)) * t), 255)
end
local function solid(src, X, Y) return X >= 0 and Y >= 0 and X < W and Y < H and px.rgbaA(src:getPixel(X, Y)) > 0 end

-- warm rim from the upper left, violet shade on the lower right, then a coloured outline
local function finish()
  local src = img:clone()
  for Y = 0, H - 1 do for X = 0, W - 1 do
    local v = src:getPixel(X, Y)
    if px.rgbaA(v) > 0 and not fixed[v] then
      if not solid(src, X, Y - 1) or not solid(src, X - 1, Y) then img:drawPixel(X, Y, blend(v, 255, 232, 170, .2))
      elseif not solid(src, X + 1, Y) or not solid(src, X, Y + 1) then img:drawPixel(X, Y, blend(v, 62, 24, 92, .28)) end
    end
  end end
  if PART then return end
  for Y = 0, H - 1 do for X = 0, W - 1 do
    if not solid(src, X, Y) then
      for _, d in ipairs({ { 0, 1 }, { -1, 0 }, { 1, 0 }, { 0, -1 } }) do
        if solid(src, X + d[1], Y + d[2]) then
          local v = src:getPixel(X + d[1], Y + d[2])
          img:drawPixel(X, Y, px.rgba(px.rgbaR(v) * 24 // 100 + 14, px.rgbaG(v) * 16 // 100 + 6, px.rgbaB(v) * 24 // 100 + 30, 255))
          break
        end
      end
    end
  end end
end

local head = {
  down = {
    "...34.3443.2..",
    "..345544333322",
    ".3455443343322",
    "34554334333322",
    "34543343333221",
    "34433433b33221",
    "3433b43cb33221",
    "343bc3dcc3b321",
    "23b2ccdcc2b21.",
    "22bEwcdcAEb21.",
    ".2bEcccccEb1..",
    "..bccccdccb...",
    "...bccaccb....",
    "....abcba.....",
  },
  up = {
    "...34.3443.2..",
    "..345544333322",
    ".3455544333222",
    "34554443333221",
    "35543344333221",
    "34533443433221",
    "34433433433221",
    "34323433423211",
    "23323432423211",
    "2332343242221.",
    ".232233232121.",
    ".2.2232.2121..",
    "...2122.121...",
    "....1abba1....",
  },
  side = {
    "..344.3432....",
    ".345544333322.",
    "34555443333322",
    "34554433433332",
    "34543343333322",
    "34433433343b3.",
    "243343333bccd.",
    "2334333bb2cc2.",
    "1233432bcccEd.",
    "1123322bccwEdc",
    ".122221abcccc.",
    "..12.11.bbccm.",
    ".....1..abbb..",
    "........abb...",
  },
}
local HX, HY = 9, 2

local torso = {
  down = {
    ".hgghgggf.",
    "hggghggggf",
    "hghgeggfgf",
    ".hgheggff.",
    ".hggegggf.",
    ".gggeggff.",
    ".BBBFGBBB.",
    ".hggegggf.",
    "hggfegggff",
    "hggfefggff",
    "GGff..ffGG",
  },
  side = {
    ".fghhg..",
    "ffghhgg.",
    "efgghggh",
    "efgghggg",
    "effgggg.",
    "effgggg.",
    ".BBBBFG.",
    "effgghg.",
    "effggggh",
    "efffgggh",
    "GGfffGGG",
  },
}

-- one horizontal slice of cloth with folds that drift with the walk cycle
local function cloth(x1, x2, Y, t, phase, inside)
  x1, x2 = round(x1), round(x2)
  for X = x1, x2 do
    local u = (X - x1) / math.max(x2 - x1, 1)
    local fold = math.sin(u * 9 + phase + t * 1.6)
    local tone = 2.7 - u * 1.5 + fold * (.35 + t * .75) - t * .45
    if inside then tone = tone - 1.3 end
    dot(X, Y, tone > 3 and "s" or tone > 2.1 and "r" or tone > 1.1 and "q" or tone > .2 and "p" or "o")
  end
end

local function boot(X, fy, dark)
  local c = dark and { "L", "K", "K", "K" } or { "P", "O", "L", "K" }
  row(X, X + 2, fy - 5, c[1])
  rect(X, fy - 4, X + 2, fy - 1, c[2])
  rect(X + 2, fy - 4, X + 2, fy - 1, c[3])
  row(X, X + 2, fy, c[4])
end
local function side_boot(X, fy, dark)
  local c = dark and { "L", "K", "K", "K" } or { "P", "O", "L", "K" }
  row(X - 1, X + 3, fy - 5, c[1])
  rect(X, fy - 4, X + 2, fy - 1, c[2])
  rect(X, fy - 4, X, fy - 1, c[3])
  row(X + 2, X + 4, fy - 1, c[2])
  dot(X + 4, fy - 1, c[1])
  row(X, X + 5, fy, c[4])
end

local function hand(X, Y) rect(X, Y, X + 2, Y + 1, HAND) dot(X + 2, Y + 1, SHADE) dot(X + 1, Y + 2, SHADE) end
local function glove(X, Y)
  row(X, X + 2, Y, "Y")
  rect(X, Y + 1, X + 2, Y + 4, "U")
  rect(X + 2, Y + 2, X + 2, Y + 4, "u")
  rect(X, Y + 2, X + 1, Y + 3, "V")
  dot(X + 1, Y + 3, "v")
end

local function scarf_tail(X, Y, len, phase, speed)
  for j = 0, len do
    local drop = speed > 0 and j * .22 or j * .85
    local wave = math.sin(phase - j * .75) * (speed > 0 and 1.3 or .5) * j / len
    local y0 = Y + drop + wave
    dot(X - j, y0, j % 4 == 1 and "x" or "R")
    dot(X - j, y0 + 1, "l")
    if j > 1 then dot(X - j, y0 + 2, "k") end
  end
end

-- PART exports body, scarf and head apart: the game simulates the cape and the hair locks between them
local function closes(part)
  if PART == part then finish() return true end
  if PART then img = Image(W, H, ColorMode.RGB) end
end

-- Run cycle, 8 frames. Each leg: foot x and lift, knee x and y, boot (1 flat, 2 on the toes, 3 kicked back). The far leg is 4 frames later.
local STRIDE = {
  { 5, 0, 4, 30, 1 }, { 1, 0, 3, 31, 1 }, { -4, 0, 0, 31, 2 }, { -8, 2, -3, 31, 2 },
  { -8, 6, -2, 31, 3 }, { -5, 7, 3, 31, 3 }, { 3, 6, 6, 28, 1 }, { 8, 3, 6, 28, 1 },
}
local RUN_BOB = { 0, -1, 1, 2 }
local function slanted(x0, y0, rows, lean)
  for j, line in ipairs(rows) do map(x0 + round(lean * (1 - (j - 1) / (#rows - 1))), y0 + j - 1, { line }) end
end
local function run_boot(X, fy, kind, dark)
  local c = dark and { "L", "K", "K", "K" } or { "P", "O", "L", "K" }
  if kind == 1 then side_boot(X, fy, dark)
  elseif kind == 2 then
    limb(X, fy - 5, X + 1, fy - 2, 3, { c[3], c[2], c[2] })
    row(X, X + 3, fy - 5, c[1])
    row(X + 1, X + 4, fy - 1, c[2]) row(X + 2, X + 5, fy, c[4])
  else
    rect(X, fy - 5, X + 2, fy - 3, c[2])
    rect(X + 3, fy - 5, X + 3, fy - 3, c[1])
    rect(X - 1, fy - 5, X - 1, fy - 1, c[2])
    rect(X - 2, fy - 5, X - 2, fy, c[4])
  end
end
local function run_side(k, by, hem, ph)
  local function leg(at, dark)
    local p = STRIDE[at % 8 + 1]
    local ramp = dark and { "y", "y", "y" } or { "z", "Z", "z" }
    local fy = 36 - p[2]
    local rise = by - 16
    limb(14, 26 + rise, 14 + p[3], p[4] + rise, 4, { ramp[1], ramp[2], ramp[2], ramp[3] })
    limb(14 + p[3], p[4] + rise, 14 + p[1] + (p[5] == 3 and 2 or 0), fy - (p[5] == 3 and 3 or 5), 3, ramp)
    run_boot(14 + p[1], fy, p[5], dark)
  end
  leg(k + 4, true)
  for Y = by + 1, PART and 0 or hem - 5 do
    local t = (Y - by) / (hem - 5 - by)
    local flow = 11 + math.sin(ph * 2 - t * 3.2) * 1.4
    local x1, x2 = 13.5 - flow * t, 16.5 - 6 * t
    if Y == hem - 5 then row(x1, x2, Y, "G") dot(x1, Y, "F") else cloth(x1, x2, Y, t, ph) end
  end
  leg(k, false)
  slanted(12, by + 1, torso.side, 3)
  -- the near arm, bent at the elbow, goes against the near leg
  local c = -math.cos(ph)
  local ex, ey = round(14 + c * 4), by + 7 - round(math.abs(c))
  local X, Y = round(16 + c * 6), round(by + 6.5 - c * 2.5)
  limb(16, by + 3, ex, ey, 3, SLEEVE)
  limb(ex, ey, X, Y + 1, 3, SLEEVE)
  glove(X, Y)
  for j = 0, 3 do cloth(13 - (j > 1 and 1 or 0), 18 + (j > 0 and 1 or 0) - (j == 3 and 2 or 0), by + 1 + j, .1, 0) end
  dot(19, by + 1, "F") dot(19, by + 2, "G")
end
local FRONT_LIFT = { 0, 0, 0, 3, 7, 8, 8, 4 }
local function run_front(k, by, back)
  local function leg(X, at, right)
    local lift = FRONT_LIFT[at % 8 + 1]
    local fy = 36 - lift
    local behind = at % 8 == 4 or at % 8 == 5
    local top = 26 + by - 16
    rect(X, top, X + 2, fy - 4, "z") rect(X, top, X, fy - 4, right and "z" or "Z") rect(X + 2, top, X + 2, fy - 4, "y")
    if behind and back then
      rect(X, fy - 5, X + 2, fy, "K") rect(X, fy - 4, X + 1, fy - 3, "B") dot(X + 1, fy - 1, "B") row(X, X + 2, fy - 6, "O")
    elseif behind then boot(X, fy, true)
    else
      if not back and lift > 3 then rect(X, top + 1, X + 2, top + 2, "Z") end
      boot(X, fy, false)
    end
  end
  leg(12, k, false) leg(17, k + 4, true)
end

local function draw(dir, walk, k, touch, act, run)
  img = Image(W, H, ColorMode.RGB)
  local ph = walk and (k / 6) * math.pi * 2 or 0
  local bob = (walk and k % 3 == 1) and 1 or 0
  local breathe = (not walk and not touch and k == 1) and 1 or 0
  local by = 16 - bob
  local hy = HY - bob + breathe
  local sw = walk and math.sin(ph) or 0
  local hem = 33 - bob
  if run then
    ph = k / 8 * math.pi * 2
    bob = RUN_BOB[k % 4 + 1]
    by, hy, sw, hem = 16 - bob, HY - bob + (dir == "side" and 0 or 1), math.sin(ph), 33 - bob
  end
  -- how far each arm is swung forward, from 0 to 1
  local fl, fr = run and (1 - math.cos(ph)) / 2 or 0, run and (1 + math.cos(ph)) / 2 or 0
  local lean = run and dir == "side" and 2 or 0

  if dir == "side" and run then
    run_side(k, by, hem, ph)
    if closes("base") then return img end
    scarf_tail(13, by - 1, 10, ph * 2, 1)
    map(13, by - 2, { ".kllRRxR.", "klRRRRxxR", ".kllllRR." })
  elseif dir == "side" then
    local function leg(phase, dark)
      local fx = walk and math.cos(phase) * 5.5 or (dark and 1.5 or -.5)
      local lift = walk and math.max(0, -math.sin(phase)) * 3.2 or 0
      local fy, X = 36 - round(lift), round(14 + fx)
      limb(14, 26 - bob, X, fy - 5, 3, dark and { "y", "y", "y" } or { "z", "Z", "z" })
      side_boot(X, fy, dark)
    end
    if act == "hit" or act == "wind" then limb(15, by + 3, act == "hit" and 20 or 18, by + (act == "hit" and 6 or 8), 3, BACK_SLEEVE) end
    leg(ph + math.pi, true)
    for Y = by + 1, PART and 0 or hem do
      local t = (Y - by) / (hem - by)
      local flow = walk and 7 + math.sin(ph * 2 - t * 3.2) * 1.4 or 3 + breathe * .7
      local x1 = 11.5 - flow * t ^ 1.25
      local x2 = 14.5 - (walk and 4 or 1.2) * t
      if Y == hem then row(x1, x2, Y, "G") dot(x1, Y, "F") else cloth(x1, x2, Y, t, ph) end
    end
    leg(ph, false)
    map(12, by + 1, torso.side)
    if touch then
      limb(14, by + 3, 20, by + 5, 3, SLEEVE)
      rect(15, by + 3, 21, by + 3, "M") rect(15, by + 4, 21, by + 5, "N") rect(15, by + 6, 21, by + 6, "n")
      rect(22, by + 2, 22, by + 7, "Y")
      rect(23, by + 2, 26, by + 6, "U") rect(23, by + 6, 26, by + 6, "u")
      rect(24, by + 3, 25, by + 4, "V") dot(25, by + 4, "v")
      dot(27, by + 3 + k, "U") dot(28, by + 3 + k, "U") dot(27, by + 5, "U") dot(27, by + 2, "U")
    elseif act == "wind" then
      limb(15, by + 4, 22, by, 3, SLEEVE) hand(24, by - 2)
    elseif act == "hit" then
      limb(14, by + 3, 21, by + 6, 3, SLEEVE) hand(23, by + 6)
    else
      local ax = walk and -math.cos(ph) * 4.5 or .5
      local X, Y = round(13.5 + ax), by + 9 - round(math.abs(ax) / 3)
      limb(14, by + 3, X, Y, 3, SLEEVE)
      glove(X, Y)
    end
    -- mantle over the shoulder
    for j = 0, 3 do cloth(11 - (j > 1 and 1 or 0), 16 + (j > 0 and 1 or 0) - (j == 3 and 2 or 0), by + 1 + j, .1, 0) end
    dot(17, by + 1, "F") dot(17, by + 2, "G")
    if closes("base") then return img end
    scarf_tail(11, by - 1, walk and 9 or 7, ph * 2 + breathe * 1.5, walk and 1 or 0)
    map(11, by - 2, { ".kllRRxR.", "klRRRRxxR", ".kllllRR." })
  else
    local back = dir == "up"
    local la, lb = walk and math.max(0, sw) * 3.2 or 0, walk and math.max(0, -sw) * 3.2 or 0
    local function leg(X, lift, right)
      local fy = 36 - round(lift)
      rect(X, 26 - bob, X + 2, fy - 5, "z")
      rect(X, 26 - bob, X, fy - 5, right and "z" or "Z")
      rect(X + 2, 26 - bob, X + 2, fy - 5, "y")
      boot(X, fy, false)
    end
    local sway = sw * 1.8
    if not back then
      for Y = by + 3, PART and 0 or hem do
        local t = (Y - by) / (hem - by)
        local o, g = sway * t, 3.6 * t ^ .8 + breathe * t * .5
        if Y == hem then
          row(9.5 - g + o, 21.5 + g + o, Y, "G")
        else cloth(9.5 - g + o, 21.5 + g + o, Y, t, sw * 1.4, true) end
        local edge = Y == hem and "F" or "q"
        dot(9.5 - g + o, Y, Y == hem and "F" or "r") dot(10.5 - g + o, Y, edge)
      end
    end
    if run then run_front(k, by, back) else
      leg(12, la, false)
      leg(17, lb, true)
    end
    local a1 = round(sw * 2)
    local function arm(X, d, right)
      limb(X, by + 3, X + (right and .6 or -.6), by + 8 + d, 3, right and { "N", "N", "n" } or SLEEVE)
      hand(X + (right and 1 or -1), by + 9 + d)
    end
    if back then
      if act == "wind" then limb(9, by + 4, 5, by - 1, 3, SLEEVE) hand(3, by - 4)
      elseif act == "hit" then limb(9, by + 4, 6, by - 3, 3, SLEEVE) hand(5, by - 6)
      elseif run then
        limb(8, by + 3, 7 + fl, by + 6, 3, SLEEVE) limb(7 + fl, by + 6, 7 + fl, by + 9 - round(fl * 4), 3, SLEEVE)
        hand(7 + round(fl), by + 9 - round(fl * 4))
      else arm(8, a1, false) end
      if touch then
        limb(20, by + 4, 24, by, 3, SLEEVE)
        glove(25, by - 5) dot(25, by - 6, "U") dot(27, by - 6 - k, "U") dot(28, by - 4, "U")
      else
        local low = run and 7 - round(fr * 4) or 7 - a1
        limb(21, by + 3, 21, by + math.max(low, 4), 3, { "N", "N", "n" }) glove(21, by + low)
      end
      for Y = by + 1, PART and 0 or hem do
        local t = (Y - by) / (hem - by)
        local o, g = sway * t, 3.2 * t ^ .8 + breathe * t * .5
        if Y == by + 1 then g = -1 end
        if Y == hem then row(10.5 - g + o, 20.5 + g + o, Y, "G") row(10.5 - g + o, 13 + o, Y, "F")
        else cloth(10.5 - g + o, 20.5 + g + o, Y, t, sw * 1.4) end
      end
    else
      map(11, by + 1, torso.down)
      if act == "wind" then limb(20, by + 3, 24, by - 1, 3, SLEEVE) hand(25, by - 4)
      elseif act == "hit" then limb(19, by + 3, 15, by + 8, 3, SLEEVE) hand(14, by + 9)
      elseif run then
        limb(20, by + 3, 21, by + 6, 3, { "N", "N", "n" }) limb(21, by + 6, 21 - fr * 2, by + 9 - round(fr * 4), 3, { "N", "N", "n" })
        hand(21 - round(fr * 2), by + 9 - round(fr * 4))
      else arm(20, -a1, true) end
      if touch then
        limb(9, by + 3, 11, by + 6, 3, SLEEVE)
        row(11, 16, by + 6, "Y")
        rect(11, by + 7, 16, by + 11, "U") rect(16, by + 8, 16, by + 11, "u")
        rect(13, by + 8, 14, by + 9, "V") dot(14, by + 10, "v") dot(12, by + 8, "V") dot(15, by + 8, "v")
        dot(11, by + 12, "U") dot(13, by + 12 + k, "U") dot(13, by + 12, "U") dot(15, by + 12, "U")
      else
        if run then
          limb(9, by + 3, 8, by + 6, 3, SLEEVE) limb(8, by + 6, 8 + fl * 2, by + 7 - round(fl * 3), 3, SLEEVE)
          glove(8 + round(fl * 2), by + 7 - round(fl * 3))
        else limb(9, by + 3, 8.4, by + 7 + a1, 3, SLEEVE) glove(8, by + 7 + a1) end
      end
      -- mantle: two cloth lapels held by a gold clasp
      map(9, by, {
        "..rqq....qqp..",
        ".srqqp..qqqpp.",
        "srqqp....qqppo",
        "rqqp......qppo",
        "qpp........poo",
      })
      dot(13, by + 2, "F") dot(18, by + 2, "G")
    end
    if closes("base") then return img end
    map(11, by - 2, { ".lRRRRRRl.", "lRxxRRRRlk", ".klllllkk." })
    if back then
      for j = 0, 6 do
        local o = round(math.sin(ph * 2 - j * .7) * (walk and 1 or .3) * j / 6)
        row(17 + o, 18 + o, by + 1 + j, j > 4 and "l" or "R") dot(19 + o, by + 1 + j, "k")
      end
    else
      for j = 0, 5 do
        local o = round(math.sin(ph * 2 - j * .7) * (walk and .8 or .2) * j / 5)
        dot(12 + o, by + 1 + j, j < 2 and "x" or "R") dot(13 + o, by + 1 + j, "l")
      end
      dot(13, by + 7, "k")
    end
  end
  if closes("scarf") then return img end
  map(HX + (lean > 0 and 3 or 0), hy, head[dir])
  finish()
  return img
end

local function export(suffix)
local spr = Sprite(W, H, ColorMode.RGB)
spr.layers[1].name = "traveler"
local n = 0
for _, dir in ipairs({ "down", "up", "side" }) do
  local first = n + 1
  for k = 0, 20 do
    n = n + 1
    if n > 1 then spr:newEmptyFrame(n) end
    local walk, touch = k >= 2 and k <= 7, k == 8 or k == 9 or (k == 12 and dir ~= "up")
    local act = k == 10 and "wind" or k == 11 and "hit" or nil
    spr:newCel(spr.layers[1], n, draw(dir, walk, k > 12 and k - 13 or touch and k % 2 or walk and k - 2 or k < 2 and k or 0, touch, act, k > 12), Point(0, 0))
    spr.frames[n].duration = k > 12 and .06 or walk and .1 or .5
  end
  local a = spr:newTag(first, first + 1) a.name = "idle_" .. dir
  local b = spr:newTag(first + 2, first + 7) b.name = "walk_" .. dir
  local c = spr:newTag(first + 8, first + 9) c.name = "touch_" .. dir
  local d = spr:newTag(first + 10, first + 11) d.name = "attack_" .. dir
  local e = spr:newTag(first + 12, first + 12) e.name = "guard_" .. dir
  local f = spr:newTag(first + 13, first + 20) f.name = "run_" .. dir
end
spr:saveAs(root .. "/art/source/traveler" .. suffix .. ".aseprite")
app.command.ExportSpriteSheet { ui = false, askOverwrite = false, type = SpriteSheetType.ROWS, columns = 21, textureFilename = root .. "/art/characters/traveler" .. suffix .. ".png" }

local sheet = Image { fromFile = root .. "/art/characters/traveler" .. suffix .. ".png" }
local glow = Image(sheet.width, sheet.height, ColorMode.RGB)
for y = 0, sheet.height - 1 do for x = 0, sheet.width - 1 do
  local v = sheet:getPixel(x, y)
  local lit = v == col(pal.V) or v == col(pal.v) or v == col(pal.A) or v == col(pal.J) or v == col(pal.I)
  glow:drawPixel(x, y, lit and v or (v == col(pal.U) and px.rgba(28, 14, 52, 255) or px.rgba(0, 0, 0, 255)))
end end
glow:saveAs(root .. "/art/characters/traveler" .. suffix .. "_glow.png")
end

export("")
HAND, SHADE = "J", "j"
export("_north")
HAND, SHADE = "I", "i"
export("_south")

local function lit(v)
  for _, k in ipairs({ "V", "v", "A", "J", "I" }) do if v == col(pal[k]) then return v end end
  return v == col(pal.U) and px.rgba(28, 14, 52, 255) or px.rgba(0, 0, 0, 255)
end
local function layer(name, part)
  PART = part
  local sheet, glow = Image(W * 21, H * 3, ColorMode.RGB), Image(W * 21, H * 3, ColorMode.RGB)
  for r, dir in ipairs({ "down", "up", "side" }) do for k = 0, 20 do
    local walk, touch = k >= 2 and k <= 7, k == 8 or k == 9 or (k == 12 and dir ~= "up")
    local act = k == 10 and "wind" or k == 11 and "hit" or nil
    local cell = draw(dir, walk, k > 12 and k - 13 or touch and k % 2 or walk and k - 2 or k < 2 and k or 0, touch, act, k > 12)
    for y = 0, H - 1 do for x = 0, W - 1 do
      local v = cell:getPixel(x, y)
      if px.rgbaA(v) > 0 then
        sheet:drawPixel(k * W + x, (r - 1) * H + y, v)
        glow:drawPixel(k * W + x, (r - 1) * H + y, lit(v))
      end
    end end
  end end
  sheet:saveAs(root .. "/art/characters/layers/" .. name .. ".png")
  glow:saveAs(root .. "/art/characters/layers/" .. name .. "_glow.png")
end
for suffix, hand in pairs({ [""] = { "c", "b" }, _north = { "J", "j" }, _south = { "I", "i" } }) do
  HAND, SHADE = hand[1], hand[2]
  layer("base" .. suffix, "base")
end
layer("scarf", "scarf")
layer("head", "head")
