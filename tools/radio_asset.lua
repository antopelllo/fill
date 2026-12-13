-- Draws a clear 96x96 pixel-art radio for Fill.
-- Run with: aseprite --batch --script tools/radio_asset.lua

local W, H = 96, 96
local spr = Sprite(W, H, ColorMode.RGB)
app.activeSprite = spr
local img = spr.cels[1].image

local outline = Color(18, 34, 40, 255)
local body = Color(47, 111, 126, 255)
local face = Color(61, 133, 151, 255)
local cream = Color(244, 231, 197, 255)
local cream_shadow = Color(211, 192, 153, 255)
local dark = Color(23, 49, 57, 255)
local red = Color(217, 83, 79, 255)
local green = Color(106, 191, 105, 255)
local brass = Color(217, 164, 65, 255)
local white = Color(255, 255, 255, 255)

local function put(x, y, c)
  if x >= 0 and x < W and y >= 0 and y < H then
    img:putPixel(x, y, c)
  end
end

local function rect(x0, y0, x1, y1, c)
  for y = y0, y1 do
    for x = x0, x1 do
      put(x, y, c)
    end
  end
end

local function round_rect(x0, y0, x1, y1, r, c)
  for y = y0, y1 do
    for x = x0, x1 do
      local dx = math.max(x0 + r - x, 0, x - (x1 - r))
      local dy = math.max(y0 + r - y, 0, y - (y1 - r))
      if dx * dx + dy * dy <= r * r then
        put(x, y, c)
      end
    end
  end
end

local function framed_round_rect(x0, y0, x1, y1, r, border, fill)
  round_rect(x0, y0, x1, y1, r, border)
  round_rect(x0 + 2, y0 + 2, x1 - 2, y1 - 2, math.max(1, r - 2), fill)
end

local function line(x0, y0, x1, y1, c, thickness)
  local dx = math.abs(x1 - x0)
  local sx = x0 < x1 and 1 or -1
  local dy = -math.abs(y1 - y0)
  local sy = y0 < y1 and 1 or -1
  local err = dx + dy
  local half = math.floor(thickness / 2)
  while true do
    for oy = -half, half do
      for ox = -half, half do
        put(x0 + ox, y0 + oy, c)
      end
    end
    if x0 == x1 and y0 == y1 then break end
    local e2 = 2 * err
    if e2 >= dy then err = err + dy; x0 = x0 + sx end
    if e2 <= dx then err = err + dx; y0 = y0 + sy end
  end
end

local function circle(cx, cy, r, c)
  for y = -r, r do
    for x = -r, r do
      if x * x + y * y <= r * r then
        put(cx + x, cy + y, c)
      end
    end
  end
end

local function ring(cx, cy, r, thickness, c)
  for y = -r, r do
    for x = -r, r do
      local d = x * x + y * y
      if d <= r * r and d >= (r - thickness) * (r - thickness) then
        put(cx + x, cy + y, c)
      end
    end
  end
end

-- Antenna behind the body.
line(70, 12, 82, 30, outline, 3)
line(70, 12, 82, 30, brass, 1)
circle(70, 11, 3, outline)
circle(70, 11, 2, brass)

-- Handle.
line(26, 34, 28, 25, outline, 5)
line(28, 25, 36, 19, outline, 5)
line(36, 19, 60, 19, outline, 5)
line(60, 19, 68, 25, outline, 5)
line(68, 25, 70, 34, outline, 5)
line(28, 31, 30, 25, body, 2)
line(30, 25, 37, 21, body, 2)
line(37, 21, 59, 21, body, 2)
line(59, 21, 66, 25, body, 2)
line(66, 25, 68, 31, body, 2)

-- Main body.
framed_round_rect(10, 32, 86, 86, 9, outline, body)
round_rect(14, 36, 82, 82, 7, face)

-- Speaker grille on the left.
framed_round_rect(18, 40, 52, 80, 5, outline, cream)
for i = 0, 4 do
  local y = 46 + i * 7
  rect(24, y, 46, y + 2, dark)
  rect(24, y + 3, 46, y + 3, cream_shadow)
end
-- Grille corner screws.
circle(22, 44, 1, cream_shadow)
circle(48, 44, 1, cream_shadow)
circle(22, 76, 1, cream_shadow)
circle(48, 76, 1, cream_shadow)

-- Tuner window on the right.
framed_round_rect(57, 38, 80, 56, 4, outline, dark)
rect(61, 46, 76, 48, cream)
for i = 0, 5 do
  local x = 62 + i * 2
  rect(x, 45, x, 49, cream_shadow)
end
rect(68, 44, 69, 50, red)

-- Main tuning knob.
circle(68, 65, 8, outline)
circle(68, 65, 6, cream)
circle(68, 65, 4, cream_shadow)
line(68, 65, 72, 61, dark, 2)
circle(68, 65, 1, dark)

-- Small knob.
circle(79, 73, 5, outline)
circle(79, 73, 3, cream)
circle(79, 73, 1, dark)

-- Power LED.
circle(22, 82, 3, outline)
circle(22, 82, 2, green)
put(21, 81, white)

-- Feet.
rect(20, 86, 30, 90, outline)
rect(22, 86, 28, 88, dark)
rect(66, 86, 76, 90, outline)
rect(68, 86, 74, 88, dark)

-- Small speaker slots at the bottom right.
rect(56, 78, 76, 79, cream_shadow)
rect(56, 81, 70, 82, cream_shadow)

-- Run from the repository root:
--   aseprite --batch --script tools/radio_asset.lua
app.command.SaveFileAs{ filename = "assets/ui/pictures/medien/radio.aseprite" }
app.command.ExportSpriteSheet{
  ui = false,
  type = SpriteSheetType.HORIZONTAL,
  columns = 1,
  rows = 1,
  textureFilename = "assets/ui/pictures/medien/radio.png",
  format = "png"
}
