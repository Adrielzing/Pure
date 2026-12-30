local root = app.params["root"]
local px = app.pixelColor
local N = 32
local function rgb(v) return px.rgba((v >> 16) & 255, (v >> 8) & 255, v & 255, 255) end
local logos = {
  { base = 0x3f62b0, edge = 0x263c78, main = 0xf4f0e2, shade = 0xb9bccb, rows = {
    "##..####..##",
    "##..####..##",
    "############",
    "###########o",
    ".#########o.",
    ".####..###o.",
    ".####..###o.",
    ".#########o.",
    ".#########o.",
    ".####..###o.",
    ".###....##o.",
    ".###....##o.",
    "####....###o",
    "####....###o",
  } },
  { base = 0xc8453a, edge = 0x822630, main = 0xffd35a, shade = 0xd9942c, rows = {
    "......######......",
    "......######......",
    "......######......",
    "...############...",
    "...############...",
    "...############...",
    "#######oooo#######",
    "#######....#######",
    "#######....#######",
    "#######....#######",
    "#######....#######",
    "ooo############ooo",
    "...############...",
    "...############...",
    "...ooo######ooo...",
    "......######......",
    "......######......",
    "......oooooo......",
  } },
  { base = 0x452c84, edge = 0x271650, main = 0x5ff2f4, shade = 0x2c9fc8, rows = {
    "......##......",
    "......##......",
    ".......o......",
    "..##########..",
    ".###########o.",
    ".##........#o.",
    "###.##..##.#oo",
    "###.##..##.#oo",
    ".##........#o.",
    ".###########o.",
    ".###.#.#.##oo.",
    "..#########o..",
    "....######....",
    "...oooooooo...",
  } },
}
local spr = Sprite(N * 3, N, ColorMode.RGB)
spr.layers[1].name = "fondo"
local top = spr:newLayer()
top.name = "logo"
local back, front = Image(N * 3, N, ColorMode.RGB), Image(N * 3, N, ColorMode.RGB)
for i, logo in ipairs(logos) do
  local ox = (i - 1) * N
  for y = 0, N - 1 do for x = 0, N - 1 do
    local d = math.sqrt((x - 15.5) ^ 2 + (y - 15.5) ^ 2)
    if d < 15.6 then back:drawPixel(ox + x, y, rgb(d > 13.8 and logo.edge or logo.base)) end
  end end
  local w, h = #logo.rows[1], #logo.rows
  for j, row in ipairs(logo.rows) do for k = 1, w do
    local c = row:sub(k, k)
    if c ~= "." then front:drawPixel(ox + (N - w) // 2 + k - 1, (N - h) // 2 + j - 1, rgb(c == "#" and logo.main or logo.shade)) end
  end end
end
spr:newCel(spr.layers[1], 1, back, Point(0, 0))
spr:newCel(top, 1, front, Point(0, 0))
spr:saveAs(root .. "/art/source/eras.aseprite")
spr:saveCopyAs(root .. "/art/relics/eras.png")
