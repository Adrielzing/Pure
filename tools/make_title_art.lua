local root = app.params["root"]
local px = app.pixelColor
local function col(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end

local letters = {
  E = { "########", ".##...##", ".##....#", ".##..#..", ".#####..", ".##..#..", ".##.....", ".##....#", ".##...##", "########" },
  L = { "####....", ".##.....", ".##.....", ".##.....", ".##.....", ".##.....", ".##.....", ".##....#", ".##...##", "########" },
  O = { "..####..", ".##..##.", "##....##", "##....##", "##....##", "##....##", "##....##", "##....##", ".##..##.", "..####.." },
  J = { "..######", "....##..", "....##..", "....##..", "....##..", "....##..", "....##..", "##..##..", "##..##..", ".####..." },
  D = { "######..", ".##..##.", ".##...##", ".##...##", ".##...##", ".##...##", ".##...##", ".##...##", ".##..##.", "######.." },
  T = { "########", "##.##.##", "#..##..#", "...##...", "...##...", "...##...", "...##...", "...##...", "...##...", "..####.." },
  I = { "####", ".##.", ".##.", ".##.", ".##.", ".##.", ".##.", ".##.", ".##.", "####" },
  M = { "##......##", "###....###", "####..####", "##.####.##", "##..##..##", "##......##", "##......##", "##......##", "##......##", "###....###" },
  P = { "#######.", ".##...##", ".##...##", ".##...##", ".##...##", ".######.", ".##.....", ".##.....", ".##.....", "####...." },
  U = { "####.####", ".##...##.", ".##...##.", ".##...##.", ".##...##.", ".##...##.", ".##...##.", ".##...##.", "..##.##..", "...###..." },
  R = { "#######..", ".##...##.", ".##...##.", ".##...##.", ".######..", ".##.##...", ".##..##..", ".##..##..", ".##...##.", "####..###" },
}
local tones = { 0xfff6d0, 0xfff0b8, 0xffe58a, 0xffdc70, 0xffd35a, 0xffd35a, 0xf8c04c, 0xf0ac40, 0xe59a38, 0xd98832 }
local INK, SHADE = 0x1c1430, 0x0e081c

local function finish(img, name)
  local out = Image(img.width, img.height, ColorMode.RGB)
  local function solid(x, y) return x >= 0 and y >= 0 and x < img.width and y < img.height and px.rgbaA(img:getPixel(x, y)) > 0 end
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    if solid(x, y) then
      out:drawPixel(x, y, img:getPixel(x, y))
    else
      local near, below = false, false
      for dy = -1, 1 do for dx = -1, 1 do
        near = near or solid(x + dx, y + dy)
        below = below or solid(x + dx, y + dy - 1)
      end end
      if near then out:drawPixel(x, y, col(INK)) elseif below then out:drawPixel(x, y, col(SHADE)) end
    end
  end end
  out:saveAs(root .. "/art/ui/" .. name .. ".png")
end

local function write(lines, name)
  local width = 0
  for _, line in ipairs(lines) do
    local w = 0
    for i = 1, #line do
      local c = line:sub(i, i)
      w = w + (c == " " and 5 or #letters[c][1] + 1)
    end
    width = math.max(width, w)
  end
  local img = Image(width + 3, #lines * 14 + 2, ColorMode.RGB)
  for n, line in ipairs(lines) do
    local x0, y0 = 1, 1 + (n - 1) * 14
    for i = 1, #line do
      local c = line:sub(i, i)
      if c == " " then x0 = x0 + 5 else
        for y, row in ipairs(letters[c]) do
          for x = 1, #row do
            if row:sub(x, x) == "#" then img:drawPixel(x0 + x - 1, y0 + y - 1, col(tones[y])) end
          end
        end
        x0 = x0 + #letters[c][1] + 1
      end
    end
  end
  finish(img, name)
end

local eye = {
  G = 0xffd35a, g = 0xd98832, w = 0xfff0d8, s = 0xd8c0b0, C = 0x6ff5e8, c = 0x2fb4c8, K = 0x1c1430, W = 0xffffff,
}
local function draw(rows, img, x0)
  for y, row in ipairs(rows) do for x = 1, #row do
    local c = eye[row:sub(x, x)]
    if c then img:drawPixel(x0 + x, y, col(c)) end
  end end
end
local open = {
  ".......GGGGGGG.......",
  "....GGGwwwwwwwGGG....",
  "..GGwwwwCCCCCwwwwGG..",
  ".GwwwwwCCWKKCCwwwwwG.",
  "GwwwwwwCCKKKCCwwwwwwG",
  ".GsswwwcCKKKCcwwwssG.",
  "..ggsswwcccccwwssgg..",
  "....gggsssssssggg....",
  ".......ggggggg.......",
}
local half = {
  ".....................",
  ".....................",
  "....GGGGGGGGGGGGG....",
  "..GGGGGGGGGGGGGGGGG..",
  "GGwwwwwCCKKKCCwwwwwGG",
  ".GsswwwcCKKKCcwwwssG.",
  "..ggsswwcccccwwssgg..",
  "....gggsssssssggg....",
  ".......ggggggg.......",
}
local shut = {
  ".....................",
  ".....................",
  ".....................",
  ".....................",
  "G...................G",
  ".GG...............GG.",
  "..gGGG.........GGGg..",
  "....ggGGGGGGGGGgg....",
  ".......ggggggg.......",
}
local strip = Image(24 * 3, 12, ColorMode.RGB)
for i, rows in ipairs({ open, half, shut }) do draw(rows, strip, (i - 1) * 24) end
finish(strip, "title_eye")
write({ "PURE" }, "title")

local mark = Image(9, 9, ColorMode.RGB)
for y = 0, 6 do for x = 0, 6 do
  if math.abs(x - 3) + math.abs(y - 3) <= 3 then mark:drawPixel(x + 1, y + 1, col((x + y < 5) and 0xfff0b8 or 0xffd35a)) end
end end
finish(mark, "title_mark")
