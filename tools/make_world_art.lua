local root = app.params["root"]
local px = app.pixelColor
math.randomseed(77)
local rnd, floor, sin = math.random, math.floor, math.sin
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local function save(img, folder, name)
  local spr = Sprite(img.width, img.height, ColorMode.RGB)
  spr:newCel(spr.layers[1], 1, img, Point(0, 0))
  spr:saveAs(root .. "/art/source/" .. name .. ".aseprite")
  spr:saveCopyAs(root .. "/art/" .. folder .. "/" .. name .. ".png")
  spr:close()
end
local function new(w, h) return Image(w, h, ColorMode.RGB) end
local function set(i, x, y, v) if x >= 0 and y >= 0 and x < i.width and y < i.height then i:drawPixel(x, y, rgb(v)) end end
local function wset(i, x, y, v) i:drawPixel(x % i.width, y % i.height, rgb(v)) end
local function box(i, x1, y1, x2, y2, v) for y = y1, y2 do for x = x1, x2 do set(i, x, y, v) end end end

local function noise(n, s)
  local g = {}
  for k = 0, s * s - 1 do g[k] = rnd() end
  return function(x, y)
    local u, v = x / n * s, y / n * s
    local a, b = floor(u), floor(v)
    local f, e = u - a, v - b
    f, e = f * f * (3 - 2 * f), e * e * (3 - 2 * e)
    local function q(i, j) return g[(i % s) + (j % s) * s] end
    return (q(a, b) * (1 - f) + q(a + 1, b) * f) * (1 - e) + (q(a, b + 1) * (1 - f) + q(a + 1, b + 1) * f) * e
  end
end

local function grass()
  local N = 96
  local i, a, b = new(N, N), noise(N, 6), noise(N, 16)
  local c = { 0x4c6b34, 0x5a7a39, 0x688a3f, 0x7b9a47 }
  for y = 0, N - 1 do for x = 0, N - 1 do
    local v = a(x, y) * .65 + b(x, y) * .35 + (rnd() - .5) * .10
    wset(i, x, y, c[v < .36 and 1 or v < .54 and 2 or v < .74 and 3 or 4])
  end end
  for _ = 1, 210 do
    local x, y = rnd(0, N - 1), rnd(0, N - 1)
    local d = rnd() < .5
    wset(i, x, y, 0x90ad52) wset(i, x, y + 1, 0x7b9a47) wset(i, x + (d and 1 or -1), y + 1, 0x86a34c) wset(i, x, y + 2, 0x3f5a30)
  end
  save(i, "tiles", "grass")
end

local function stones(name, N, count, cols, gap, squash)
  local i, pts = new(N, N), {}
  local n = floor(math.sqrt(count) + .5)
  for a = 0, n - 1 do for b = 0, n - 1 do
    pts[#pts + 1] = { (a + .5 + (b % 2) * .5 + (rnd() - .5) * .5) * N / n, (b + .5 + (rnd() - .5) * .4) * N / n, rnd(1, #cols) }
  end end
  for y = 0, N - 1 do for x = 0, N - 1 do
    local d1, d2, q, qx, qy = 1e9, 1e9, nil, 0, 0
    for _, p in ipairs(pts) do
      local dx = (x - p[1] + N / 2) % N - N / 2
      local dy = ((y - p[2] + N / 2) % N - N / 2) * squash
      local d = math.sqrt(dx * dx + dy * dy)
      if d < d1 then d2, d1, q, qx, qy = d1, d, p, dx, dy elseif d < d2 then d2 = d end
    end
    local e = d2 - d1
    local c = cols[q[3]]
    if e < gap then wset(i, x, y, rnd() < .15 and 0x55603a or 0x3c3436)
    elseif e < gap + 1.6 then wset(i, x, y, (qx + qy < 0) and c[3] or c[1])
    else wset(i, x, y, rnd() < .08 and c[1] or (qx + qy < -2.5 and rnd() < .35) and c[3] or c[2]) end
  end end
  save(i, "tiles", name)
end

local function bricks(name, N, bh, bw, cols, mortar)
  local i = new(N, N)
  for r = 0, N // bh - 1 do
    for b = 0, N // bw - 1 do
      local c = cols[rnd(1, #cols)]
      local ox = b * bw + (r % 2) * (bw // 2)
      for y = 0, bh - 1 do for x = 0, bw - 1 do
        local v = c[2]
        if y == bh - 1 or x == bw - 1 then v = mortar
        elseif y == 0 or x == 0 then v = c[3]
        elseif y == bh - 2 or x == bw - 2 then v = c[1]
        elseif rnd() < .09 then v = c[1] elseif rnd() < .05 then v = c[3] end
        wset(i, ox + x, r * bh + y, v)
      end end
    end
  end
  save(i, "tiles", name)
end

local function plaster()
  local N = 48
  local i, a = new(N, N), noise(N, 6)
  for y = 0, N - 1 do for x = 0, N - 1 do
    local v = a(x, y) + (rnd() - .5) * .16
    wset(i, x, y, v < .28 and 0xc2a47c or v < .72 and 0xd8be94 or 0xe6d0a8)
  end end
  for _ = 1, 7 do
    local x, y = rnd(0, N), rnd(0, N)
    for k = 0, rnd(3, 6) do wset(i, x + k, y + (k // 2), 0xa88a66) end
  end
  save(i, "tiles", "plaster")
end

local function planks(name, c)
  local N = 48
  local i = new(N, N)
  for p = 0, 5 do
    local cut, tone = rnd(0, N - 1), rnd(0, 1)
    for y = 0, 7 do for x = 0, N - 1 do
      local g = sin(x * .22 + p * 2 + sin(x * .07 + y) * 1.5 + y * 1.3)
      local v = g > .72 and c[1] or g < -.8 and c[3] or c[2]
      if tone == 1 and v == c[2] and (x + y * 3) % 7 == 0 then v = c[1] end
      if y == 0 then v = c[3] elseif y == 7 then v = c[4] end
      if x == cut then v = c[4] elseif (x == (cut + 2) % N or x == (cut - 2) % N) and (y == 2 or y == 5) then v = 0x2c1e1c end
      wset(i, x, p * 8 + y, v)
    end end
  end
  save(i, "tiles", name)
end

local function roof(name, c)
  local N = 48
  local i = new(N, N)
  for r = 0, 5 do for b = 0, 5 do
    local tone = rnd(1, 3)
    for y = 0, 7 do for x = 0, 7 do
      local d = math.abs(x - 3.5)
      local v = c[tone + 1]
      if y == 0 then v = c[1] elseif y == 1 then v = c[2] elseif y >= 6 and y - 6 >= 3.6 - d then v = c[1]
      elseif d > 3 then v = c[1] elseif y == 6 or (y == 5 and d > 1.5) then v = c[5] elseif x == 1 then v = c[4] end
      wset(i, b * 8 + (r % 2) * 4 + x, r * 8 + y, v)
    end end
  end end
  save(i, "tiles", name)
end

local function water()
  local N = 48
  local i, a = new(N, N), noise(N, 6)
  for y = 0, N - 1 do for x = 0, N - 1 do
    local v = sin((y + a(x, y) * 14) * math.pi * 2 / 12)
    wset(i, x, y, v > .93 and 0x9fd6cf or v > .6 and 0x4d9aa3 or v > -.4 and 0x357f91 or 0x2a6a80)
  end end
  save(i, "tiles", "water")
end

local function tree(name, c, W, H, seed)
  math.randomseed(seed)
  local i, cx = new(W, H), W / 2
  for y = H * 45 // 100, H - 1 do
    local t = (y - H * .45) / (H * .55)
    local w = 4 + (t > .8 and (t - .8) * 26 or 0)
    for x = floor(cx - w), floor(cx + w) do
      local u = (x - cx) / w
      local bark = (x * 3 + floor(y / 3) * 5 + rnd(0, 1)) % 7
      set(i, x, y, u > .5 and 0x3a2622 or u < -.55 and 0x8a5f3e or bark < 2 and 0x4a3028 or 0x6a452f)
    end
  end
  local blobs = {}
  for k = 1, 30 do
    local a, r = rnd() * math.pi * 2, math.sqrt(rnd())
    blobs[k] = { cx + math.cos(a) * r * W * .33, H * .35 + math.sin(a) * r * H * .23, W * (.12 + rnd() * .06) }
  end
  table.sort(blobs, function(p, q) return p[2] < q[2] end)
  table.insert(blobs, 1, { cx, H * .36, W * .30 })
  for n, b in ipairs(blobs) do
    for _ = 1, floor(b[3] * b[3] * 1.15) do
      local a, r = rnd() * math.pi * 2, math.sqrt(rnd()) * b[3]
      local x, y = floor(b[1] + math.cos(a) * r), floor(b[2] + math.sin(a) * r * .82)
      local l = (-math.cos(a) * .55 - math.sin(a) * .85) * r / b[3] + (rnd() - .5) * .55 - (y / H - .33) * 1.2
      local v = l > .75 and 5 or l > .3 and 4 or l > -.2 and 3 or l > -.6 and 2 or 1
      set(i, x, y, c[v]) set(i, x + 1, y, c[v]) set(i, x, y + 1, c[math.max(1, v - 1)])
      if rnd() < .4 then set(i, x - 1, y + 1, c[math.max(1, v - 1)]) end
    end
  end
  save(i, "props", name)
end

local function bush()
  local i = new(40, 28)
  local c = { 0x24402f, 0x335a35, 0x4a7a3c, 0x6c9a48, 0x9abf5e }
  for _, b in ipairs({ { 20, 15, 11 }, { 11, 18, 8 }, { 29, 18, 8 }, { 16, 12, 7 }, { 25, 13, 7 } }) do
    for _ = 1, b[3] * b[3] * 2 do
      local a, r = rnd() * 6.283, math.sqrt(rnd()) * b[3]
      local x, y = floor(b[1] + math.cos(a) * r), floor(b[2] + math.sin(a) * r * .85)
      local l = (-math.cos(a) * .5 - math.sin(a) * .9) * r / b[3] + (rnd() - .5) * .5
      if y < 27 then set(i, x, y, c[l > .65 and 5 or l > .25 and 4 or l > -.25 and 3 or l > -.6 and 2 or 1]) end
    end
  end
  for _ = 1, 9 do local x, y = rnd(8, 32), rnd(8, 20) set(i, x, y, 0xe8705a) set(i, x + 1, y, 0xc8453a) set(i, x, y - 1, 0xf6a98a) end
  save(i, "props", "bush")
end

local function tufts()
  local flowers = { false, false, 0xf2d15c, 0xe9e4f2, 0xd9708f }
  for n = 1, 5 do
    local i = new(16, 14)
    for b = 0, 7 do
      local x0, h, lean = 3 + b * 10 / 7, rnd(5, 10), (b - 3.5) * .45 + (rnd() - .5)
      for k = 0, h do
        set(i, floor(x0 + lean * (k / h) ^ 2 * 2 + .5), 13 - k, k > h * .7 and 0xa9c25e or k > h * .35 and 0x7b9a47 or 0x4c6b34)
      end
    end
    if flowers[n] then
      for _, p in ipairs({ { 4, 4 }, { 10, 3 }, { 7, 7 } }) do
        local x, y = p[1] + rnd(0, 1), p[2] + rnd(0, 1)
        set(i, x, y + 2, 0x5a7a39) set(i, x - 1, y, flowers[n]) set(i, x + 1, y, flowers[n]) set(i, x, y - 1, flowers[n]) set(i, x, y + 1, flowers[n]) set(i, x, y, 0xfff3c0)
      end
    end
    save(i, "props", "tuft_" .. n)
  end
end

local function fixtures()
  local d = new(28, 42)
  box(d, 0, 0, 27, 41, 0x4a3028) box(d, 3, 3, 24, 41, 0x7a4d30)
  for x = 3, 24 do if (x - 3) % 6 == 5 then box(d, x, 3, x, 41, 0x4a3028) elseif (x - 3) % 6 == 0 then box(d, x, 3, x, 41, 0xa06d42) end end
  box(d, 3, 9, 24, 11, 0x2f2a30) box(d, 3, 32, 24, 34, 0x2f2a30) box(d, 3, 9, 24, 9, 0x5a5560) box(d, 3, 32, 24, 32, 0x5a5560)
  box(d, 20, 20, 22, 23, 0xe9b949) set(d, 22, 23, 0xa87a2c)
  save(d, "props", "door")
  local w = new(24, 28)
  box(w, 0, 0, 23, 27, 0x4a3028) box(w, 1, 1, 22, 1, 0x8a5f3e) box(w, 3, 3, 20, 22, 0xffcf6e)
  for y = 3, 22 do for x = 3, 20 do
    local r = (x - 11) ^ 2 + (y - 14) ^ 2
    if r < 26 then set(w, x, y, 0xfff0b0) elseif r > 95 then set(w, x, y, 0xf0a648) end
  end end
  box(w, 11, 3, 12, 22, 0x5a3a2a) box(w, 3, 12, 20, 13, 0x5a3a2a) box(w, 0, 24, 23, 27, 0x7a4d30) box(w, 0, 24, 23, 24, 0xa06d42)
  save(w, "props", "window")
  local e = new(24, 28)
  for y = 0, 27 do for x = 0, 23 do local v = w:getPixel(x, y) if px.rgbaR(v) > 235 then e:drawPixel(x, y, v) else set(e, x, y, 0) end end end
  save(e, "props", "window_glow")
  local c = new(24, 24)
  box(c, 0, 0, 23, 23, 0x8a5f3e)
  for y = 3, 20 do for x = 3, 20 do set(c, x, y, (y % 6 == 2) and 0x4a3028 or (y % 6 == 3) and 0xa87a4c or 0x7a5034) end end
  for k = 3, 20 do for q = -1, 1 do set(c, k + q, 23 - k, 0x94683f) end set(c, k + 2, 23 - k, 0x4a3028) end
  box(c, 0, 0, 23, 0, 0xb5854f) box(c, 0, 23, 23, 23, 0x4a3028) box(c, 2, 2, 21, 2, 0x4a3028) box(c, 2, 2, 2, 21, 0x4a3028) box(c, 21, 2, 21, 21, 0xa87a4c) box(c, 2, 21, 21, 21, 0xa87a4c)
  for _, p in ipairs({ { 1, 1 }, { 22, 1 }, { 1, 22 }, { 22, 22 } }) do set(c, p[1], p[2], 0x2f2a30) end
  save(c, "props", "crate")
  local b = new(24, 28)
  for y = 1, 26 do
    local r = 8.5 + 2.5 * sin(math.pi * (y - 1) / 25)
    for x = floor(12 - r), floor(11 + r) do
      local u = (x - 11.5) / r
      local v = u < -.7 and 0x6a452f or u < -.25 and 0xa87a4c or u < .4 and 0x8a5f3e or u < .75 and 0x6a452f or 0x4a3028
      if (x % 5) == 0 then v = 0x563828 end
      if y == 6 or y == 7 or y == 20 or y == 21 then v = u < -.2 and 0x8d8a96 or u < .5 and 0x65626e or 0x3e3b46 end
      if y < 4 then v = (y == 1) and 0x4a3028 or (y == 3) and 0x4a3028 or 0xb5854f end
      set(b, x, y, v)
    end
  end
  save(b, "props", "barrel")
end

grass()
stones("cobble", 96, 100, { { 0x6f6660, 0x91857a, 0xb3a693 }, { 0x7a6a5e, 0xa08c78, 0xc2ad92 }, { 0x646066, 0x84808a, 0xa5a0a6 } }, 1.5, 1.15)
bricks("stone_wall", 48, 8, 16, { { 0x5c5660, 0x7a727a, 0x9b9296 }, { 0x665a5a, 0x877876, 0xa89a92 }, { 0x54525e, 0x706c78, 0x8f8a94 } }, 0x3a343c)
plaster()
planks("wood", { 0xa06d42, 0x855735, 0x6a452f, 0x40291f })
planks("wood_dark", { 0x6e4a34, 0x573828, 0x452c22, 0x2c1c18 })
roof("roof_red", { 0x4e2226, 0x8e3b34, 0xa8493a, 0xc4634a, 0x74302e })
roof("roof_blue", { 0x20304a, 0x3b5a7a, 0x476a8a, 0x6189a4, 0x2f4866 })
water()
tree("tree_green", { 0x1f3a30, 0x2f5736, 0x477a3b, 0x6f9e45, 0xa8c85c }, 112, 128, 5)
tree("tree_gold", { 0x5a2a24, 0x8e4428, 0xc26a2c, 0xe39a3c, 0xf8cf6a }, 104, 120, 9)
tree("tree_red", { 0x431f2c, 0x742b30, 0xa83e32, 0xd0603c, 0xf09a5a }, 96, 112, 21)
bush()
tufts()
fixtures()
